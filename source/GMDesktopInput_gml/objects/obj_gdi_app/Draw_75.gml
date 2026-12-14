/// @desc Pictures for the autotest: after the GUI is drawn
if (shot != "")
{
    show_debug_message($"GDI: shot {shot} .");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmdesktopinput_autotest_{shot}.png");
    shot = "";
}
