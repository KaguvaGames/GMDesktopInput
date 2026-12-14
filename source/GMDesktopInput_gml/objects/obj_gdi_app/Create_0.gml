/// The demo's controller: shows one page at a time, and runs the autotest
names = ["Window Hopper", "Crocodile", "Balloon", "Night Train", "Three Lamps", "Tests"];
TESTS = 5;
page = -1;
works = desktop_input_get_availability(DesktopInput.LockLights) != DesktopInputError.NotSupported || desktop_input_get_availability(DesktopInput.DesktopWindows) != DesktopInputError.NotSupported;
scene = undefined;
draw_set_font(-1);
draw_set_circle_precision(48);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMDESKTOPINPUT_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every page,
// then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMDESKTOPINPUT_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
global.demo_auto = autotest; // the pages play by themselves
order = [TESTS, 0, 0, 1, 2, 3, 4];
turn = -1;
frames = 0;
shot = "";

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    switch (_page)
    {
        // the autotest's first picture has the real windows, the others made-up input
        case 0: scene = new DemoDesktop(autotest && turn != 1); break;
        case 1: scene = new DemoLid(autotest); break;
        case 2: scene = new DemoTrackpad(autotest); break;
        case 3: scene = new DemoTyping(autotest); break;
        case 4: scene = new DemoLights(); break;
        default: gt_start(); break;
    }
};

write_log = function(_text)
{
    if (os_browser != browser_not_a_browser) return;
    var _f = file_text_open_write("gmdesktopinput_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
};
if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GDI: exception {_e.longMessage}");
    desktop_input_shutdown(); // the lamps
    var _text = "";
    if (variable_global_exists("gt_state")) for (var _i = 0; _i < array_length(global.gt_state.lines); _i++) _text += global.gt_state.lines[_i] + "\n";
    write_log($"{_text}{_e.longMessage}\nRESULT=FAIL\n");
    return 1;
});
else open_page(0);
