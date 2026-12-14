// The engine: the state of every input, the made-up sources, and one thread that looks at the lid, the windows and the
// pauses in typing. Callbacks are always called without a lock held.
#include "gdi_core.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <mutex>
#include <thread>

namespace gdi {
namespace {

thread_local int t_code = 0;
thread_local std::string t_text;

const char* words(int code) {
    switch (code) {
        case NotSupported: return "not supported on this platform";
        case NotAvailable: return "this computer does not have it";
        case PermissionNeeded: return "the system wants a permission first";
        case InvalidArgument: return "invalid argument";
        case NoWindow: return "the game's window was not found";
        case NotStarted: return "not started";
        default: return "the system refused";
    }
}

double clock_ms() {
    using namespace std::chrono;
    return duration<double, std::milli>(steady_clock::now().time_since_epoch()).count();
}
bool num(double v) { return std::isfinite(v); }

struct Engine {
    std::mutex m;
    bool test[InputCount] = {};

    // lid
    bool lid = false;
    double lid_min = 1, lid_angle = -1, lid_sent = -1, lid_velocity = 0, lid_time = 0, lid_test = 90;
    std::function<void(const LidEvent&)> lid_cb;

    // trackpad
    bool pad = false, pad_real = false;
    int stage = 0;
    double pressure = 0;
    std::vector<Touch> touches;
    std::function<void(const PressureEvent&)> pad_cb;

    // typing
    bool typing = false;
    Rhythm rhythm;
    double typing_test = 0;
    std::function<void(const TypingEvent&)> typing_cb;

    // windows
    bool windows = false;
    double windows_every = 33, windows_next = 0;
    WindowsState now;
    std::vector<Window> windows_test;
    std::function<void(const WindowsEvent&)> windows_cb;

    // lights, made up: how the keyboard wants them, and how they are. Only the game's thread touches these
    const bool light_base[3] = {true, false, false};
    bool light_now[3] = {true, false, false};
    bool light_held = false;

    // the thread. `turn` is held while it looks, so a stop can wait until it is out of the platform's code
    std::thread thread;
    std::mutex turn;
    std::condition_variable wake;
    bool quit = false;

    bool busy() const { return lid || windows || typing; }

    void need_thread() {  // with m held
        if (thread.joinable()) {
            wake.notify_all();
            return;
        }
        quit = false;
        thread = std::thread([this] { run(); });
    }
    void stop_thread() {
        {
            std::lock_guard<std::mutex> l(m);
            quit = true;
            wake.notify_all();
        }
        if (thread.joinable()) thread.join();
    }
    void after_turn() { std::lock_guard<std::mutex> l(turn); }

    void run() {
        std::unique_lock<std::mutex> l(m);
        while (!quit) {
            if (!busy()) {
                wake.wait(l);
                continue;
            }
            l.unlock();
            {
                std::lock_guard<std::mutex> t(turn);
                look_lid();
                look_typing();
                look_windows();
            }
            l.lock();
            if (quit) break;
            const double ms = windows ? std::clamp(windows_next - clock_ms(), 1.0, 33.0) : 33;
            wake.wait_for(l, std::chrono::microseconds((long long)(ms * 1000)));
        }
    }

    void look_lid() {
        std::unique_lock<std::mutex> l(m);
        if (!lid || clock_ms() - lid_time < 25) return;
        const bool made_up = test[Lid];
        double a = lid_test;
        if (!made_up) {
            l.unlock();
            a = plat::lid_read();
            l.lock();
            if (!lid) return;
        }
        if (a < 0) return;  // the old angle stays
        const double t = clock_ms();
        if (lid_angle >= 0) {
            const double v = (a - lid_angle) * 1000 / std::max(1.0, t - lid_time);
            lid_velocity += (v - lid_velocity) * 0.35;  // the sensor's steps are whole degrees
            if (std::fabs(lid_velocity) < 0.5) lid_velocity = 0;
        }
        lid_angle = a;
        lid_time = t;
        if (lid_sent >= 0 && std::fabs(a - lid_sent) < lid_min) return;
        LidEvent e;
        e.angle = a;
        e.previous = lid_sent < 0 ? a : lid_sent;
        e.velocity = lid_velocity;
        lid_sent = a;
        auto cb = lid_cb;
        l.unlock();
        if (cb) cb(e);
    }

    void look_typing() {
        std::unique_lock<std::mutex> l(m);
        if (!typing || test[Typing]) return;  // the made-up clock only moves in test_typing
        std::vector<TypingEvent> out;
        rhythm.tick(plat::typing_now(), out);
        auto cb = typing_cb;
        l.unlock();
        if (cb)
            for (const auto& e : out) cb(e);
    }

    void look_windows() {
        std::unique_lock<std::mutex> l(m);
        const double t = clock_ms();
        if (!windows || t < windows_next) return;
        windows_next = std::max(windows_next + windows_every, t);
        std::vector<Window> list;
        Rect desktop{0, 0, 1920, 1080};
        if (test[Windows])
            list = windows_test;
        else {
            l.unlock();
            const int r = plat::windows_list(list, desktop);
            l.lock();
            if (r != Ok || !windows) return;
        }
        WindowsEvent e;
        const bool changed = compare(now.list, list, e);
        now.desktop = desktop;
        if (!changed && now.version > 0) return;
        now.list = std::move(list);
        e.version = ++now.version;
        auto cb = windows_cb;
        l.unlock();
        if (cb) cb(e);
    }
};

// Made once and kept for good: the thread may still look when the process ends without shutdown()
Engine& E() {
    static Engine* e = new Engine;
    return *e;
}

int bad(const std::string& text) { return fail(InvalidArgument, text); }

int start_check(int input) { return E().test[input] ? (int)Ok : plat::available(input); }

// Undoes a start that failed half way, and keeps its reason
int undo(int code, int (*stop)()) {
    const std::string text = last_text();
    stop();
    return fail(code, text);
}

int need_test(int input, const char* what) {
    if (!plat::desktop()) return fail(NotSupported);
    if (E().test[input]) return Ok;
    return fail(NotStarted, std::string("call desktop_input_test_mode(DesktopInput.") + what + ", true) first");
}

std::vector<Window>::iterator find_test(double id) {
    auto& t = E().windows_test;
    return std::find_if(t.begin(), t.end(), [&](const Window& o) { return o.id == id; });
}

}  // namespace

// ------------------------------------------------------------------------------------------------ library

void ok() {
    t_code = 0;
    t_text.clear();
}
int fail(int code, const std::string& text) {
    t_code = code;
    t_text = text.empty() ? words(code) : text;
    return code;
}
int last_code() { return t_code; }
std::string last_text() { return t_text; }

std::string version() { return std::string("GMDesktopInput 1.0.0 (") + plat::name() + ")"; }

int availability(int input) {
    ok();
    if (input < 0 || input >= InputCount) return bad("unknown DesktopInput " + std::to_string(input));
    return start_check(input);
}

int set_window_handle(double h) {
    ok();
    if (!num(h) || h < 0) return bad("the handle must be int64(window_handle()) or 0");
    return plat::set_window_handle(h);
}

void shutdown() {
    auto& e = E();
    lid_stop();
    trackpad_stop();
    typing_stop();
    windows_stop();
    lights_release();
    e.stop_thread();
    plat::shutdown();
    for (bool& t : e.test) t = false;
    ok();
}

// ------------------------------------------------------------------------------------------------ lid

int lid_start(double min_change, std::function<void(const LidEvent&)> cb) {
    ok();
    if (!num(min_change) || min_change < 0 || min_change > 180) return bad("min_change must be 0 to 180 degrees");
    if (const int r = start_check(Lid)) return r;
    lid_stop();
    auto& e = E();
    if (!e.test[Lid])
        if (const int r = plat::lid_start()) return r;
    std::lock_guard<std::mutex> l(e.m);
    e.lid_min = std::max(min_change, 0.01);
    e.lid_angle = e.lid_sent = -1;
    e.lid_velocity = e.lid_time = 0;
    e.lid_cb = std::move(cb);
    e.lid = true;
    e.need_thread();
    return Ok;
}

int lid_stop() {
    ok();
    auto& e = E();
    {
        std::lock_guard<std::mutex> l(e.m);
        if (!e.lid) return Ok;
        e.lid = false;
        e.lid_cb = nullptr;
        e.lid_angle = -1;
        e.lid_velocity = 0;
    }
    e.after_turn();
    if (!e.test[Lid]) plat::lid_stop();
    return Ok;
}

bool lid_active() {
    std::lock_guard<std::mutex> l(E().m);
    return E().lid;
}
double lid_angle() {
    std::lock_guard<std::mutex> l(E().m);
    return E().lid_angle;
}
double lid_velocity() {
    std::lock_guard<std::mutex> l(E().m);
    return E().lid_velocity;
}

// ------------------------------------------------------------------------------------------------ trackpad

int trackpad_start(std::function<void(const PressureEvent&)> cb) {
    ok();
    auto& e = E();
    const bool made_up = e.test[Pressure] || e.test[Touches];
    if (!made_up) {
        // one of the two is enough; when neither works, the reason of the fingers says more
        if (plat::available(Pressure) != Ok)
            if (const int r = plat::available(Touches)) return r;
    }
    trackpad_stop();
    {
        std::lock_guard<std::mutex> l(e.m);
        e.pad_cb = std::move(cb);
        e.pad = true;
        e.pad_real = !made_up;
    }
    if (!made_up)
        if (const int r = plat::trackpad_start()) return undo(r, trackpad_stop);
    ok();
    return Ok;
}

int trackpad_stop() {
    ok();
    auto& e = E();
    bool real;
    {
        std::lock_guard<std::mutex> l(e.m);
        if (!e.pad) return Ok;
        e.pad = false;
        e.pad_cb = nullptr;
        e.stage = 0;
        e.pressure = 0;
        e.touches.clear();
        real = e.pad_real;
    }
    if (real) plat::trackpad_stop();
    return Ok;
}

bool trackpad_active() {
    std::lock_guard<std::mutex> l(E().m);
    return E().pad;
}
void trackpad_read(int& stage, double& pressure) {
    std::lock_guard<std::mutex> l(E().m);
    stage = E().stage;
    pressure = E().pressure;
}
int trackpad_touches(std::vector<Touch>& out) {
    ok();
    if (!plat::desktop()) return fail(NotSupported);
    std::lock_guard<std::mutex> l(E().m);
    if (!E().pad) return fail(NotStarted);
    out = E().touches;
    return Ok;
}

void on_pressure(int stage, double pressure) {
    auto& e = E();
    std::unique_lock<std::mutex> l(e.m);
    if (!e.pad) return;
    e.pressure = std::clamp(pressure, 0.0, 1.0);
    if (stage == e.stage) return;
    PressureEvent ev;
    ev.stage = stage;
    ev.previous = e.stage;
    ev.pressure = e.pressure;
    e.stage = stage;
    auto cb = e.pad_cb;
    l.unlock();
    if (cb) cb(ev);
}

void on_touches(std::vector<Touch> touches) {
    auto& e = E();
    std::lock_guard<std::mutex> l(e.m);
    if (!e.pad) return;
    for (auto& t : touches) {
        t.x = std::clamp(t.x, 0.0, 1.0);
        t.y = std::clamp(t.y, 0.0, 1.0);
    }
    e.touches = std::move(touches);
}

// ------------------------------------------------------------------------------------------------ typing

int typing_start(double pause_ms, std::function<void(const TypingEvent&)> cb) {
    ok();
    if (!num(pause_ms) || pause_ms < 50 || pause_ms > 10000) return bad("pause_ms must be 50 to 10000");
    if (const int r = start_check(Typing)) return r;
    typing_stop();
    auto& e = E();
    {
        std::lock_guard<std::mutex> l(e.m);
        e.rhythm.start(pause_ms);
        e.typing_cb = std::move(cb);
        e.typing = true;
        e.need_thread();
    }
    if (!e.test[Typing])
        if (const int r = plat::typing_start()) return undo(r, typing_stop);
    return Ok;
}

int typing_stop() {
    ok();
    auto& e = E();
    {
        std::lock_guard<std::mutex> l(e.m);
        if (!e.typing) return Ok;
        e.typing = false;
        e.typing_cb = nullptr;
        e.rhythm.reset();
    }
    e.after_turn();
    if (!e.test[Typing]) plat::typing_stop();
    return Ok;
}

bool typing_active() {
    std::lock_guard<std::mutex> l(E().m);
    return E().typing;
}

int typing_read(TypingState& out) {
    ok();
    if (!plat::desktop()) return fail(NotSupported);
    auto& e = E();
    std::lock_guard<std::mutex> l(e.m);
    if (!e.typing) return fail(NotStarted);
    out = e.rhythm.state(e.test[Typing] ? e.typing_test : plat::typing_now());
    return Ok;
}

int typing_reset() {
    ok();
    if (!plat::desktop()) return fail(NotSupported);
    auto& e = E();
    std::lock_guard<std::mutex> l(e.m);
    if (!e.typing) return fail(NotStarted);
    e.rhythm.reset();
    return Ok;
}

void on_key(double t) {
    auto& e = E();
    std::vector<TypingEvent> out;
    std::unique_lock<std::mutex> l(e.m);
    if (!e.typing) return;
    e.rhythm.key(t, out);
    auto cb = e.typing_cb;
    l.unlock();
    if (cb)
        for (const auto& ev : out) cb(ev);
}

// ------------------------------------------------------------------------------------------------ windows

int windows_start(double rate, std::function<void(const WindowsEvent&)> cb) {
    ok();
    if (!num(rate) || rate < 1 || rate > 60) return bad("rate must be 1 to 60 looks a second");
    if (const int r = start_check(Windows)) return r;
    windows_stop();
    auto& e = E();
    std::lock_guard<std::mutex> l(e.m);
    e.windows_every = 1000 / rate;
    e.windows_next = 0;
    e.windows_cb = std::move(cb);
    e.windows = true;
    e.need_thread();
    return Ok;
}

int windows_stop() {
    ok();
    auto& e = E();
    {
        std::lock_guard<std::mutex> l(e.m);
        if (!e.windows) return Ok;
        e.windows = false;
        e.windows_cb = nullptr;
        e.now = WindowsState();
    }
    e.after_turn();
    return Ok;
}

bool windows_active() {
    std::lock_guard<std::mutex> l(E().m);
    return E().windows;
}

int windows_coverage() {
    ok();
    return E().test[Windows] ? (int)CoverAll : plat::windows_coverage();
}

int windows_read(WindowsState& out) {
    ok();
    if (!plat::desktop()) return fail(NotSupported);
    auto& e = E();
    std::lock_guard<std::mutex> l(e.m);
    if (!e.windows) return fail(NotStarted);
    out = e.now;
    return Ok;
}

int window_text(double id, bool title, std::string& out) {
    ok();
    if (const int c = start_check(Windows)) return c;
    if (!num(id) || id < 1) return bad("unknown window");
    if (!E().test[Windows]) return plat::window_text(id, title, out);
    std::lock_guard<std::mutex> l(E().m);
    if (find_test(id) == E().windows_test.end()) return bad("unknown window");
    out = (title ? "window " : "program ") + std::to_string((long long)id);
    return Ok;
}

// ------------------------------------------------------------------------------------------------ lights

int light_available(int light) {
    ok();
    if (light < 0 || light > 2) return bad("unknown DesktopInputLight " + std::to_string(light));
    return E().test[Lights] ? (int)Ok : plat::light_available(light);
}

bool light_get(int light) {
    if (light_available(light) != Ok) return false;
    return E().test[Lights] ? E().light_now[light] : plat::light_get(light);
}

int light_set(int light, bool on) {
    if (const int r = light_available(light)) return r;
    auto& e = E();
    if (e.test[Lights])
        e.light_now[light] = on;
    else if (const int r = plat::light_set(light, on)) {
        const std::string text = last_text();
        if (!e.light_held) plat::lights_release();  // nothing half taken
        return fail(r, text);
    }
    e.light_held = true;
    return Ok;
}

int lights_release() {
    ok();
    auto& e = E();
    if (!e.light_held) return Ok;
    e.light_held = false;
    if (!e.test[Lights]) return plat::lights_release();
    for (int i = 0; i < 3; i++) e.light_now[i] = e.light_base[i];
    return Ok;
}

bool lights_held() { return E().light_held; }

// ------------------------------------------------------------------------------------------------ made-up input

int test_mode(int input, bool enable) {
    ok();
    auto& e = E();
    if (input < 0 || input >= InputCount) return bad("unknown DesktopInput " + std::to_string(input));
    if (!plat::desktop()) return fail(NotSupported);
    if (e.test[input] == enable) return Ok;
    switch (input) {
        case Lid: lid_stop(); break;
        case Pressure: case Touches: trackpad_stop(); break;
        case Typing: typing_stop(); break;
        case Windows: windows_stop(); break;
        default: lights_release(); break;
    }
    std::lock_guard<std::mutex> l(e.m);
    e.test[input] = enable;
    if (input == Lid) e.lid_test = 90;
    if (input == Typing) e.typing_test = 0;
    if (input == Windows) e.windows_test.clear();
    return Ok;
}

int test_lid(double a) {
    ok();
    if (const int r = need_test(Lid, "LidAngle")) return r;
    if (!num(a) || a < 0 || a > 360) return bad("the angle must be 0 to 360");
    std::lock_guard<std::mutex> l(E().m);
    E().lid_test = a;
    return Ok;
}

int test_pressure(int stage, double p) {
    ok();
    if (const int r = need_test(Pressure, "TrackpadPressure")) return r;
    if (stage < 0 || stage > 2 || !num(p) || p < 0 || p > 1) return bad("stage must be 0 to 2 and pressure 0 to 1");
    if (!trackpad_active()) return fail(NotStarted);
    on_pressure(stage, p);
    return Ok;
}

int test_touch(int id, double x, double y, bool down) {
    ok();
    if (const int r = need_test(Touches, "TrackpadTouches")) return r;
    if (!num(x) || !num(y) || x < 0 || x > 1 || y < 0 || y > 1) return bad("x and y must be 0 to 1");
    std::vector<Touch> t;
    if (const int r = trackpad_touches(t)) return r;
    auto it = std::find_if(t.begin(), t.end(), [&](const Touch& o) { return o.id == id; });
    if (!down) {
        if (it == t.end()) return bad("no such finger");
        t.erase(it);
    } else {
        if (it == t.end()) it = t.insert(t.end(), Touch());
        it->id = id;
        it->x = x;
        it->y = y;
    }
    on_touches(std::move(t));
    return Ok;
}

int test_typing(double ms, bool key) {
    ok();
    if (const int r = need_test(Typing, "TypingRhythm")) return r;
    if (!num(ms) || ms < 0 || ms > 3600000) return bad("ms must be 0 to 3600000");
    auto& e = E();
    std::vector<TypingEvent> out;
    std::unique_lock<std::mutex> l(e.m);
    if (!e.typing) return fail(NotStarted);
    e.typing_test += ms;
    if (key)
        e.rhythm.key(e.typing_test, out);
    else
        e.rhythm.tick(e.typing_test, out);
    auto cb = e.typing_cb;
    l.unlock();
    if (cb)
        for (const auto& ev : out) cb(ev);
    return Ok;
}

int test_window(double id, double x, double y, double w, double h) {
    ok();
    if (const int r = need_test(Windows, "DesktopWindows")) return r;
    if (!num(id) || id < 1 || !num(x) || !num(y) || !num(w) || !num(h) || w <= 0 || h <= 0)
        return bad("id must be 1 or more, width and height above 0");
    std::lock_guard<std::mutex> l(E().m);
    auto& t = E().windows_test;
    auto it = find_test(id);
    if (it == t.end()) it = t.insert(t.begin(), Window());
    *it = Window{id, x, y, w, h, id == 1};
    return Ok;
}

int test_window_order(double id, bool front) {
    ok();
    if (const int r = need_test(Windows, "DesktopWindows")) return r;
    std::lock_guard<std::mutex> l(E().m);
    auto& t = E().windows_test;
    auto it = find_test(id);
    if (it == t.end()) return bad("unknown window");
    if (front)
        std::rotate(t.begin(), it, it + 1);
    else
        t.erase(it);
    return Ok;
}

}  // namespace gdi
