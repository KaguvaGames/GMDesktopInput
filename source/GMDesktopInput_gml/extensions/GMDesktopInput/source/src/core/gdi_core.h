// GMDesktopInput: what the API layer (native/GMDesktopInput_native.cpp), the engine (core/) and the platforms (platform/) share.
// No GameMaker and no system headers here, so tests/core_test.cpp can build the engine alone.
#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <vector>

namespace gdi {

enum Code { Ok = 0, NotSupported = -1, NotAvailable = -2, PermissionNeeded = -3, InvalidArgument = -4, NoWindow = -5, NotStarted = -6, Failed = -7 };
enum Input { Lid = 0, Pressure = 1, Touches = 2, Typing = 3, Windows = 4, Lights = 5, InputCount = 6 };
enum Coverage { CoverNone = 0, CoverAll = 1, CoverOnlyX11 = 2 };

struct Window {
    double id = 0, x = 0, y = 0, w = 0, h = 0;
    bool game = false;
};
struct Rect {
    double x = 0, y = 0, w = 0, h = 0;
};
struct Platform {
    double window = 0, x = 0, y = 0, w = 0;
};
struct Touch {
    int id = 0;
    double x = 0, y = 0, pressure = -1;
};

struct LidEvent {
    double angle = 0, previous = 0, velocity = 0;
};
struct PressureEvent {
    int stage = 0, previous = 0;
    double pressure = 0;
};
struct TypingEvent {
    int type = 0;  // 0 stroke, 1 burst started, 2 burst ended
    double gap_ms = 0, duration_ms = 0, kps = 0, steadiness = 0;
    int count = 0;
};
struct WindowsEvent {
    int version = 0;
    std::vector<double> added, removed, moved;
    bool order_changed = false;
};
struct TypingState {
    double kps = 0, steadiness = 0, burst_ms = 0, since_last = -1;
    bool in_burst = false;
    int burst_count = 0, total = 0;
};
struct WindowsState {
    int version = 0;
    Rect desktop;
    std::vector<Window> list;
};

// The rhythm of key presses: only their times come in, and only the last few are kept. All times in ms on any one clock.
class Rhythm {
public:
    void start(double pause_ms);
    void reset();
    // Both add what happened to `out`, in order
    void key(double t, std::vector<TypingEvent>& out);
    void tick(double now, std::vector<TypingEvent>& out);
    TypingState state(double now) const;

private:
    void end(std::vector<TypingEvent>& out);
    double speed(double now) const;
    double steady() const;
    static constexpr int Keep = 24;  // key times looked at for speed and steadiness
    std::vector<double> times_;      // of this burst, the last `Keep`
    double pause_ = 700, first_ = 0, last_ = -1;
    int count_ = 0, total_ = 0;
    double sum_ = 0, sum2_ = 0;  // gaps of the whole burst, for its last event
};

// The pieces of top edges no window in front covers, top to bottom, then left to right
std::vector<Platform> platforms(const std::vector<Window>& front_to_back, double min_width, bool with_game);
// What changed between two looks; false when nothing did
bool compare(const std::vector<Window>& before, const std::vector<Window>& now, WindowsEvent& out);

// ------------------------------------------------------------------------------------------------ the engine

// The last error. Each thread has its own, so the engine's thread can't write over the game's
void ok();
int fail(int code, const std::string& text = "");
int last_code();
std::string last_text();

std::string version();
int availability(int input);  // sets the last error
int set_window_handle(double handle);
void shutdown();

int lid_start(double min_change, std::function<void(const LidEvent&)> cb);
int lid_stop();
bool lid_active();
double lid_angle();
double lid_velocity();

int trackpad_start(std::function<void(const PressureEvent&)> cb);
int trackpad_stop();
bool trackpad_active();
void trackpad_read(int& stage, double& pressure);
int trackpad_touches(std::vector<Touch>& out);

int typing_start(double pause_ms, std::function<void(const TypingEvent&)> cb);
int typing_stop();
bool typing_active();
int typing_read(TypingState& out);
int typing_reset();

int windows_start(double rate, std::function<void(const WindowsEvent&)> cb);
int windows_stop();
bool windows_active();
int windows_coverage();
int windows_read(WindowsState& out);
int window_text(double id, bool title, std::string& out);

int light_available(int light);
bool light_get(int light);
int light_set(int light, bool on);
int lights_release();
bool lights_held();

int test_mode(int input, bool enable);
int test_lid(double angle);
int test_pressure(int stage, double pressure);
int test_touch(int id, double x, double y, bool down);
int test_typing(double ms, bool key);
int test_window(double id, double x, double y, double w, double h);
int test_window_order(double id, bool front);

// What the platforms send, from any thread; ignored unless the input is started
void on_key(double t_ms);  // a key went down in the game's window, on the clock of plat::typing_now
void on_pressure(int stage, double pressure);
void on_touches(std::vector<Touch> touches);

// ------------------------------------------------------------------------------------------------ one per platform

// Every function that can fail returns a Code and may set the words with fail(). Called from the game's thread, except
// lid_read, windows_list and typing_now: the engine's own thread calls those too.
namespace plat {
const char* name();
bool desktop();                 // false on phones: not even made-up input
int available(int input);       // a Code; fail() when not Ok
int set_window_handle(double);
int lid_start();
void lid_stop();
double lid_read();              // degrees, below 0 when it can't be read now
int trackpad_start();
void trackpad_stop();
int typing_start();
void typing_stop();
double typing_now();            // the clock on_key's times come from
int windows_coverage();
int windows_list(std::vector<Window>& front_to_back, Rect& desktop);
int window_text(double id, bool title, std::string& out);
int light_available(int light);
bool light_get(int light);
int light_set(int light, bool on);  // the first one remembers and takes hold of the lamps
int lights_release();
void shutdown();
}  // namespace plat
}  // namespace gdi
