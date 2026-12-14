if (page == TESTS) gt_step();
else if (turn < 0 && autotest) { frames++; if (frames > 30) { turn = 0; frames = 0; open_page(order[0]); } exit; } // let the window appear
else if (scene != undefined && works) scene.step();

if (!autotest)
{
    var _n = array_length(names);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 56) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / _n), 0, _n - 1));
    exit;
}

// the autotest: each page for a while, and a picture of it
frames++;
if (page == TESTS && !global.gt_state.done) { frames = 0; exit; }
if (frames == 200) shot = string(turn) + "_" + ["tests", "desktop_real", "desktop", "lid", "trackpad", "typing", "lights"][turn];
if (frames < 204 + (os_browser == browser_not_a_browser ? 0 : 90)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
turn++;
if (turn < array_length(order)) { open_page(order[turn]); exit; }
if (scene != undefined) scene.clean();
scene = undefined;
desktop_input_shutdown();
var _t = global.gt_state, _text = $"{desktop_input_get_version()}, on os {os_type}, browser {os_browser}\n", _result = _t.failed == 0 && _t.passed > 30 ? "PASS" : "FAIL";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
write_log(_text + $"{_t.passed} passed, {_t.failed} failed, {_t.skipped} not checked\nRESULT={_result}\n");
show_debug_message($"GDI: {_t.passed} passed, {_t.failed} failed, {_t.skipped} not checked RESULT={_result}");
turn = 0;
autotest = false;
if (os_browser == browser_not_a_browser) game_end();
