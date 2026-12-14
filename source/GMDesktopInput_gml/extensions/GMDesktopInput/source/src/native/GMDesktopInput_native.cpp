// GMDesktopInput: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in core/ and platform/.
#include "GMDesktopInput_native.h"
#include "gdi_core.h"

using gm::wire::GMFunction;
using std::int32_t;

// What fits in the 64 KB a list comes back in; the ones in front come first (tools/patch_callbacks_web.py makes the room)
static constexpr size_t MaxWindows = 1400, MaxPlatforms = 2000;

std::string desktop_input_get_version() { return gdi::version(); }
int32_t desktop_input_last_error_code() { return gdi::last_code(); }
std::string desktop_input_last_error() { return gdi::last_text(); }
bool desktop_input_is_available(int32_t input) { return gdi::availability(input) == gdi::Ok; }
int32_t desktop_input_get_availability(int32_t input) { return gdi::availability(input); }
int32_t desktop_input_set_window_handle(double handle) { return gdi::set_window_handle(handle); }
void desktop_input_shutdown() { gdi::shutdown(); }

// ------------------------------------------------------------------------------------------------ lid

int32_t desktop_input_lid_start(double min_change, const GMFunction& callback) {
    return gdi::lid_start(min_change, [cb = callback](const gdi::LidEvent& e) {
        gm_structs::DesktopInputLidEvent g{};
        g.angle = e.angle;
        g.previous = e.previous;
        g.velocity = e.velocity;
        cb.call(g);
    });
}
int32_t desktop_input_lid_stop() { return gdi::lid_stop(); }
bool desktop_input_lid_is_active() { return gdi::lid_active(); }
double desktop_input_lid_get_angle() { return gdi::lid_angle(); }
double desktop_input_lid_get_velocity() { return gdi::lid_velocity(); }

// ------------------------------------------------------------------------------------------------ trackpad

int32_t desktop_input_trackpad_start(const GMFunction& callback) {
    return gdi::trackpad_start([cb = callback](const gdi::PressureEvent& e) {
        gm_structs::DesktopInputPressureEvent g{};
        g.stage = e.stage;
        g.previous = e.previous;
        g.pressure = e.pressure;
        cb.call(g);
    });
}
int32_t desktop_input_trackpad_stop() { return gdi::trackpad_stop(); }
bool desktop_input_trackpad_is_active() { return gdi::trackpad_active(); }
int32_t desktop_input_trackpad_get_stage() {
    int stage = 0;
    double pressure = 0;
    gdi::trackpad_read(stage, pressure);
    return stage;
}
double desktop_input_trackpad_get_pressure() {
    int stage = 0;
    double pressure = 0;
    gdi::trackpad_read(stage, pressure);
    return pressure;
}
gm_structs::DesktopInputTouchList desktop_input_trackpad_get_touches() {
    gm_structs::DesktopInputTouchList out{};
    std::vector<gdi::Touch> touches;
    out.error = gdi::trackpad_touches(touches);
    for (const auto& t : touches) {
        gm_structs::DesktopInputTouch g{};
        g.id = t.id;
        g.x = t.x;
        g.y = t.y;
        g.pressure = t.pressure;
        out.touches.push_back(g);
    }
    out.count = (int32_t)out.touches.size();
    return out;
}

// ------------------------------------------------------------------------------------------------ typing

int32_t desktop_input_typing_start(double pause_ms, const GMFunction& callback) {
    return gdi::typing_start(pause_ms, [cb = callback](const gdi::TypingEvent& e) {
        gm_structs::DesktopInputTypingEvent g{};
        g.type = e.type;
        g.gap_ms = e.gap_ms;
        g.count = e.count;
        g.duration_ms = e.duration_ms;
        g.keys_per_second = e.kps;
        g.steadiness = e.steadiness;
        cb.call(g);
    });
}
int32_t desktop_input_typing_stop() { return gdi::typing_stop(); }
bool desktop_input_typing_is_active() { return gdi::typing_active(); }
gm_structs::DesktopInputTyping desktop_input_typing_get() {
    gdi::TypingState s;
    gm_structs::DesktopInputTyping g{};
    g.error = gdi::typing_read(s);
    g.keys_per_second = s.kps;
    g.words_per_minute = s.kps * 12;
    g.steadiness = s.steadiness;
    g.in_burst = s.in_burst;
    g.burst_count = s.burst_count;
    g.burst_ms = s.burst_ms;
    g.since_last_ms = s.since_last;
    g.total = s.total;
    return g;
}
int32_t desktop_input_typing_reset() { return gdi::typing_reset(); }

// ------------------------------------------------------------------------------------------------ windows

int32_t desktop_input_windows_start(double rate, const GMFunction& callback) {
    return gdi::windows_start(rate, [cb = callback](const gdi::WindowsEvent& e) {
        gm_structs::DesktopInputWindowsEvent g{};
        g.version = e.version;
        g.added = e.added;
        g.removed = e.removed;
        g.moved = e.moved;
        g.order_changed = e.order_changed;
        cb.call(g);
    });
}
int32_t desktop_input_windows_stop() { return gdi::windows_stop(); }
bool desktop_input_windows_is_active() { return gdi::windows_active(); }
int32_t desktop_input_windows_get_coverage() { return gdi::windows_coverage(); }
gm_structs::DesktopInputWindowList desktop_input_windows_get() {
    gdi::WindowsState s;
    gm_structs::DesktopInputWindowList out{};
    out.error = gdi::windows_read(s);
    out.version = s.version;
    out.desktop_x = s.desktop.x;
    out.desktop_y = s.desktop.y;
    out.desktop_width = s.desktop.w;
    out.desktop_height = s.desktop.h;
    for (const auto& w : s.list) {
        if (out.windows.size() == MaxWindows) break;
        gm_structs::DesktopInputWindow g{};
        g.id = w.id;
        g.x = w.x;
        g.y = w.y;
        g.width = w.w;
        g.height = w.h;
        g.order = (int32_t)out.windows.size();
        g.is_game = w.game;
        out.windows.push_back(g);
    }
    out.count = (int32_t)out.windows.size();
    return out;
}
gm_structs::DesktopInputPlatformList desktop_input_windows_get_platforms(double min_width, bool with_game) {
    gdi::WindowsState s;
    gm_structs::DesktopInputPlatformList out{};
    if (!(min_width >= 0)) {
        out.error = gdi::fail(gdi::InvalidArgument, "min_width must be 0 or more");
        return out;
    }
    out.error = gdi::windows_read(s);
    out.version = s.version;
    for (const auto& p : gdi::platforms(s.list, min_width, with_game)) {
        if (out.platforms.size() == MaxPlatforms) break;
        gm_structs::DesktopInputPlatform g{};
        g.window = p.window;
        g.x = p.x;
        g.y = p.y;
        g.width = p.w;
        out.platforms.push_back(g);
    }
    out.count = (int32_t)out.platforms.size();
    return out;
}
std::string desktop_input_window_get_title(double id) {
    std::string s;
    gdi::window_text(id, true, s);
    return s;
}
std::string desktop_input_window_get_app(double id) {
    std::string s;
    gdi::window_text(id, false, s);
    return s;
}

// ------------------------------------------------------------------------------------------------ lights

bool desktop_input_light_is_available(int32_t light) { return gdi::light_available(light) == gdi::Ok; }
bool desktop_input_light_get(int32_t light) { return gdi::light_get(light); }
int32_t desktop_input_light_set(int32_t light, bool on) { return gdi::light_set(light, on); }
int32_t desktop_input_lights_release() { return gdi::lights_release(); }
bool desktop_input_lights_are_held() { return gdi::lights_held(); }

// ------------------------------------------------------------------------------------------------ made-up input

int32_t desktop_input_test_mode(int32_t input, bool enable) { return gdi::test_mode(input, enable); }
int32_t desktop_input_test_lid(double angle) { return gdi::test_lid(angle); }
int32_t desktop_input_test_pressure(int32_t stage, double pressure) { return gdi::test_pressure(stage, pressure); }
int32_t desktop_input_test_touch(int32_t id, double x, double y, bool down) { return gdi::test_touch(id, x, y, down); }
int32_t desktop_input_test_typing(double ms, bool key) { return gdi::test_typing(ms, key); }
int32_t desktop_input_test_window(double id, double x, double y, double width, double height) { return gdi::test_window(id, x, y, width, height); }
int32_t desktop_input_test_window_order(double id, bool front) { return gdi::test_window_order(id, front); }
