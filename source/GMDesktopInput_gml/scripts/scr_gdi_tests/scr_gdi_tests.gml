// The autotest. Made-up input checks the logic of every input the same way on Windows, macOS and Linux. Then the real things: the
// desktop's windows, the lock lights, and, with a small helper program running beside the game (tools/*/gdi_helper), windows of
// another program and real key presses in this window and in the other one.

function gt_start()
{
    global.gt_state = { passed: 0, failed: 0, skipped: 0, lines: [], part: "", index: -1, frames: 0, done: false, before: 0, bad: 0, time: 0, wait: undefined, parts: [], s: {}, events: [], seq: 0, helper: false, zoom: 1 };
    var _p = global.gt_state.parts;
    if (desktop_input_get_availability(DesktopInput.DesktopWindows) == DesktopInputError.NotSupported && desktop_input_test_mode(DesktopInput.LidAngle, true) != 0) array_push(_p, ["not supported here", gt_unsupported]);
    else array_push(_p, ["what there is", gt_have], ["wrong arguments", gt_arguments], ["not started", gt_not_started], ["lid", gt_lid], ["a trembling lid", gt_lid_still], ["trackpad", gt_pad],
        ["typing", gt_typing], ["uneven typing", gt_uneven], ["no burst", gt_no_burst], ["windows", gt_windows], ["quiet windows", gt_quiet], ["platforms", gt_platforms], ["many windows", gt_many],
        ["lights", gt_lights], ["callbacks", gt_callbacks], ["the real windows", gt_real_windows], ["the real lights", gt_real_lights],
        ["the real trackpad", gt_real_pad], ["the helper", gt_helper], ["another window", gt_other_window], ["real keys", gt_real_keys], ["lamps from outside", gt_lamps], ["shutdown", gt_shutdown]);
    // tools/linux/gdi_run_linux.sh: a second run, with a made-up touchpad in the Linux kernel
    if (gt_kernel_pad()) global.gt_state.parts = [["what there is", gt_have], ["not started", gt_not_started], ["the real trackpad", gt_real_pad], ["shutdown", gt_shutdown]];
}
function gt_kernel_pad() { return os_type == os_linux && environment_get_variable("GMDESKTOPINPUT_PAD") != ""; }

/// Call every frame until global.gt_state.done
function gt_step()
{
    var _t = global.gt_state;
    if (_t.done) return;
    _t.frames++;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (get_timer() - _t.time < 60000000) return;
            gt_ok(false, "this never ended");
        }
        _t.wait = undefined;
    }
    if (_t.index >= 0) gt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms");
    _t.index++;
    _t.frames = 0;
    if (_t.index >= array_length(_t.parts)) { _t.part = ""; _t.done = true; return; }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.s = {};
    _t.events = [];
    var _f = _t.parts[_t.index][1];
    _t.wait = _f();
}
function gt_log(_line) { array_push(global.gt_state.lines, _line); show_debug_message("GDI: " + _line); }
function gt_ok(_good, _what)
{
    if (_good) { global.gt_state.passed++; return true; }
    global.gt_state.failed++;
    if (global.gt_state.failed - global.gt_state.bad <= 12) gt_log($"  FAILED {global.gt_state.part}: {_what}   [{desktop_input_last_error()}]");
    return false;
}
function gt_skip(_what) { global.gt_state.skipped++; gt_log($"  not checked: {_what}"); }
function gt_same(_value, _expected, _what) { return gt_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function gt_near(_value, _expected, _slack, _what) { return gt_ok(is_real(_value) && abs(_value - _expected) <= _slack, $"{_what}: {_value}, expected {_expected}"); }
/// An error code, and the same in last_error_code and last_error
function gt_code(_code, _expected, _what) { return gt_ok(_code == _expected && desktop_input_last_error_code() == _expected && (desktop_input_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }
function gt_ms() { return (get_timer() - global.gt_state.time) / 1000; }
/// A callback that writes the events down. Each part has its own list: late events of the one before don't get in
function gt_ear() { return method({ list: global.gt_state.events }, function(_e) { array_push(list, _e); }); }
function gt_count() { return array_length(global.gt_state.events); }
/// Steps one after the other, for parts that wait: each is called every frame until it returns true. "ms" is the time since the step began
function gt_steps(_steps)
{
    return method({ steps: _steps, at: 0, since: get_timer() }, function()
    {
        var _f = steps[at];
        global.gt_state.s.ms = (get_timer() - since) / 1000;
        if (_f(global.gt_state.s) != true) return false;
        at++;
        since = get_timer();
        return at >= array_length(steps);
    });
}

// ------------------------------------------------------------------------------------------------ phones and browsers

function gt_unsupported()
{
    var _no = DesktopInputError.NotSupported, _nothing = function(_e) { gt_ok(false, "an event"); };
    gt_ok(string_pos("GMDesktopInput 1.", desktop_input_get_version()) == 1, desktop_input_get_version());
    for (var _i = 0; _i < 6; _i++)
    {
        gt_same(desktop_input_is_available(_i), false, $"is_available {_i}");
        gt_code(desktop_input_get_availability(_i), _no, $"get_availability {_i}");
        gt_code(desktop_input_test_mode(_i, true), _no, $"test_mode {_i}");
    }
    gt_code(desktop_input_lid_start(1, _nothing), _no, "lid_start");
    gt_code(desktop_input_trackpad_start(_nothing), _no, "trackpad_start");
    gt_code(desktop_input_typing_start(700, _nothing), _no, "typing_start");
    gt_code(desktop_input_windows_start(30, _nothing), _no, "windows_start");
    gt_ok(!desktop_input_lid_is_active() && !desktop_input_trackpad_is_active() && !desktop_input_typing_is_active() && !desktop_input_windows_is_active(), "nothing is active");
    gt_same(desktop_input_lid_get_angle(), -1, "lid angle");
    gt_same(desktop_input_lid_get_velocity(), 0, "lid velocity");
    gt_same(desktop_input_trackpad_get_stage(), 0, "stage");
    gt_same(desktop_input_trackpad_get_pressure(), 0, "pressure");
    var _t = desktop_input_trackpad_get_touches(), _y = desktop_input_typing_get(), _w = desktop_input_windows_get(), _p = desktop_input_windows_get_platforms(20, true);
    gt_ok(_t.error == _no && _t.count == 0 && array_length(_t.touches) == 0, $"touches {_t}");
    gt_ok(_y.error == _no && _y.total == 0 && _y.keys_per_second == 0, $"typing {_y}");
    gt_ok(_w.error == _no && _w.count == 0 && array_length(_w.windows) == 0, $"windows {_w}");
    gt_ok(_p.error == _no && _p.count == 0 && array_length(_p.platforms) == 0, $"platforms {_p}");
    gt_same(desktop_input_windows_get_coverage(), DesktopInputWindowsCoverage.None, "coverage");
    gt_same(desktop_input_window_get_title(1), "", "title");
    gt_same(desktop_input_window_get_app(1), "", "app");
    for (var _i = 0; _i < 3; _i++)
    {
        gt_same(desktop_input_light_is_available(_i), false, "light");
        gt_same(desktop_input_light_get(_i), false, "light_get");
        gt_code(desktop_input_light_set(_i, true), _no, "light_set");
    }
    gt_same(desktop_input_lights_are_held(), false, "held");
    gt_code(desktop_input_test_lid(90), _no, "test_lid");
    gt_code(desktop_input_test_typing(10, true), _no, "test_typing");
    gt_code(desktop_input_test_window(1, 0, 0, 10, 10), _no, "test_window");
    desktop_input_shutdown();
    gt_ok(true, "shutdown");
    return function() { return gt_ms() > 300; };
}

// ------------------------------------------------------------------------------------------------ made-up input

function gt_have()
{
    gt_ok(string_pos("GMDesktopInput 1.", desktop_input_get_version()) == 1, desktop_input_get_version());
    gt_log($"  {desktop_input_get_version()}");
    var _names = ["lid angle", "trackpad pressure", "trackpad fingers", "typing rhythm", "desktop windows", "lock lights"];
    for (var _i = 0; _i < 6; _i++)
    {
        var _a = desktop_input_get_availability(_i), _text = desktop_input_last_error();
        gt_log($"  {_names[_i]}: {_a == 0 ? "yes" : _text}");
        gt_ok(_a == 0 || _a == -1 || _a == -2 || _a == -3 || _a == -5, $"a reason {_a}");
        gt_ok((_a == 0) == (_text == ""), "words for the reason");
        gt_same(desktop_input_is_available(_i), _a == 0, _names[_i]);
    }
    gt_code(desktop_input_get_availability(DesktopInput.TypingRhythm), 0, "typing works on every desktop");
    gt_code(desktop_input_get_availability(DesktopInput.DesktopWindows), 0, "windows work on every desktop");
    if (!desktop_input_is_available(DesktopInput.LidAngle)) { gt_ok(desktop_input_lid_start(1, gt_ear()) < 0, "no sensor, no start"); gt_same(desktop_input_lid_is_active(), false, "lid active"); }
    if (!desktop_input_is_available(DesktopInput.TrackpadPressure) && !desktop_input_is_available(DesktopInput.TrackpadTouches)) gt_ok(desktop_input_trackpad_start(gt_ear()) < 0, "no trackpad, no start");
    return undefined_wait();
}
/// Nothing to wait for
function undefined_wait() { return function() { return true; }; }

function gt_arguments()
{
    var _bad = DesktopInputError.InvalidArgument, _e = gt_ear(), _off = [-1, 6, 999];
    for (var _i = 0; _i < 3; _i++)
    {
        gt_code(desktop_input_get_availability(_off[_i]), _bad, "availability");
        gt_code(desktop_input_test_mode(_off[_i], true), _bad, "test_mode");
        gt_same(desktop_input_is_available(_off[_i]), false, "is_available");
    }
    gt_code(desktop_input_lid_start(-1, _e), _bad, "lid change -1");
    gt_code(desktop_input_lid_start(181, _e), _bad, "lid change 181");
    gt_code(desktop_input_lid_start(NaN, _e), _bad, "lid change NaN");
    gt_code(desktop_input_typing_start(49, _e), _bad, "pause 49");
    gt_code(desktop_input_typing_start(10001, _e), _bad, "pause 10001");
    gt_code(desktop_input_typing_start(infinity, _e), _bad, "pause infinity");
    gt_code(desktop_input_windows_start(0, _e), _bad, "rate 0");
    gt_code(desktop_input_windows_start(61, _e), _bad, "rate 61");
    gt_code(desktop_input_windows_start(NaN, _e), _bad, "rate NaN");
    gt_same(desktop_input_window_get_title(0), "", "title of 0");
    gt_same(desktop_input_last_error_code(), _bad, "title of 0");
    gt_same(desktop_input_window_get_app(NaN), "", "app of NaN");
    gt_same(desktop_input_last_error_code(), _bad, "app of NaN");
    gt_same(desktop_input_window_get_app(987654321987), "", "app of a window there isn't");
    gt_ok(desktop_input_last_error_code() != 0, "app of a window there isn't");
    gt_code(desktop_input_light_set(3, true), _bad, "light 3");
    gt_code(desktop_input_light_set(-1, true), _bad, "light -1");
    gt_same(desktop_input_light_get(7), false, "light 7");
    gt_same(desktop_input_light_is_available(7), false, "light 7");
    gt_code(desktop_input_set_window_handle(-4), _bad, "handle -4");
    gt_code(desktop_input_set_window_handle(1234567), DesktopInputError.NoWindow, "a handle of nothing");
    gt_code(desktop_input_set_window_handle(0), 0, "handle 0");
    gt_code(desktop_input_test_mode(DesktopInput.LidAngle, true), 0, "test_mode");
    gt_code(desktop_input_test_lid(-1), _bad, "angle -1");
    gt_code(desktop_input_test_lid(361), _bad, "angle 361");
    gt_code(desktop_input_test_lid(NaN), _bad, "angle NaN");
    gt_code(desktop_input_test_mode(DesktopInput.LidAngle, false), 0, "test_mode off");
    gt_code(desktop_input_test_mode(DesktopInput.DesktopWindows, true), 0, "test_mode");
    gt_code(desktop_input_test_window(0, 0, 0, 10, 10), _bad, "window 0");
    gt_code(desktop_input_test_window(2, 0, 0, 0, 10), _bad, "width 0");
    gt_code(desktop_input_test_window(2, NaN, 0, 10, 10), _bad, "x NaN");
    gt_code(desktop_input_test_window_order(5, true), _bad, "unknown window");
    gt_code(desktop_input_test_mode(DesktopInput.DesktopWindows, false), 0, "test_mode off");
    gt_same(gt_count(), 0, "events");
    return undefined_wait();
}

function gt_not_started()
{
    var _no = DesktopInputError.NotStarted;
    gt_same(desktop_input_lid_get_angle(), -1, "angle");
    gt_same(desktop_input_lid_get_velocity(), 0, "velocity");
    gt_same(desktop_input_trackpad_get_touches().error, _no, "touches");
    gt_same(desktop_input_typing_get().error, _no, "typing");
    gt_code(desktop_input_typing_reset(), _no, "typing_reset");
    gt_same(desktop_input_windows_get().error, _no, "windows");
    gt_same(desktop_input_windows_get_platforms(10, true).error, _no, "platforms");
    gt_code(desktop_input_test_lid(90), _no, "test_lid without test_mode");
    gt_code(desktop_input_test_pressure(1, 0.5), _no, "test_pressure without test_mode");
    gt_code(desktop_input_test_touch(1, 0.5, 0.5, true), _no, "test_touch without test_mode");
    gt_code(desktop_input_test_typing(1, true), _no, "test_typing without test_mode");
    gt_code(desktop_input_test_window(2, 0, 0, 9, 9), _no, "test_window without test_mode");
    // stopping what isn't started is fine
    gt_code(desktop_input_lid_stop(), 0, "lid_stop");
    gt_code(desktop_input_trackpad_stop(), 0, "trackpad_stop");
    gt_code(desktop_input_typing_stop(), 0, "typing_stop");
    gt_code(desktop_input_windows_stop(), 0, "windows_stop");
    gt_code(desktop_input_lights_release(), 0, "lights_release");
    gt_same(desktop_input_lights_are_held(), false, "held");
    return undefined_wait();
}

function gt_lid()
{
    desktop_input_test_mode(DesktopInput.LidAngle, true);
    gt_ok(desktop_input_is_available(DesktopInput.LidAngle), "the made-up lid");
    desktop_input_test_lid(100);
    gt_code(desktop_input_lid_start(5, gt_ear()), 0, "lid_start");
    gt_ok(desktop_input_lid_is_active(), "active");
    return gt_steps([
        function(_s) { return gt_count() >= 1 || _s.ms > 2000; },
        function(_s)
        {
            if (gt_ok(gt_count() == 1, $"the first event comes at once: {gt_count()}")) { var _e = global.gt_state.events[0]; gt_ok(_e.angle == 100 && _e.previous == 100 && _e.velocity == 0, $"first {_e}"); }
            gt_same(desktop_input_lid_get_angle(), 100, "angle");
            desktop_input_test_lid(96); // less than 5
            return true;
        },
        function(_s) { return _s.ms > 300; },
        function(_s)
        {
            gt_same(gt_count(), 1, "a change below min_change");
            gt_same(desktop_input_lid_get_angle(), 96, "but the angle is known");
            desktop_input_test_lid(40);
            return true;
        },
        function(_s) { return gt_count() >= 2 || _s.ms > 2000; },
        function(_s)
        {
            if (gt_ok(gt_count() == 2, "closing")) { var _e = global.gt_state.events[1]; gt_ok(_e.angle == 40 && _e.previous == 100 && _e.velocity < -50, $"closing {_e}"); }
            return true;
        },
        function(_s) { return desktop_input_lid_get_velocity() == 0 || _s.ms > 3000; },
        function(_s)
        {
            gt_same(desktop_input_lid_get_velocity(), 0, "it stands still again");
            desktop_input_test_lid(90);
            return true;
        },
        function(_s) { return gt_count() >= 3 || _s.ms > 2000; },
        function(_s)
        {
            if (gt_ok(gt_count() == 3, "opening")) gt_ok(global.gt_state.events[2].velocity > 50, "opening is above 0");
            gt_code(desktop_input_lid_stop(), 0, "lid_stop");
            gt_ok(!desktop_input_lid_is_active() && desktop_input_lid_get_angle() == -1, "stopped");
            desktop_input_test_lid(10);
            return true;
        },
        function(_s) { return _s.ms > 250; },
        function(_s) { gt_same(gt_count(), 3, "no event after the stop"); gt_code(desktop_input_test_mode(DesktopInput.LidAngle, false), 0, "test_mode off"); return true; }]);
}
/// False alarm: the sensor jumps between two whole degrees
function gt_lid_still()
{
    desktop_input_test_mode(DesktopInput.LidAngle, true);
    desktop_input_test_lid(90);
    desktop_input_lid_start(2, gt_ear());
    return function()
    {
        desktop_input_test_lid(90 + (global.gt_state.frames div 3) mod 2);
        if (gt_ms() < 1200) return false;
        gt_same(gt_count(), 1, "events from a trembling sensor");
        desktop_input_test_mode(DesktopInput.LidAngle, false);
        gt_ok(!desktop_input_lid_is_active(), "leaving the test mode stops it");
        return true;
    };
}

function gt_pad()
{
    desktop_input_test_mode(DesktopInput.TrackpadPressure, true);
    desktop_input_test_mode(DesktopInput.TrackpadTouches, true);
    gt_code(desktop_input_test_pressure(1, 0.2), DesktopInputError.NotStarted, "before the start");
    gt_code(desktop_input_trackpad_start(gt_ear()), 0, "trackpad_start");
    gt_ok(desktop_input_trackpad_is_active(), "active");
    gt_code(desktop_input_test_pressure(3, 0.2), DesktopInputError.InvalidArgument, "stage 3");
    gt_code(desktop_input_test_pressure(1, 1.2), DesktopInputError.InvalidArgument, "pressure 1.2");
    gt_code(desktop_input_test_touch(1, 1.2, 0, true), DesktopInputError.InvalidArgument, "x 1.2");
    gt_code(desktop_input_test_touch(9, 0, 0, false), DesktopInputError.InvalidArgument, "lifting a finger that isn't there");
    var _press = [[0, 0.4], [1, 0], [1, 0.5], [1, 1], [2, 0.1], [2, 0.9], [1, 0.8], [0, 0]];
    for (var _i = 0; _i < array_length(_press); _i++)
    {
        gt_code(desktop_input_test_pressure(_press[_i][0], _press[_i][1]), 0, "test_pressure");
        gt_ok(desktop_input_trackpad_get_stage() == _press[_i][0], "stage");
        gt_near(desktop_input_trackpad_get_pressure(), _press[_i][1], 0.0001, "pressure");
    }
    desktop_input_test_touch(4, 0.25, 0.5, true);
    desktop_input_test_touch(7, 0.75, 0.1, true);
    desktop_input_test_touch(4, 0.5, 0.6, true);
    var _t = desktop_input_trackpad_get_touches();
    gt_ok(_t.error == 0 && _t.count == 2 && array_length(_t.touches) == 2, $"two fingers {_t}");
    if (_t.count == 2) gt_ok(_t.touches[0].id == 4 && _t.touches[0].x == 0.5 && _t.touches[0].y == 0.6 && _t.touches[1].id == 7 && _t.touches[0].pressure == -1, $"fingers {_t}");
    desktop_input_test_touch(4, 0, 0, false);
    _t = desktop_input_trackpad_get_touches();
    gt_ok(_t.count == 1 && _t.touches[0].id == 7, $"one finger left {_t}");
    return gt_steps([
        function(_s) { return _s.ms > 250; },
        function(_s)
        {
            // only the stages make events, not every change of the pressure
            var _e = global.gt_state.events, _want = [[1, 0], [2, 1], [1, 2], [0, 1]];
            if (gt_same(array_length(_e), 4, "events")) for (var _i = 0; _i < 4; _i++) gt_ok(_e[_i].stage == _want[_i][0] && _e[_i].previous == _want[_i][1], $"event {_i}: {_e[_i]}");
            gt_code(desktop_input_trackpad_stop(), 0, "trackpad_stop");
            gt_ok(!desktop_input_trackpad_is_active() && desktop_input_trackpad_get_touches().error == DesktopInputError.NotStarted, "stopped");
            desktop_input_test_mode(DesktopInput.TrackpadPressure, false);
            desktop_input_test_mode(DesktopInput.TrackpadTouches, false);
            return true;
        }]);
}

function gt_typing()
{
    desktop_input_test_mode(DesktopInput.TypingRhythm, true);
    gt_code(desktop_input_typing_start(700, gt_ear()), 0, "typing_start");
    var _t = desktop_input_typing_get();
    gt_ok(_t.error == 0 && _t.total == 0 && !_t.in_burst && _t.since_last_ms == -1 && _t.keys_per_second == 0, $"before the first key {_t}");
    repeat (20) gt_code(desktop_input_test_typing(200, true), 0, "a key");
    _t = desktop_input_typing_get();
    gt_near(_t.keys_per_second, 5, 0.05, "5 keys a second");
    gt_near(_t.words_per_minute, 60, 0.6, "60 words a minute");
    gt_ok(_t.steadiness > 0.99, $"steady {_t.steadiness}");
    gt_ok(_t.in_burst && _t.burst_count == 20 && _t.total == 20, $"burst {_t}");
    gt_near(_t.burst_ms, 3800, 1, "how long");
    desktop_input_test_typing(600, false); // a pause, not long enough
    _t = desktop_input_typing_get();
    gt_ok(_t.in_burst, "a short pause doesn't end it");
    gt_near(_t.since_last_ms, 600, 1, "since the last key");
    desktop_input_test_typing(200, false);
    _t = desktop_input_typing_get();
    gt_ok(!_t.in_burst && _t.total == 20 && _t.keys_per_second == 0, $"after the pause {_t}");
    return gt_steps([
        function(_s) { return _s.ms > 250; },
        function(_s)
        {
            var _e = global.gt_state.events, _strokes = 0;
            for (var _i = 0; _i < array_length(_e); _i++) _strokes += (_e[_i].type == DesktopInputTypingType.Stroke);
            gt_same(_strokes, 20, "strokes");
            if (gt_same(array_length(_e), 22, "events"))
            {
                gt_ok(_e[0].type == DesktopInputTypingType.Stroke && _e[0].gap_ms <= 0, $"the first key has no gap {_e[0]}");
                gt_near(_e[1].gap_ms, 200, 0.5, "gap");
                gt_same(_e[3].type, DesktopInputTypingType.BurstStarted, "the burst starts with the third key");
                var _l = _e[21];
                gt_ok(_l.type == DesktopInputTypingType.BurstEnded && _l.count == 20 && _l.steadiness > 0.99, $"end {_l}");
                gt_near(_l.duration_ms, 3800, 1, "duration");
                gt_near(_l.keys_per_second, 5, 0.05, "speed of the burst");
            }
            gt_code(desktop_input_typing_reset(), 0, "reset");
            gt_same(desktop_input_typing_get().total, 0, "total after the reset");
            // no word about which key, anywhere
            var _names = string_lower(json_stringify(desktop_input_typing_get()) + json_stringify(_e[0]));
            gt_ok(string_pos("keycode", _names) == 0 && string_pos("char", _names) == 0 && string_pos("\"key\"", _names) == 0, "nothing tells the keys");
            gt_code(desktop_input_typing_stop(), 0, "stop");
            desktop_input_test_mode(DesktopInput.TypingRhythm, false);
            return true;
        }]);
}
function gt_uneven()
{
    desktop_input_test_mode(DesktopInput.TypingRhythm, true);
    desktop_input_typing_start(700, gt_ear());
    for (var _i = 0; _i < 20; _i++) desktop_input_test_typing(_i mod 2 == 0 ? 60 : 340, true);
    var _t = desktop_input_typing_get();
    gt_near(_t.keys_per_second, 5, 0.6, "as fast as before");
    gt_ok(_t.steadiness < 0.5, $"but not steady {_t.steadiness}");
    desktop_input_typing_reset();
    for (var _i = 0; _i < 20; _i++) desktop_input_test_typing(200 + (_i * 37 mod 41) - 20, true); // a person's steady hand
    _t = desktop_input_typing_get();
    gt_ok(_t.steadiness > 0.75 && _t.steadiness < 0.99, $"a steady hand {_t.steadiness}");
    desktop_input_test_mode(DesktopInput.TypingRhythm, false);
    return undefined_wait();
}
/// False alarm: single keys, as in any game that is played with the keyboard
function gt_no_burst()
{
    desktop_input_test_mode(DesktopInput.TypingRhythm, true);
    desktop_input_typing_start(400, gt_ear());
    repeat (5) { desktop_input_test_typing(1500, true); desktop_input_test_typing(120, true); desktop_input_test_typing(500, false); }
    return function()
    {
        if (gt_ms() < 250) return false;
        var _e = global.gt_state.events, _bursts = 0;
        for (var _i = 0; _i < array_length(_e); _i++) _bursts += (_e[_i].type != DesktopInputTypingType.Stroke);
        gt_same(_bursts, 0, "two keys are no burst");
        gt_same(array_length(_e), 10, "strokes");
        desktop_input_test_mode(DesktopInput.TypingRhythm, false);
        return true;
    };
}

function gt_has(_list, _id) { for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i] == _id) return true; return false; }
/// The next windows event, checked: what was added, removed and moved
function gt_change(_index, _added, _removed, _moved, _order, _what)
{
    if (!gt_ok(gt_count() == _index + 1, $"{_what}: {gt_count()} events, expected {_index + 1}")) return;
    var _e = global.gt_state.events[_index];
    gt_ok(_e.version == _index + 1 && array_equals(_e.added, _added) && array_equals(_e.removed, _removed) && array_equals(_e.moved, _moved) && _e.order_changed == _order, $"{_what}: {_e}");
}
function gt_windows()
{
    desktop_input_test_mode(DesktopInput.DesktopWindows, true);
    desktop_input_test_window(1, 600, 300, 800, 600);
    desktop_input_test_window(2, 100, 200, 500, 400);
    gt_same(desktop_input_windows_get_coverage(), DesktopInputWindowsCoverage.All, "coverage");
    gt_code(desktop_input_windows_start(60, gt_ear()), 0, "windows_start");
    gt_ok(desktop_input_windows_is_active(), "active");
    return gt_steps([
        function(_s) { return gt_count() > 0 || _s.ms > 2000; },
        function(_s)
        {
            gt_change(0, [2, 1], [], [], false, "the first look");
            var _w = desktop_input_windows_get();
            gt_ok(_w.error == 0 && _w.count == 2 && _w.version == 1 && _w.desktop_width > 0, $"list {_w}");
            if (_w.count == 2)
            {
                gt_ok(_w.windows[0].id == 2 && _w.windows[0].order == 0 && !_w.windows[0].is_game && _w.windows[0].x == 100 && _w.windows[0].y == 200 && _w.windows[0].width == 500 && _w.windows[0].height == 400, $"front {_w.windows[0]}");
                gt_ok(_w.windows[1].id == 1 && _w.windows[1].order == 1 && _w.windows[1].is_game, $"back {_w.windows[1]}");
            }
            gt_same(desktop_input_window_get_title(2), "window 2", "title");
            gt_same(desktop_input_window_get_app(2), "program 2", "app");
            desktop_input_test_window(2, 130, 190, 500, 400);
            return true;
        },
        function(_s) { return gt_count() > 1 || _s.ms > 2000; },
        function(_s) { gt_change(1, [], [], [2], false, "moved"); desktop_input_test_window(5, 0, 0, 100, 100); return true; },
        function(_s) { return gt_count() > 2 || _s.ms > 2000; },
        function(_s) { gt_change(2, [5], [], [], false, "a new one in front"); desktop_input_test_window_order(1, true); return true; },
        function(_s) { return gt_count() > 3 || _s.ms > 2000; },
        function(_s) { gt_change(3, [], [], [], true, "another one to the front"); desktop_input_test_window_order(2, false); return true; },
        function(_s) { return gt_count() > 4 || _s.ms > 2000; },
        function(_s)
        {
            gt_change(4, [], [2], [], false, "closed");
            gt_same(desktop_input_window_get_title(2), "", "title of a closed one");
            desktop_input_windows_stop();
            gt_ok(!desktop_input_windows_is_active(), "stopped");
            desktop_input_test_window(5, 30, 0, 100, 100);
            return true;
        },
        function(_s) { return _s.ms > 200; },
        function(_s) { gt_same(gt_count(), 5, "no event after the stop"); desktop_input_test_mode(DesktopInput.DesktopWindows, false); return true; }]);
}
/// False alarm: nothing changes
function gt_quiet()
{
    desktop_input_test_mode(DesktopInput.DesktopWindows, true);
    desktop_input_test_window(1, 600, 300, 800, 600);
    desktop_input_windows_start(60, gt_ear());
    return function()
    {
        desktop_input_test_window(1, 600, 300, 800, 600);
        if (gt_ms() < 800) return false;
        gt_same(gt_count(), 1, "only the first look");
        gt_same(desktop_input_windows_get().version, 1, "version");
        desktop_input_test_mode(DesktopInput.DesktopWindows, false);
        return true;
    };
}

/// The pieces as "window:x,y,w"
function gt_edges(_min = 10, _game = true)
{
    var _p = desktop_input_windows_get_platforms(_min, _game), _t = "";
    if (_p.count != array_length(_p.platforms)) return "count";
    for (var _i = 0; _i < _p.count; _i++) _t += $"{_p.platforms[_i].window}:{_p.platforms[_i].x},{_p.platforms[_i].y},{_p.platforms[_i].width} ";
    return string_trim(_t);
}
function gt_platforms()
{
    desktop_input_test_mode(DesktopInput.DesktopWindows, true);
    desktop_input_test_window(1, 300, 400, 400, 300); // the game, behind
    desktop_input_test_window(2, 100, 500, 1000, 300);
    desktop_input_test_window(3, 400, 450, 100, 200); // in front: cuts the edge of 2 in two
    desktop_input_windows_start(60, gt_ear());
    return gt_steps([
        function(_s) { return gt_count() > 0 || _s.ms > 2000; },
        function(_s)
        {
            gt_same(gt_edges(), "1:300,400,400 3:400,450,100 2:100,500,300 2:500,500,600", "cut by the one in front");
            gt_same(gt_edges(10, false), "3:400,450,100 2:100,500,300 2:500,500,600", "without the game");
            gt_same(gt_edges(350), "1:300,400,400 2:500,500,600", "at least 350 wide");
            gt_same(desktop_input_windows_get_platforms(-1, true).error, DesktopInputError.InvalidArgument, "min_width -1");
            desktop_input_test_window_order(1, true); // the game to the front covers parts of both
            return true;
        },
        function(_s) { return gt_count() > 1 || _s.ms > 2000; },
        function(_s)
        {
            gt_same(gt_edges(), "1:300,400,400 2:100,500,200 2:700,500,400", "the game in front");
            gt_same(gt_edges(10, false), "3:400,450,100 2:100,500,300 2:500,500,600", "a game drawn over the desktop covers nothing");
            desktop_input_test_window(9, 0, 0, 5000, 5000); // everything is behind this one
            return true;
        },
        function(_s) { return gt_count() > 2 || _s.ms > 2000; },
        function(_s) { gt_same(gt_edges(), "9:0,0,5000", "all covered"); desktop_input_test_mode(DesktopInput.DesktopWindows, false); return true; }]);
}
function gt_many()
{
    desktop_input_test_mode(DesktopInput.DesktopWindows, true);
    for (var _i = 1; _i <= 1300; _i++) desktop_input_test_window(_i, (_i * 137) mod 13000, (_i * 91) mod 1800, 60 + (_i * 53) mod 700, 60 + (_i * 31) mod 500);
    desktop_input_windows_start(60, gt_ear());
    return gt_steps([
        function(_s) { return gt_count() > 0 || _s.ms > 2000; },
        function(_s)
        {
            gt_same(array_length(global.gt_state.events[0].added), 1300, "all in one event");
            var _t = get_timer(), _w, _p;
            repeat (20) { _w = desktop_input_windows_get(); _p = desktop_input_windows_get_platforms(20, true); }
            gt_log($"  1300 windows: list and platforms in {(get_timer() - _t) / 20000} ms");
            gt_same(_w.count, 1300, "count");
            gt_ok(_p.count > 50, $"platforms {_p.count}");
            // no piece is under a window in front of its own
            var _wrong = 0, _rank = {};
            for (var _i = 0; _i < 1300; _i++) _rank[$ string(_w.windows[_i].id)] = _i;
            for (var _i = 0; _i < _p.count; _i++)
            {
                var _e = _p.platforms[_i], _mine = _rank[$ string(_e.window)];
                for (var _j = 0; _j < _mine; _j++)
                {
                    var _o = _w.windows[_j];
                    if (_e.y >= _o.y && _e.y < _o.y + _o.height && _e.x < _o.x + _o.width && _e.x + _e.width > _o.x) _wrong++;
                }
            }
            gt_same(_wrong, 0, "covered pieces");
            desktop_input_test_mode(DesktopInput.DesktopWindows, false);
            return true;
        }]);
}

function gt_lights()
{
    desktop_input_test_mode(DesktopInput.LockLights, true);
    gt_ok(desktop_input_is_available(DesktopInput.LockLights), "the made-up lamps");
    gt_ok(desktop_input_light_get(0) && !desktop_input_light_get(1) && !desktop_input_light_get(2), "Caps Lock is on in the made-up keyboard");
    gt_same(desktop_input_lights_are_held(), false, "held");
    for (var _i = 0; _i < 3; _i++)
    {
        gt_ok(desktop_input_light_is_available(_i), "available");
        gt_code(desktop_input_light_set(_i, _i != 0), 0, "light_set");
        gt_same(desktop_input_light_get(_i), _i != 0, "light_get");
    }
    gt_same(desktop_input_lights_are_held(), true, "held");
    gt_code(desktop_input_lights_release(), 0, "release");
    gt_ok(desktop_input_light_get(0) && !desktop_input_light_get(1) && !desktop_input_light_get(2) && !desktop_input_lights_are_held(), "as before");
    desktop_input_light_set(0, false);
    desktop_input_test_mode(DesktopInput.LockLights, false);
    gt_same(desktop_input_lights_are_held(), false, "leaving the test mode lets go");
    return undefined_wait();
}

/// Starting again replaces the callback; a callback may stop and start things itself
function gt_callbacks()
{
    desktop_input_test_mode(DesktopInput.TypingRhythm, true);
    var _s = global.gt_state.s;
    _s.old = 0;
    _s.inside = 0;
    desktop_input_typing_start(700, function(_e) { global.gt_state.s.old++; });
    desktop_input_typing_start(700, function(_e)
    {
        global.gt_state.s.inside++;
        desktop_input_typing_stop();
    });
    desktop_input_test_typing(10, true);
    return gt_steps([
        function(_s) { return _s.inside > 0 || _s.ms > 2000; },
        function(_s)
        {
            gt_ok(_s.old == 0 && _s.inside == 1, $"only the new callback: {_s.old} {_s.inside}");
            gt_same(desktop_input_typing_is_active(), false, "stopped from inside");
            repeat (50) { desktop_input_typing_start(700, gt_ear()); desktop_input_test_typing(5, true); desktop_input_typing_stop(); }
            return true;
        },
        function(_s) { return _s.ms > 250; },
        function(_s) { gt_ok(gt_count() <= 50, "start and stop 50 times"); desktop_input_test_mode(DesktopInput.TypingRhythm, false); return true; }]);
}

// ------------------------------------------------------------------------------------------------ the real things

/// A window as it is once the Mac is unlocked (see gt_real_windows)
function gt_unlocked(_o, _list)
{
    var _z = global.gt_state.zoom;
    if (_z == 1) return _o;
    var _cx = _list.desktop_x + _list.desktop_width / 2, _cy = _list.desktop_y + _list.desktop_height / 2;
    return { id: _o.id, is_game: _o.is_game, x: round(_cx + (_o.x - _cx) / _z), y: round(_cy + (_o.y - _cy) / _z), width: round(_o.width / _z), height: round(_o.height / _z) };
}
/// The window of a list this game is, or undefined
function gt_mine(_list) { for (var _i = 0; _i < _list.count; _i++) if (_list.windows[_i].is_game) return _list.windows[_i]; return undefined; }
function gt_real_windows()
{
    gt_code(desktop_input_set_window_handle(int64(window_handle())), 0, "the game's own handle");
    gt_code(desktop_input_windows_start(60, gt_ear()), 0, "windows_start");
    gt_log($"  coverage {desktop_input_windows_get_coverage()}");
    gt_ok(desktop_input_windows_get_coverage() > 0, "coverage");
    return gt_steps([
        function(_s) { return (gt_count() > 0 && gt_mine(desktop_input_windows_get()) != undefined) || _s.ms > 3000; },
        function(_s)
        {
            var _w = desktop_input_windows_get(), _m = gt_mine(_w), _games = 0, _ids = {}, _twice = 0, _odd = 0;
            _s.moved = false;
            for (var _i = 0; _i < _w.count; _i++)
            {
                var _o = _w.windows[_i];
                _games += _o.is_game;
                if (variable_struct_exists(_ids, string(_o.id))) _twice++;
                _ids[$ string(_o.id)] = 1;
                if (_o.order != _i || _o.width < 1 || _o.height < 1) _odd++;
            }
            gt_log($"  {_w.count} windows on a desktop of {_w.desktop_width} x {_w.desktop_height}");
            gt_ok(_w.desktop_width >= 640 && _w.desktop_height >= 480, "desktop size");
            gt_ok(_games == 1 && _twice == 0 && _odd == 0, $"one game {_games}, ids twice {_twice}, odd {_odd}");
            if (!gt_ok(_m != undefined, "the game's own window is in the list")) return true;
            var _x = window_get_x(), _y = window_get_y(), _ww = window_get_width(), _hh = window_get_height();
            gt_log($"  own window {_m.x},{_m.y} {_m.width}x{_m.height}; GameMaker says {_x},{_y} {_ww}x{_hh}");
            // while a Mac is locked, it draws its desktop at 90 %, around the middle: this test may run there
            var _zoom = os_type == os_macosx && _m.width < _ww ? 0.9 : 1;
            global.gt_state.zoom = _zoom;
            if (_zoom != 1) { gt_log("  the screen is locked: the desktop is at 90 %"); var _r = gt_unlocked(_m, _w); _m = _r; }
            gt_ok(abs(_m.x - _x) <= 24 && abs(_m.y - _y) <= 120, "place of the frame");
            // the list has the frame, GameMaker the inside: a title bar and thin borders between them
            gt_ok(_m.width >= _ww - 2 && _m.width <= _ww + 24 && _m.height >= _hh - 2 && _m.height <= _hh + 120, "size of the frame");
            gt_ok(string_length(desktop_input_window_get_app(_m.id)) > 0, "its program has a name");
            var _title = desktop_input_window_get_title(_m.id), _why = desktop_input_last_error_code();
            gt_ok(_title != "" || _why == DesktopInputError.PermissionNeeded || _why == 0, $"title \"{_title}\" {_why}");
            gt_log($"  own title: {_title != "" ? "yes" : (_why == -3 ? "needs a permission" : "no")}");
            _s.x = _m.x;
            _s.y = _m.y;
            _s.dx = _m.x - _x; // the frame to the inside
            _s.dy = _m.y - _y;
            _s.id = _m.id;
            window_set_position(_x + 60, _y + 40);
            return true;
        },
        function(_s)
        {
            if (!variable_struct_exists(_s, "id")) return true;
            var _m = gt_mine(desktop_input_windows_get());
            if (_m != undefined) _m = gt_unlocked(_m, desktop_input_windows_get());
            if (_m != undefined && abs(_m.x - _s.x) > 30 && abs(_m.x - window_get_x() - _s.dx) <= 2 && abs(_m.y - window_get_y() - _s.dy) <= 2) _s.moved = true;
            return _s.moved || _s.ms > 3000;
        },
        function(_s)
        {
            if (!variable_struct_exists(_s, "id")) return true;
            var _m = gt_mine(desktop_input_windows_get());
            gt_ok(_s.moved, $"followed the game's window: from {_s.x},{_s.y} to {_m.x},{_m.y}, GameMaker {window_get_x()},{window_get_y()}");
            var _told = false;
            for (var _i = 1; _i < gt_count(); _i++) if (gt_has(global.gt_state.events[_i].moved, _s.id)) _told = true;
            gt_ok(_told, "and told it");
            window_set_position(window_get_x() - 60, window_get_y() - 40);
            var _t = get_timer();
            repeat (50) desktop_input_windows_get();
            gt_log($"  the list takes {(get_timer() - _t) / 50000} ms");
            desktop_input_windows_stop();
            return true;
        }]);
}

/// Only listens for a moment: nobody has to touch it
function gt_real_pad()
{
    if (!desktop_input_is_available(DesktopInput.TrackpadTouches) && !desktop_input_is_available(DesktopInput.TrackpadPressure)) { gt_skip("a real trackpad: " + desktop_input_last_error()); return undefined_wait(); }
    gt_code(desktop_input_trackpad_start(gt_ear()), 0, "trackpad_start");
    gt_ok(desktop_input_trackpad_is_active(), "active");
    global.gt_state.s.most = 0;
    return function()
    {
        var _t = desktop_input_trackpad_get_touches();
        global.gt_state.s.most = max(global.gt_state.s.most, _t.count);
        if (_t.error != 0) gt_ok(false, $"touches {_t}");
        if (_t.count == 2)
        {
            var _a = _t.touches[0], _b = _t.touches[1];
            global.gt_state.s.good = _a.id != _b.id && abs(_a.y - 0.5) < 0.01 && abs(_b.x - 0.75) < 0.01 && _a.x > 0.25 && _a.x < 0.51 && _b.y > 0.5 && _b.y <= 1;
            global.gt_state.s.two = $"{_t}";
        }
        if (gt_ms() < (gt_kernel_pad() ? 8000 : 600)) return false;
        if (gt_kernel_pad())
        {
            gt_same(global.gt_state.s.most, 2, "fingers");
            gt_ok(variable_struct_exists(global.gt_state.s, "good") && global.gt_state.s.good, "their places");
            if (variable_struct_exists(global.gt_state.s, "two")) gt_log("  " + global.gt_state.s.two);
        }
        gt_log($"  it listened: {global.gt_state.s.most} fingers at most");
        gt_code(desktop_input_trackpad_stop(), 0, "trackpad_stop");
        return true;
    };
}

/// Switches each real lamp for a moment; they must be as before afterwards
function gt_real_lights()
{
    var _s = global.gt_state.s, _any = false;
    _s.was = [];
    for (var _i = 0; _i < 3; _i++)
    {
        array_push(_s.was, desktop_input_light_get(_i));
        if (desktop_input_light_is_available(_i)) _any = true;
        else
        {
            var _code = desktop_input_last_error_code();
            gt_ok(_code == DesktopInputError.NotSupported || _code == DesktopInputError.NotAvailable, "a reason");
            gt_ok(desktop_input_light_set(_i, true) < 0, "can't be set");
        }
    }
    gt_same(desktop_input_is_available(DesktopInput.LockLights), _any, "available");
    gt_same(desktop_input_lights_are_held(), false, "held");
    if (!_any) { gt_skip("real lamps: " + (desktop_input_get_availability(DesktopInput.LockLights) == 0 ? "" : desktop_input_last_error())); return undefined_wait(); }
    _s.round = 0;
    _s.begun = false;
    return gt_steps([
        function(_s)
        {
            // every lamp the other way, then back, then all again
            var _flip = _s.round mod 2 == 0;
            if (!_s.begun) for (var _i = 0; _i < 3; _i++) if (desktop_input_light_is_available(_i)) gt_code(desktop_input_light_set(_i, _flip ? !_s.was[_i] : _s.was[_i]), 0, "light_set");
            _s.begun = true;
            if (_s.ms < 250 * (_s.round + 1)) return false;
            if (window_has_focus() || os_type != os_macosx) for (var _i = 0; _i < 3; _i++) if (desktop_input_light_is_available(_i)) gt_same(desktop_input_light_get(_i), _flip ? !_s.was[_i] : _s.was[_i], $"lamp {_i}, round {_s.round}");
            _s.round++;
            if (_s.round < 3) { for (var _i = 0; _i < 3; _i++) if (desktop_input_light_is_available(_i)) desktop_input_light_set(_i, _s.round mod 2 == 0 ? !_s.was[_i] : _s.was[_i]); return false; }
            return true;
        },
        function(_s) { gt_same(desktop_input_lights_are_held(), true, "held"); gt_code(desktop_input_lights_release(), 0, "release"); return true; },
        function(_s) { return _s.ms > 400; },
        function(_s)
        {
            for (var _i = 0; _i < 3; _i++) gt_same(desktop_input_light_get(_i), _s.was[_i], $"lamp {_i} is as before");
            gt_same(desktop_input_lights_are_held(), false, "held");
            return true;
        }]);
}

// ------------------------------------------------------------------------------------------------ with the helper program

/// Asks the helper for something; the answer comes into global.gt_state.s.answer
function gt_ask(_command)
{
    var _t = global.gt_state;
    _t.seq++;
    _t.s.answer = undefined;
    if (file_exists("gmdesktopinput_autotest_res.txt")) file_delete("gmdesktopinput_autotest_res.txt");
    var _f = file_text_open_write("gmdesktopinput_autotest_req.txt");
    file_text_write_string(_f, $"{_t.seq} {_command} end");
    file_text_close(_f);
}
/// True once the answer is there: "ok 1 2 3" becomes ["ok", "1", "2", "3"]
function gt_answered()
{
    var _t = global.gt_state;
    if (_t.s.answer != undefined) return true;
    if (!file_exists("gmdesktopinput_autotest_res.txt")) return false;
    var _f = file_text_open_read("gmdesktopinput_autotest_res.txt");
    if (_f < 0) return false;
    var _p = string_split(string_trim(file_text_read_string(_f)), " ");
    file_text_close(_f);
    if (array_length(_p) < 3 || _p[0] != string(_t.seq) || array_last(_p) != "end") return false;
    array_delete(_p, 0, 1);
    array_pop(_p);
    _t.s.answer = _p;
    return true;
}
/// A step for gt_steps: a command, until it is answered
function gt_do(_command) { return method({ command: _command, asked: false }, function(_s) { if (!asked) { asked = true; gt_ask(command); return false; } return gt_answered() || _s.ms > 15000; }); }
function gt_good(_what)
{
    var _a = global.gt_state.s.answer;
    return gt_ok(_a != undefined && _a[0] == "ok", $"helper, {_what}: {_a}");
}

function gt_helper()
{
    if (os_browser != browser_not_a_browser) return undefined_wait();
    return gt_steps([
        function(_s) { if (!variable_struct_exists(_s, "answer")) gt_ask("ping"); return gt_answered() || _s.ms > 4000; },
        function(_s)
        {
            global.gt_state.helper = _s.answer != undefined;
            if (!global.gt_state.helper) gt_skip("windows and keys of another program (no helper is running)");
            return true;
        }]);
}

/// The helper's window in the list, found by the place the helper says
function gt_other()
{
    var _s = global.gt_state.s, _w = desktop_input_windows_get();
    if (_s.answer == undefined || array_length(_s.answer) < 5) return undefined;
    for (var _i = 0; _i < _w.count; _i++)
    {
        var _o = gt_unlocked(_w.windows[_i], _w);
        if (!_o.is_game && abs(_o.x - real(_s.answer[1])) <= 2 && abs(_o.y - real(_s.answer[2])) <= 2 && abs(_o.width - real(_s.answer[3])) <= 2 && abs(_o.height - real(_s.answer[4])) <= 2) return _o;
    }
    return undefined;
}
function gt_found(_what)
{
    var _s = global.gt_state.s, _o = gt_other();
    if (_o == undefined) { gt_ok(false, $"{_what}: no window at {_s.answer}"); return undefined; }
    gt_ok(true, _what);
    return _o;
}
function gt_other_window()
{
    if (!global.gt_state.helper) return undefined_wait();
    desktop_input_windows_start(60, gt_ear());
    return gt_steps([
        gt_do("window 420 160 360 240"),
        function(_s) { return gt_other() != undefined || _s.ms > 3000; },
        function(_s)
        {
            gt_good("opens a window");
            var _o = gt_found("it is in the list");
            if (_o == undefined) { _s.id = -1; return true; }
            _s.id = _o.id;
            var _told = false;
            for (var _i = 0; _i < gt_count(); _i++) if (gt_has(global.gt_state.events[_i].added, _o.id)) _told = true;
            gt_ok(_told, "added in an event");
            gt_log($"  the other window {_o.x},{_o.y} {_o.width}x{_o.height} of \"{desktop_input_window_get_app(_o.id)}\"");
            gt_ok(desktop_input_window_get_app(_o.id) != "", "its program");
            var _p = desktop_input_windows_get_platforms(20, true), _stand = undefined;
            for (var _i = 0; _i < _p.count; _i++) if (_p.platforms[_i].window == _o.id) _stand = _p.platforms[_i];
            gt_ok(_stand != undefined && abs(_stand.y - _o.y) < 40, $"its edge carries {_stand}");
            return true;
        },
        gt_do("window 500 220 360 240"),
        function(_s) { return gt_other() != undefined || _s.ms > 3000; },
        function(_s)
        {
            var _o = gt_found("it moved");
            if (_o == undefined) return true;
            gt_same(_o.id, _s.id, "the same id");
            var _told = false;
            for (var _i = 0; _i < gt_count(); _i++) if (gt_has(global.gt_state.events[_i].moved, _o.id)) _told = true;
            gt_ok(_told, "moved in an event");
            return true;
        },
        gt_do("frame 380 200 420 260"),
        function(_s) { return gt_other() != undefined || _s.ms > 3000; },
        function(_s)
        {
            if (_s.answer != undefined && _s.answer[0] == "no") { gt_skip("a window with the system's frame"); return true; }
            gt_found($"a window with the system's frame: {_s.answer}");
            return true;
        },
        gt_do("minimize"),
        function(_s) { return _s.ms > 900; },
        function(_s)
        {
            if (_s.answer != undefined && _s.answer[0] == "no") { gt_skip("minimised windows"); return true; }
            var _w = desktop_input_windows_get(), _there = 0;
            for (var _i = 0; _i < _w.count; _i++) _there += _w.windows[_i].id == _s.id;
            gt_same(_there, 0, "a minimised window is gone");
            return true;
        },
        gt_do("close"),
        function(_s) { return _s.ms > 900; },
        function(_s)
        {
            var _w = desktop_input_windows_get(), _there = 0, _told = false;
            for (var _i = 0; _i < _w.count; _i++) _there += _w.windows[_i].id == _s.id;
            gt_same(_there, 0, "closed");
            for (var _i = 0; _i < gt_count(); _i++) if (gt_has(global.gt_state.events[_i].removed, _s.id)) _told = true;
            gt_ok(_told, "removed in an event");
            desktop_input_windows_stop();
            return true;
        }]);
}

function gt_strokes() { var _n = 0; for (var _i = 0; _i < gt_count(); _i++) _n += global.gt_state.events[_i].type == DesktopInputTypingType.Stroke; return _n; }
function gt_real_keys()
{
    if (!global.gt_state.helper) return undefined_wait();
    gt_code(desktop_input_typing_start(600, gt_ear()), 0, "typing_start");
    // a place in the game's own window that nothing covers: its middle
    return gt_steps([
        gt_do($"click {window_get_x() + window_get_width() div 2} {window_get_y() + window_get_height() div 2}"),
        function(_s) { return _s.ms > 500; },
        gt_do("keys 10 150"),
        function(_s)
        {
            _s.keys = _s.answer != undefined && _s.answer[0] == "ok";
            if (!_s.keys) { gt_skip($"real key presses: {array_length(_s.answer) > 1 ? _s.answer[1] : "this helper has none"}"); desktop_input_typing_stop(); }
            return true;
        },
        function(_s) { return !_s.keys || _s.ms > 1000; },
        function(_s)
        {
            if (!_s.keys) return true;
            var _t = desktop_input_typing_get();
            gt_same(gt_strokes(), 10, "keys pressed in the game");
            gt_same(_t.total, 10, "total");
            var _e = array_last(global.gt_state.events);
            if (gt_count() > 0) gt_ok(_e.type == DesktopInputTypingType.BurstEnded && _e.count == 10 && _e.keys_per_second > 4 && _e.keys_per_second < 8, $"the burst {_e}");
            global.gt_state.events = [];
            desktop_input_typing_start(600, gt_ear());
            return true;
        },
        function(_s) { return !_s.keys || gt_answer_of(_s, "hold 1200"); },
        function(_s) { return !_s.keys || _s.ms > 300; },
        function(_s) { if (_s.keys) { gt_good("holds a key"); gt_same(gt_strokes(), 1, "a held key counts once"); } return true; },
        function(_s) { return !_s.keys || gt_answer_of(_s, "modifiers"); },
        function(_s) { return !_s.keys || _s.ms > 300; },
        function(_s) { if (_s.keys) { gt_good("presses Shift, Ctrl and Alt"); gt_same(gt_strokes(), 1, "Shift, Ctrl and Alt alone don't count"); } return true; },
        // the same keys in the other program's window: not our business
        function(_s) { return !_s.keys || gt_answer_of(_s, "window 60 60 360 240"); },
        function(_s) { return !_s.keys || gt_answer_of(_s, "focus"); },
        function(_s) { return !_s.keys || _s.ms > 500; },
        function(_s) { return !_s.keys || gt_answer_of(_s, "keys 10 60"); },
        function(_s) { return !_s.keys || _s.ms > 500; },
        function(_s)
        {
            if (!_s.keys) return true;
            gt_ok(array_length(_s.answer) > 1 && real(_s.answer[1]) == 10, $"the other window got its keys {_s.answer}");
            gt_same(gt_strokes(), 1, "keys pressed elsewhere are not counted");
            desktop_input_typing_stop();
            return true;
        },
        function(_s) { return !_s.keys || gt_answer_of(_s, "close"); }]);
}
/// gt_do for steps that may not be wanted
function gt_answer_of(_s, _command)
{
    if (_s.ms < 5 || !variable_struct_exists(_s, "asking") || _s.asking != _command) { _s.asking = _command; gt_ask(_command); return false; }
    return gt_answered() || _s.ms > 15000;
}

/// Another program looks at the keyboard's lamps: "ok caps num scroll" and then the locks themselves
function gt_lamps()
{
    if (global.gt_state.helper && os_type == os_macosx && !window_has_focus()) { gt_skip("Caps Lock: the game isn't in front (is the Mac locked?)"); return undefined_wait(); }
    if (!global.gt_state.helper || desktop_input_get_availability(DesktopInput.LockLights) != 0) return undefined_wait();
    return gt_steps([
        gt_do("lamps"),
        function(_s)
        {
            _s.look = _s.answer != undefined && _s.answer[0] == "ok";
            if (!_s.look) { gt_skip("the lamps as another program sees them"); return true; }
            _s.before = _s.answer;
            for (var _i = 0; _i < 3; _i++) if (desktop_input_light_is_available(_i)) desktop_input_light_set(_i, _s.before[_i + 1] == "0");
            return true;
        },
        function(_s) { return !_s.look || _s.ms > 400; },
        function(_s) { return !_s.look || gt_answer_of(_s, "lamps"); },
        function(_s)
        {
            if (!_s.look) return true;
            for (var _i = 0; _i < 3; _i++) if (desktop_input_light_is_available(_i)) gt_ok(_s.answer[_i + 1] != _s.before[_i + 1], $"lamp {_i} changed for others too: {_s.before} {_s.answer}");
            if (array_length(_s.answer) >= 7) for (var _i = 4; _i < 7; _i++) gt_same(_s.answer[_i], _s.before[_i], "the lock itself didn't change");
            desktop_input_lights_release();
            return true;
        },
        function(_s) { return !_s.look || _s.ms > 400; },
        function(_s) { return !_s.look || gt_answer_of(_s, "lamps "); },
        function(_s) { if (_s.look) gt_ok(array_equals(_s.answer, _s.before), $"all as before: {_s.before} {_s.answer}"); return true; }]);
}

function gt_shutdown()
{
    desktop_input_test_mode(DesktopInput.LidAngle, true);
    desktop_input_test_mode(DesktopInput.LockLights, true);
    desktop_input_light_set(1, true);
    desktop_input_lid_start(1, gt_ear());
    desktop_input_windows_start(30, gt_ear());
    desktop_input_typing_start(700, gt_ear());
    desktop_input_shutdown();
    gt_ok(!desktop_input_lid_is_active() && !desktop_input_windows_is_active() && !desktop_input_typing_is_active() && !desktop_input_lights_are_held(), "everything stopped");
    gt_code(desktop_input_test_lid(50), DesktopInputError.NotStarted, "the made-up input is off too");
    desktop_input_shutdown();
    global.gt_state.events = [];
    gt_code(desktop_input_windows_start(30, gt_ear()), 0, "and it starts again");
    return gt_steps([
        function(_s) { return gt_count() > 0 || _s.ms > 3000; },
        function(_s) { gt_ok(gt_count() > 0, "events after a new start"); desktop_input_shutdown(); if (global.gt_state.helper) gt_ask("quit"); return true; },
        function(_s) { return _s.ms > 300; }]);
}
