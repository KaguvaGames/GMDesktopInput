// Linux, over the game's X11 desktop (on Wayland: XWayland). Everything goes through libxcb, which has no handler for errors that
// all of the program would share, and which threads may use together.
//   Typing    KeyPress events of the game's own window, on a connection of our own (X allows several listeners).
//   Trackpad  the fingers of /dev/input/event*, which only the group "input" may read. No pressure stages.
//   Windows   _NET_CLIENT_LIST_STACKING and the windows' frames. On Wayland that list only has the programs under XWayland.
//   Lights    XKB indicator maps: the lamps are cut loose from the locks, switched, and tied to them again. A tiny second process
//             does the same when the game dies without doing it. On Wayland the lamps belong to the compositor.
#include "gdi_core.h"

#include <dirent.h>
#include <fcntl.h>
#include <linux/input.h>
#include <poll.h>
#include <sys/ioctl.h>
#include <sys/prctl.h>
#include <sys/resource.h>
#include <sys/syscall.h>
#include <sys/uio.h>
#include <sys/wait.h>
#include <unistd.h>
#include <xcb/xcb.h>
#include <xcb/xcbext.h>

#include <algorithm>
#include <atomic>
#include <cerrno>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <map>
#include <memory>
#include <mutex>
#include <thread>

namespace gdi::plat {
namespace {

template <class T>
struct Free {
    void operator()(T* p) const { std::free(p); }
};
template <class T>
using Reply = std::unique_ptr<T, Free<T>>;

double steady_ms() {
    using namespace std::chrono;
    return duration<double, std::milli>(steady_clock::now().time_since_epoch()).count();
}

// ------------------------------------------------------------------------------------------------ X

std::mutex g_lock;  // the caches below
xcb_connection_t* g_x = nullptr;
xcb_window_t g_root = 0;
bool g_wayland = false;
std::atomic<xcb_window_t> g_forced{0}, g_game{0};
std::map<std::string, xcb_atom_t> g_atoms;
std::map<xcb_window_t, long> g_pids;

xcb_atom_t atom(const char* name) {
    std::lock_guard<std::mutex> l(g_lock);
    const auto it = g_atoms.find(name);
    if (it != g_atoms.end()) return it->second;
    Reply<xcb_intern_atom_reply_t> r(xcb_intern_atom_reply(g_x, xcb_intern_atom(g_x, 0, (uint16_t)std::strlen(name), name), nullptr));
    return g_atoms[name] = r ? r->atom : 0;
}

bool connect() {
    std::lock_guard<std::mutex> l(g_lock);
    if (g_x) return true;
    int screen = 0;
    xcb_connection_t* c = xcb_connect(nullptr, &screen);
    if (xcb_connection_has_error(c)) {
        xcb_disconnect(c);
        return false;
    }
    auto it = xcb_setup_roots_iterator(xcb_get_setup(c));
    for (; screen > 0 && it.rem > 1; screen--) xcb_screen_next(&it);
    g_root = it.data->root;
    // XWayland has an extension of that name since 23.1; the session's own word covers the older ones
    Reply<xcb_query_extension_reply_t> q(xcb_query_extension_reply(c, xcb_query_extension(c, 8, "XWAYLAND"), nullptr));
    const char *wl = std::getenv("WAYLAND_DISPLAY"), *type = std::getenv("XDG_SESSION_TYPE");
    g_wayland = (q && q->present) || (wl && *wl) || (type && std::string(type) == "wayland");
    g_x = c;
    return true;
}

struct Property {
    Reply<xcb_get_property_reply_t> r;
    int bytes() const { return r ? xcb_get_property_value_length(r.get()) : 0; }
    size_t count() const { return r && r->format == 32 ? (size_t)bytes() / 4 : 0; }
    uint32_t operator[](size_t i) const { return static_cast<const uint32_t*>(xcb_get_property_value(r.get()))[i]; }
    std::string text() const { return r && r->format == 8 ? std::string(static_cast<const char*>(xcb_get_property_value(r.get())), (size_t)bytes()) : std::string(); }
    bool has(uint32_t v) const {
        for (size_t i = 0; i < count(); i++)
            if ((*this)[i] == v) return true;
        return false;
    }
};
xcb_get_property_cookie_t ask(xcb_window_t w, const char* name) { return xcb_get_property(g_x, 0, w, atom(name), XCB_GET_PROPERTY_TYPE_ANY, 0, 4096); }
Property answer(xcb_get_property_cookie_t c) { return {Reply<xcb_get_property_reply_t>(xcb_get_property_reply(g_x, c, nullptr))}; }
Property property(xcb_window_t w, const char* name) { return answer(ask(w, name)); }

// A request of an extension whose library may not be installed, written by hand. `data` starts with the four bytes xcb fills in
unsigned send(xcb_connection_t* c, xcb_extension_t* ext, uint8_t opcode, void* data, size_t size, bool reply) {
    iovec parts[4]{};  // libxcb uses the two before the first for its own header
    parts[2].iov_base = data;
    parts[2].iov_len = size;
    xcb_protocol_request_t p{};
    p.count = 1;
    p.ext = ext;
    p.opcode = opcode;
    p.isvoid = !reply;
    return xcb_send_request(c, reply ? (int)XCB_REQUEST_CHECKED : 0, parts + 2, &p);
}
Reply<uint8_t> receive(xcb_connection_t* c, unsigned seq) {
    xcb_generic_error_t* err = nullptr;
    auto* r = static_cast<uint8_t*>(xcb_wait_for_reply(c, seq, &err));
    std::free(err);
    return Reply<uint8_t>(r);
}
uint32_t u32(const uint8_t* p) {
    uint32_t v;
    std::memcpy(&v, p, 4);
    return v;
}

// Whose window is it? GameMaker's runner sets no _NET_WM_PID, so the X server itself is asked (X-Resource 1.2, QueryClientIds)
long pid_of(xcb_window_t w) {
    {
        std::lock_guard<std::mutex> l(g_lock);
        const auto it = g_pids.find(w);
        if (it != g_pids.end()) return it->second;
    }
    long pid = 0;
    const Property p = property(w, "_NET_WM_PID");
    if (p.count() > 0)
        pid = (long)p[0];
    else {
        static xcb_extension_t ext = {"X-Resource", 0};
        const auto* e = xcb_get_extension_data(g_x, &ext);
        if (e && e->present) {
            struct { uint8_t major, minor; uint16_t length; uint32_t count, client, mask; } req{0, 0, 0, 1, w, 2};
            const auto r = receive(g_x, send(g_x, &ext, 4, &req, sizeof(req), true));
            // the reply: a head of 32 bytes, then client, mask, length in bytes, value
            if (r && u32(r.get() + 8) >= 1 && u32(r.get() + 4) >= 4 && (u32(r.get() + 36) & 2) && u32(r.get() + 40) >= 4) pid = (long)u32(r.get() + 44);
        }
    }
    std::lock_guard<std::mutex> l(g_lock);
    if (g_pids.size() > 2000) g_pids.clear();
    return g_pids[w] = pid;
}

xcb_window_t game_window() {
    if (!connect()) return 0;
    if (const xcb_window_t f = g_forced) return f;
    if (const xcb_window_t g = g_game) return g;
    const Property list = property(g_root, "_NET_CLIENT_LIST");
    for (size_t i = 0; i < list.count(); i++)
        if (pid_of(list[i]) == (long)getpid()) g_game = list[i];
    return g_game;
}
bool game_in_front() {
    const Property p = property(g_root, "_NET_ACTIVE_WINDOW");
    return p.count() > 0 && p[0] == game_window();
}

// ------------------------------------------------------------------------------------------------ threads that wait for something

struct Watcher {
    std::thread thread;
    int wake[2] = {-1, -1};
    template <class F>
    bool start(F&& f) {
        if (pipe2(wake, O_CLOEXEC | O_NONBLOCK) != 0) return false;
        thread = std::thread(std::forward<F>(f), wake[0]);
        return true;
    }
    void stop() {
        if (!thread.joinable()) return;
        if (write(wake[1], "q", 1) < 0) return;
        thread.join();
        close(wake[0]);
        close(wake[1]);
    }
};

// ------------------------------------------------------------------------------------------------ typing

Watcher g_typing;

// The codes of keys that are held beside others, or that are locks
std::vector<bool> quiet_keys(xcb_connection_t* c) {
    std::vector<bool> quiet(256, false);
    const auto* setup = xcb_get_setup(c);
    const int first = setup->min_keycode, n = setup->max_keycode - first + 1;
    Reply<xcb_get_keyboard_mapping_reply_t> r(xcb_get_keyboard_mapping_reply(c, xcb_get_keyboard_mapping(c, (uint8_t)first, (uint8_t)n), nullptr));
    if (!r || r->keysyms_per_keycode == 0) return quiet;
    const xcb_keysym_t* s = xcb_get_keyboard_mapping_keysyms(r.get());
    for (int i = 0; i < n; i++) {
        const xcb_keysym_t k = s[i * r->keysyms_per_keycode];
        // Shift to Hyper, Num Lock, Scroll Lock, and the ISO shifts (AltGr)
        quiet[(size_t)(first + i)] = (k >= 0xffe1 && k <= 0xffee) || k == 0xff7f || k == 0xff14 || k == 0xff7e || (k >= 0xfe01 && k <= 0xfe13);
    }
    return quiet;
}

void typing_thread(int wake, xcb_connection_t* c) {
    auto quiet = quiet_keys(c);
    int down_code = 0;          // the key that is down, so that an "up" without its "down" is no part of a repeat
    int last_code = 0;          // the key that went up last, only to know the keyboard's repeating...
    xcb_timestamp_t last_up = 0;  // ...which sends "up" and "down" with the same time
    double offset = 0;          // from the server's clock to ours: the smallest delay seen is the truest
    bool first = true;
    pollfd fds[2] = {{wake, POLLIN, 0}, {xcb_get_file_descriptor(c), POLLIN, 0}};
    while (!xcb_connection_has_error(c)) {
        while (xcb_generic_event_t* raw = xcb_poll_for_event(c)) {
            Reply<xcb_generic_event_t> ev(raw);
            const int type = raw->response_type & 0x7f;
            if (type == XCB_MAPPING_NOTIFY) quiet = quiet_keys(c);
            if (type != XCB_KEY_PRESS && type != XCB_KEY_RELEASE) continue;
            const auto* k = reinterpret_cast<xcb_key_press_event_t*>(raw);
            if (type == XCB_KEY_RELEASE) {
                last_code = k->detail == down_code ? k->detail : 0;
                last_up = k->time;
                down_code = 0;
                continue;
            }
            const bool repeated = last_code == k->detail && k->time - last_up <= 1;
            last_code = 0;
            down_code = k->detail;
            if (repeated || quiet[k->detail]) continue;
            const double delay = steady_ms() - k->time;
            if (first || delay < offset || delay > offset + 1000) offset = delay;
            first = false;
            on_key(k->time + offset);
        }
        fds[0].revents = fds[1].revents = 0;
        if (poll(fds, 2, -1) < 0 && errno != EINTR) break;
        if (fds[0].revents) break;
    }
    xcb_disconnect(c);
}

// ------------------------------------------------------------------------------------------------ touchpad

Watcher g_pad;
std::string g_pad_path;

bool bit(const std::string& file, int n) {  // sysfs writes bit masks as hexadecimal words, the highest first
    std::ifstream f(file);
    std::vector<unsigned long> w;
    for (std::string s; f >> s;) w.push_back(std::strtoul(s.c_str(), nullptr, 16));
    const size_t per = sizeof(unsigned long) * 8, i = (size_t)n / per;
    return i < w.size() && (w[w.size() - 1 - i] >> ((size_t)n % per) & 1);
}
std::string find_touchpad() {
    std::string found;
    if (DIR* d = opendir("/sys/class/input")) {
        while (const dirent* e = readdir(d)) {
            const std::string n = e->d_name, s = "/sys/class/input/" + n + "/device/";
            if (n.rfind("event", 0) == 0 && bit(s + "properties", INPUT_PROP_POINTER) && bit(s + "capabilities/abs", ABS_MT_POSITION_X) &&
                bit(s + "capabilities/key", BTN_TOOL_FINGER))
                found = "/dev/input/" + n;
        }
        closedir(d);
    }
    return found;
}

struct Slots {
    static constexpr int Max = 16;
    int id[Max], x[Max], y[Max], p[Max], now = 0;
    input_absinfo ax{}, ay{}, ap{};

    static bool range(int fd, int code, input_absinfo& a) { return ioctl(fd, EVIOCGABS(code), &a) >= 0 && a.maximum > a.minimum; }
    // Everything as the kernel has it now: at the start, and when events got lost
    bool sync(int fd) {
        if (!range(fd, ABS_MT_POSITION_X, ax) || !range(fd, ABS_MT_POSITION_Y, ay)) return false;
        if (!range(fd, ABS_MT_PRESSURE, ap)) ap = {};
        std::fill(id, id + Max, -1);
        const auto all = [&](int code, int* to) {
            struct { uint32_t code; int32_t v[Max]; } q{(uint32_t)code, {}};
            if (code == ABS_MT_TRACKING_ID) std::fill(q.v, q.v + Max, -1);
            if (ioctl(fd, EVIOCGMTSLOTS(sizeof(q)), &q) >= 0) std::copy(q.v, q.v + Max, to);
        };
        all(ABS_MT_TRACKING_ID, id);
        all(ABS_MT_POSITION_X, x);
        all(ABS_MT_POSITION_Y, y);
        all(ABS_MT_PRESSURE, p);
        input_absinfo s{};
        now = ioctl(fd, EVIOCGABS(ABS_MT_SLOT), &s) >= 0 ? s.value : 0;
        return true;
    }
    void set(int code, int v) {
        if (code == ABS_MT_SLOT) now = v;
        if (now < 0 || now >= Max) return;
        if (code == ABS_MT_TRACKING_ID) id[now] = v;
        if (code == ABS_MT_POSITION_X) x[now] = v;
        if (code == ABS_MT_POSITION_Y) y[now] = v;
        if (code == ABS_MT_PRESSURE) p[now] = v;
    }
    std::vector<Touch> list() const {
        std::vector<Touch> out;
        const auto part = [](int v, const input_absinfo& a) { return (double)(v - a.minimum) / (a.maximum - a.minimum); };
        for (int i = 0; i < Max; i++)
            if (id[i] >= 0) out.push_back({id[i], part(x[i], ax), part(y[i], ay), ap.maximum > ap.minimum ? std::clamp(part(p[i], ap), 0.0, 1.0) : -1});
        return out;
    }
};

void pad_thread(int wake, int fd) {
    Slots s;
    pollfd fds[2] = {{wake, POLLIN, 0}, {fd, POLLIN, 0}};
    double looked = -1000;
    bool front = false, lost = false;
    if (s.sync(fd))
        for (;;) {
            // the kernel sends touchpads to whoever may read them, so drop what isn't meant for the game
            if (steady_ms() - looked > 100) {
                looked = steady_ms();
                const bool f = game_in_front();
                if (f != front) on_touches(f ? s.list() : std::vector<Touch>());
                front = f;
            }
            fds[0].revents = fds[1].revents = 0;
            if (poll(fds, 2, 100) < 0 && errno != EINTR) break;
            if (fds[0].revents || (fds[1].revents & (POLLERR | POLLHUP))) break;
            input_event ev[64];
            ssize_t n;
            while ((n = read(fd, ev, sizeof(ev))) > 0)
                for (size_t i = 0; i < (size_t)n / sizeof(input_event); i++) {
                    if (ev[i].type == EV_SYN && ev[i].code == SYN_DROPPED) lost = true;
                    if (ev[i].type == EV_ABS && !lost) s.set(ev[i].code, ev[i].value);
                    if (ev[i].type == EV_SYN && ev[i].code == SYN_REPORT) {
                        if (lost) s.sync(fd);
                        lost = false;
                        if (front) on_touches(s.list());
                    }
                }
        }
    on_touches({});
    close(fd);
}

// ------------------------------------------------------------------------------------------------ lights

xcb_extension_t g_xkb = {"XKEYBOARD", 0};
constexpr uint16_t CoreKeyboard = 0x100;
struct Maps {  // of the first three indicators: Caps Lock, Num Lock, Scroll Lock
    uint8_t b[36];
};
bool g_held = false;
uint8_t g_on = 0;       // the three lamps
uint8_t g_by_hand = 0;  // lamps that some program had lit by hand before. The X server keeps that apart: hand-lit OR wanted by the lock
Maps g_maps;       // how they were tied to the locks
int g_guard = -1;  // the pipe to the second process

bool xkb(xcb_connection_t* c) {
    const auto* e = xcb_get_extension_data(c, &g_xkb);
    if (!e || !e->present) return false;
    struct { uint8_t a, b; uint16_t l; uint16_t major, minor; } req{0, 0, 0, 1, 0};
    const auto r = receive(c, send(c, &g_xkb, 0, &req, sizeof(req), true));
    return r && r.get()[1] != 0;
}
struct Question {
    uint8_t a = 0, b = 0;
    uint16_t l = 0, device = CoreKeyboard, pad = 0;
    uint32_t which = 7;
};
// The maps, and which lamps the keyboard really has
bool read_maps(Maps& m, uint32_t& real) {
    Question q;
    const auto r = receive(g_x, send(g_x, &g_xkb, 13, &q, sizeof(q), true));
    if (!r || u32(r.get() + 4) < 9) return false;
    real = u32(r.get() + 12);
    std::memcpy(m.b, r.get() + 32, sizeof(m.b));
    return true;
}
uint8_t lamps() {
    Question q;
    const auto r = receive(g_x, send(g_x, &g_xkb, 12, &q, 8, true));
    return r ? (uint8_t)(u32(r.get() + 8) & 7) : 0;
}
// The lamps as the locks want them: each map names the modifiers that light it
uint8_t wanted(const Maps& m) {
    Question q;
    const auto r = receive(g_x, send(g_x, &g_xkb, 4, &q, 8, true));
    if (!r) return 0;
    const uint8_t locked = r.get()[11];
    uint8_t out = 0;
    for (int i = 0; i < 3; i++)
        if (locked & m.b[i * 12 + 4]) out |= (uint8_t)(1 << i);
    return out;
}
void write_maps(const Maps& m) {
    struct { Question q; Maps m; } req;
    req.m = m;
    send(g_x, &g_xkb, 14, &req, sizeof(req), false);
}
void write_lamps(uint8_t on) {
    for (uint32_t i = 0; i < 3; i++) {
        const uint32_t v[2] = {i + 1, (uint32_t)(on >> i & 1)};
        xcb_change_keyboard_control(g_x, XCB_KB_LED | XCB_KB_LED_MODE, v);
    }
}

// The second process. After fork() only system calls are allowed, so its message to the X server is ready beforehand. It waits for
// one byte from the game (all is well) or for the end of the pipe: then the game is gone, and it puts the lamps back.
void guard_process(int pipe_end, int x, const uint8_t* message, size_t size) {
    setsid();
    prctl(PR_SET_NAME, "gdi-lights");
    // keep nothing else of the game open: its window would stay
    const int a = std::min(pipe_end, x), b = std::max(pipe_end, x);
    const auto close_from = [](int lo, int hi) {
        if (lo > hi) return;
#ifdef SYS_close_range
        if (syscall(SYS_close_range, (unsigned)lo, (unsigned)hi, 0) == 0) return;
#endif
        rlimit r{};
        getrlimit(RLIMIT_NOFILE, &r);
        for (int i = lo; i <= std::min(hi, (int)std::min<rlim_t>(r.rlim_cur, 65536)); i++) close(i);
    };
    close_from(0, a - 1);
    close_from(a + 1, b - 1);
    close_from(b + 1, 0x7ffffffe);
    char q;
    ssize_t n;
    while ((n = read(pipe_end, &q, 1)) < 0 && errno == EINTR) {}
    if (n == 0) {
        fcntl(x, F_SETFL, fcntl(x, F_GETFL) & ~O_NONBLOCK);
        size_t at = 0;
        while (at < size) {
            const ssize_t w = write(x, message + at, size - at);
            if (w < 0 && errno != EINTR) _exit(1);
            if (w > 0) at += (size_t)w;
        }
        // the last request wants an answer: when it comes, the others are done
        pollfd p{x, POLLIN, 0};
        poll(&p, 1, 2000);
    }
    _exit(0);
}

void start_guard(const Maps& maps, uint8_t on) {
    xcb_connection_t* c = xcb_connect(nullptr, nullptr);
    if (xcb_connection_has_error(c) || !xkb(c)) {
        xcb_disconnect(c);
        return;
    }
    std::vector<uint8_t> m;
    const auto add = [&m](const void* p, size_t n) { m.insert(m.end(), (const uint8_t*)p, (const uint8_t*)p + n); };
    for (uint32_t i = 0; i < 3; i++) {
        const struct { uint8_t op, pad; uint16_t length; uint32_t mask, led, mode; } r{XCB_CHANGE_KEYBOARD_CONTROL, 0, 4, XCB_KB_LED | XCB_KB_LED_MODE, i + 1, (uint32_t)(on >> i & 1)};
        add(&r, sizeof(r));
    }
    Question q;
    q.a = xcb_get_extension_data(c, &g_xkb)->major_opcode;
    q.b = 14;
    q.l = (uint16_t)((sizeof(Question) + sizeof(Maps)) / 4);
    add(&q, sizeof(q));
    add(&maps, sizeof(maps));
    const struct { uint8_t op, pad; uint16_t length; } last{XCB_GET_INPUT_FOCUS, 0, 1};
    add(&last, sizeof(last));

    int p[2];
    if (pipe2(p, O_CLOEXEC) == 0) {
        const pid_t child = fork();
        if (child == 0) {
            // once more, so that the game never has to wait for it to end
            if (fork() == 0) {
                close(p[1]);
                guard_process(p[0], xcb_get_file_descriptor(c), m.data(), m.size());
            }
            _exit(0);
        }
        close(p[0]);
        if (child > 0) {
            waitpid(child, nullptr, 0);
            g_guard = p[1];
        } else
            close(p[1]);
    }
    // xcb_disconnect would shut the connection down for the second process too, so only this end of it is closed. What
    // libxcb keeps in memory for it is small, and there is one per time the lights are taken
    if (g_guard >= 0)
        close(xcb_get_file_descriptor(c));
    else
        xcb_disconnect(c);
}
void stop_guard() {
    if (g_guard < 0) return;
    if (write(g_guard, "q", 1) < 0) {}  // it is gone already
    close(g_guard);
    g_guard = -1;
}

const char* NoX = "there is no X11 display";

}  // namespace

const char* name() { return !connect() ? "linux, no display" : g_wayland ? "linux-xwayland" : "linux-x11"; }
bool desktop() { return true; }

int available(int input) {
    switch (input) {
        case Lid: return fail(NotSupported, "Linux doesn't tell the angle of the lid in a common way");
        case Pressure: return fail(NotSupported, "Linux touchpads have no pressure stages");
        case Touches: {
            const std::string p = find_touchpad();
            if (p.empty()) return fail(NotAvailable, "no touchpad was found");
            return access(p.c_str(), R_OK) == 0 ? (int)Ok : fail(PermissionNeeded, "the player's account must be in the group \"input\" to read " + p);
        }
        case Typing: return !connect() ? fail(NotSupported, NoX) : game_window() ? (int)Ok : fail(NoWindow);
        case Lights: return light_available(0) == Ok || light_available(1) == Ok ? (int)Ok : light_available(2);
        default: return connect() ? (int)Ok : fail(NotSupported, NoX);
    }
}

int set_window_handle(double handle) {
    if (!connect()) return fail(NotSupported, NoX);
    const auto w = (xcb_window_t)handle;
    if (w) {
        Reply<xcb_get_geometry_reply_t> g(xcb_get_geometry_reply(g_x, xcb_get_geometry(g_x, w), nullptr));
        if (!g || pid_of(w) != (long)getpid()) return fail(NoWindow, "the handle is not a window of this game");
    }
    g_forced = w;
    return Ok;
}

int lid_start() { return fail(NotSupported); }
void lid_stop() {}
double lid_read() { return -1; }

int trackpad_start() {
    const std::string p = find_touchpad();
    const int fd = open(p.c_str(), O_RDONLY | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) return fail(errno == EACCES ? PermissionNeeded : Failed, "can't open " + p + ": " + std::strerror(errno));
    if (!connect() || !g_pad.start([fd](int wake) { pad_thread(wake, fd); })) {
        close(fd);
        return fail(Failed);
    }
    return Ok;
}
void trackpad_stop() { g_pad.stop(); }

int typing_start() {
    const xcb_window_t w = game_window();
    if (!w) return fail(NoWindow);
    xcb_connection_t* c = xcb_connect(nullptr, nullptr);
    const uint32_t mask = XCB_EVENT_MASK_KEY_PRESS | XCB_EVENT_MASK_KEY_RELEASE;
    Reply<xcb_generic_error_t> err(xcb_connection_has_error(c) ? nullptr : xcb_request_check(c, xcb_change_window_attributes_checked(c, w, XCB_CW_EVENT_MASK, &mask)));
    if (xcb_connection_has_error(c) || err || !g_typing.start([c](int wake) { typing_thread(wake, c); })) {
        xcb_disconnect(c);
        g_game = 0;
        return fail(Failed, "the X server didn't give the keys of the game's window");
    }
    return Ok;
}
void typing_stop() { g_typing.stop(); }
double typing_now() { return steady_ms(); }

int windows_coverage() { return !connect() ? CoverNone : g_wayland ? CoverOnlyX11 : CoverAll; }

int windows_list(std::vector<Window>& out, Rect& desktop) {
    if (!connect()) return fail(NotSupported, NoX);
    const xcb_window_t game = game_window();
    Reply<xcb_get_geometry_reply_t> root(xcb_get_geometry_reply(g_x, xcb_get_geometry(g_x, g_root), nullptr));
    if (!root) return fail(Failed);
    desktop = {0, 0, (double)root->width, (double)root->height};
    const Property list = property(g_root, "_NET_CLIENT_LIST_STACKING"), here = property(g_root, "_NET_CURRENT_DESKTOP");
    // all questions first, then all answers: one trip to the server instead of eight for each window
    struct Asked {
        xcb_window_t w;
        xcb_get_window_attributes_cookie_t attributes;
        xcb_get_geometry_cookie_t geometry;
        xcb_translate_coordinates_cookie_t place;
        xcb_query_tree_cookie_t tree;
        xcb_get_property_cookie_t type, state, desk, frame, shadow;
    };
    std::vector<Asked> asked;
    for (size_t i = list.count(); i-- > 0;) {  // the list goes from the bottom to the top
        const xcb_window_t w = list[i];
        asked.push_back({w, xcb_get_window_attributes(g_x, w), xcb_get_geometry(g_x, w), xcb_translate_coordinates(g_x, w, g_root, 0, 0), xcb_query_tree(g_x, w),
                         ask(w, "_NET_WM_WINDOW_TYPE"), ask(w, "_NET_WM_STATE"), ask(w, "_NET_WM_DESKTOP"), ask(w, "_NET_FRAME_EXTENTS"), ask(w, "_GTK_FRAME_EXTENTS")});
    }
    const xcb_atom_t hidden = atom("_NET_WM_STATE_HIDDEN"), dock = atom("_NET_WM_WINDOW_TYPE_DOCK"), background = atom("_NET_WM_WINDOW_TYPE_DESKTOP");
    for (const Asked& a : asked) {
        Reply<xcb_get_window_attributes_reply_t> at(xcb_get_window_attributes_reply(g_x, a.attributes, nullptr));
        Reply<xcb_get_geometry_reply_t> g(xcb_get_geometry_reply(g_x, a.geometry, nullptr));
        Reply<xcb_translate_coordinates_reply_t> p(xcb_translate_coordinates_reply(g_x, a.place, nullptr));
        Reply<xcb_query_tree_reply_t> tree(xcb_query_tree_reply(g_x, a.tree, nullptr));
        const Property type = answer(a.type), state = answer(a.state), desk = answer(a.desk), frame = answer(a.frame), shadow = answer(a.shadow);
        if (!at || !g || !p || !tree || at->map_state != XCB_MAP_STATE_VIEWABLE) continue;  // closed or minimised
        if (type.has(dock) || type.has(background) || state.has(hidden)) continue;
        if (desk.count() > 0 && here.count() > 0 && desk[0] != 0xffffffff && desk[0] != here[0]) continue;
        Window w{(double)a.w, (double)p->dst_x, (double)p->dst_y, (double)g->width, (double)g->height, a.w == game};
        // left, right, top, bottom. A window that sits on the root itself has no frame, whatever an old property says
        if (frame.count() == 4 && tree->parent != g_root) {
            w.x -= frame[0];
            w.y -= frame[2];
            w.w += frame[0] + frame[1];
            w.h += frame[2] + frame[3];
        }
        // programs that draw their own frame count its shadow as part of the window
        if (shadow.count() == 4) {
            w.x += shadow[0];
            w.y += shadow[2];
            w.w -= (double)shadow[0] + shadow[1];
            w.h -= (double)shadow[2] + shadow[3];
        }
        if (w.w >= 8 && w.h >= 8) out.push_back(w);
    }
    if (!xcb_connection_has_error(g_x)) return Ok;
    return fail(Failed, "the X server is gone");
}

int window_text(double id, bool title, std::string& out) {
    const auto w = (xcb_window_t)id;
    Reply<xcb_get_geometry_reply_t> g(xcb_get_geometry_reply(g_x, xcb_get_geometry(g_x, w), nullptr));
    if (!g) return fail(InvalidArgument, "unknown window");
    if (title) {
        out = property(w, "_NET_WM_NAME").text();
        if (out.empty()) out = property(w, "WM_NAME").text();
        return Ok;
    }
    // WM_CLASS has two names with a zero after each: the second one is the program's
    const std::string c = property(w, "WM_CLASS").text();
    const size_t zero = c.find('\0');
    if (zero != std::string::npos) out = c.substr(zero + 1, c.find('\0', zero + 1) - zero - 1);
    if (out.empty()) {
        std::ifstream f("/proc/" + std::to_string(pid_of(w)) + "/comm");
        std::getline(f, out);
    }
    return Ok;
}

int light_available(int light) {
    if (!connect()) return fail(NotSupported, NoX);
    if (g_wayland) return fail(NotSupported, "on Wayland only the desktop itself can switch the keyboard's lamps");
    static const bool has = xkb(g_x);
    Maps m;
    uint32_t real = 0;
    if (!has || !read_maps(m, real)) return fail(NotSupported, "the X server has no XKB");
    return real >> light & 1 ? (int)Ok : fail(NotAvailable, "the keyboard has no such lamp");
}
bool light_get(int light) { return lamps() >> light & 1; }
int light_set(int light, bool on) {
    if (!g_held) {
        uint32_t real = 0;
        if (!read_maps(g_maps, real)) return fail(Failed);
        g_on = lamps();
        g_by_hand = g_on & (uint8_t)~wanted(g_maps);
        start_guard(g_maps, g_by_hand);
        Maps loose{};
        for (int i = 0; i < 3; i++) loose.b[i * 12] = 0x40;  // not automatic, and free to be switched
        write_maps(loose);
        write_lamps(g_on);
        g_held = true;
    }
    g_on = on ? (uint8_t)(g_on | 1 << light) : (uint8_t)(g_on & ~(1 << light));
    write_lamps(g_on);
    xcb_flush(g_x);
    return Ok;
}
int lights_release() {
    if (!g_held) return Ok;
    g_held = false;
    write_lamps(g_by_hand);  // before the maps go back: a lamp left lit by hand would not go out with its lock any more
    write_maps(g_maps);
    lamps();  // its answer comes after the server has done the rest
    stop_guard();
    return Ok;
}

void shutdown() {
    std::lock_guard<std::mutex> l(g_lock);
    if (g_x) xcb_disconnect(g_x);
    g_x = nullptr;
    g_atoms.clear();
    g_pids.clear();
    g_game = g_forced = 0;
}

}  // namespace gdi::plat
