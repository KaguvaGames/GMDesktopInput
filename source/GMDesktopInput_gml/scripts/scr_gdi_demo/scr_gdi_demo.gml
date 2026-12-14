// The demo's pages: one tiny game per input. obj_gdi_app shows one at a time.
//   DemoDesktop   Window Hopper: the real windows of the desktop are the platforms
//   DemoLid       Crocodile: the lid of the MacBook is its mouth
//   DemoTrackpad  Balloon: press harder to blow it up, press deep to let it fly
//   DemoTyping    Night Train: a steady typist drives it without breaking the glasses
//   DemoLights    Three Lamps: repeat what the keyboard's lock lights show
// Where the computer lacks an input, the page uses the made-up one, steered with the mouse, and says so.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the build scripts turn it on for phones, which have no environment variables
#macro DEMO_BACK #101821
#macro DEMO_PANEL #1f2833
#macro DEMO_TEXT #dce6f0
#macro DEMO_SOFT #8fa3b8
#macro DEMO_HOT #ffd166
#macro DEMO_GOOD #81c995

function demo_text(_x, _y, _text, _color = DEMO_TEXT, _scale = 1, _align = fa_left)
{
    draw_set_halign(_align);
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color)
{
    draw_set_color(_color);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 14, 14, false);
    draw_set_color(c_white);
}
function demo_rect(_x, _y, _w, _h, _color)
{
    draw_set_color(_color);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_color(c_white);
}
/// A button on the screen: true when it was clicked just now
function demo_click(_x, _y, _w, _h, _text, _on = true)
{
    var _over = _on && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    demo_box(_x, _y, _w, _h, _over ? #3f5f80 : #2b3b4d);
    demo_text(_x + _w / 2, _y + _h / 2 - 10, _text, _on ? DEMO_TEXT : #566577, 1.2, fa_center);
    return _over && mouse_check_button_pressed(mb_left);
}
function demo_note(_text)
{
    draw_set_alpha(0.75);
    demo_rect(0, 682, DEMO_W, 38, DEMO_BACK);
    draw_set_alpha(1);
    demo_text(DEMO_W / 2, 691, _text, DEMO_TEXT, 1.2, fa_center);
}

// ------------------------------------------------------------------------------------------------ Window Hopper

#macro HOP_WIDE 26 // the hero, in desktop pixels
#macro HOP_TALL 44

/// The hero runs along the top edges of the real windows and rides on them when somebody drags them. Two views: the whole desktop made
/// small, and the looking glass, where the game's window shows what is behind it in its real size.
function DemoDesktop(_pretend = false) constructor
{
    pretend = _pretend || !desktop_input_is_available(DesktopInput.DesktopWindows);
    glass = false;
    edges = [];
    list = undefined;
    names = {};
    stars = 0;
    star = undefined;
    hero = { x: 0, y: 0, vx: 0, vy: 0, on: 0, face: 1, step: 0, placed: false };
    fresh = false;
    if (pretend) desktop_input_test_mode(DesktopInput.DesktopWindows, true);
    time = 0;
    desktop_input_windows_start(60, function(_event) { fresh = true; });

    /// Some made-up windows that move, for a computer that shows none, and for the pictures
    static fake = function()
    {
        desktop_input_test_window(2, 160, 640, 620, 360);
        desktop_input_test_window(3, 980 + 160 * sin(time / 70), 520, 640, 420);
        desktop_input_test_window(4, 560, 330 + 60 * sin(time / 55), 420, 250);
        desktop_input_test_window(5, 1330, 250, 430, 200);
        desktop_input_test_window(6, 90, 260, 340, 220);
    };
    static find = function(_list, _id) { for (var _i = 0; _i < _list.count; _i++) if (_list.windows[_i].id == _id) return _list.windows[_i]; return undefined; };
    static name_of = function(_id)
    {
        var _k = string(_id);
        if (!variable_struct_exists(names, _k)) names[$ _k] = desktop_input_window_get_app(_id);
        return names[$ _k];
    };
    /// New windows from the system: whoever stands on one goes where it went
    static take = function()
    {
        fresh = false;
        var _new = desktop_input_windows_get();
        if (_new.error != 0) return;
        if (list != undefined && hero.on > 0)
        {
            var _was = find(list, hero.on), _is = find(_new, hero.on);
            if (_was != undefined && _is != undefined) { hero.x += _is.x - _was.x; hero.y += _is.y - _was.y; }
            else hero.on = 0; // closed or minimised under its feet
        }
        list = _new;
        edges = desktop_input_windows_get_platforms(HOP_WIDE, false).platforms; // the game's own window is the glass one looks through
        if (!hero.placed) { hero.placed = true; hero.x = list.desktop_x + list.desktop_width * 0.5; hero.y = list.desktop_y; }
    };
    static step = function()
    {
        time++;
        if (pretend) fake();
        if (fresh) take();
        if (list == undefined) return;
        if (keyboard_check_pressed(ord("G"))) glass = !glass;
        var _left = keyboard_check(vk_left) || keyboard_check(ord("A")), _right = keyboard_check(vk_right) || keyboard_check(ord("D"));
        var _jump = keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"));
        if (pretend && global.demo_auto) { _right = (time div 90) mod 2 == 0; _left = !_right; _jump = time mod 50 == 0; }
        var _goal = (_right - _left) * 7;
        hero.vx += (_goal - hero.vx) * 0.25;
        if (_goal != 0) hero.face = sign(_goal);
        hero.x = clamp(hero.x + hero.vx, list.desktop_x + HOP_WIDE / 2, list.desktop_x + list.desktop_width - HOP_WIDE / 2);
        hero.step += abs(hero.vx) * 0.06;
        if (hero.on != 0 && _jump) { hero.on = 0; hero.vy = -19; }
        var _floor = list.desktop_y + list.desktop_height;
        // is there still an edge under the feet?
        if (hero.on > 0)
        {
            var _under = false;
            for (var _i = 0; _i < array_length(edges); _i++) { var _e = edges[_i]; if (_e.window == hero.on && abs(_e.y - hero.y) < 3 && hero.x + HOP_WIDE / 2 > _e.x && hero.x - HOP_WIDE / 2 < _e.x + _e.width) _under = true; }
            if (!_under || keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) { hero.on = 0; hero.y += 4; }
        }
        if (hero.on == 0)
        {
            hero.vy = min(hero.vy + 0.9, 22);
            var _from = hero.y;
            hero.y += hero.vy;
            if (hero.vy > 0)
            {
                var _best = _floor, _on = -1; // -1: the bottom of the desktop
                for (var _i = 0; _i < array_length(edges); _i++)
                {
                    var _e = edges[_i];
                    if (_from <= _e.y + 1 && hero.y >= _e.y && _e.y < _best && hero.x + HOP_WIDE / 2 > _e.x && hero.x - HOP_WIDE / 2 < _e.x + _e.width) { _best = _e.y; _on = _e.window; }
                }
                if (hero.y >= _best) { hero.y = _best; hero.vy = 0; hero.on = _on; }
            }
        }
        // a star above some edge
        if (star != undefined)
        {
            var _w = find(list, star.window);
            if (_w == undefined) star = undefined;
            else if (point_distance(_w.x + star.dx, _w.y - 40, hero.x, hero.y - HOP_TALL / 2) < 42) { stars++; star = undefined; }
        }
        else if (array_length(edges) > 0)
        {
            var _e = edges[irandom(array_length(edges) - 1)], _w = find(list, _e.window);
            if (_w != undefined) star = { window: _e.window, dx: _e.x - _w.x + random_range(0.2, 0.8) * _e.width };
        }
    };
    static draw = function()
    {
        if (list == undefined) { demo_text(DEMO_W / 2, 340, "Looking for windows ...", DEMO_SOFT, 1.6, fa_center); return; }
        // how desktop pixels become pixels of the game
        var _s, _ox, _oy;
        if (glass)
        {
            _s = DEMO_W / max(1, window_get_width());
            _ox = -window_get_x() * _s;
            _oy = -window_get_y() * _s;
        }
        else
        {
            _s = min(1180 / list.desktop_width, 560 / list.desktop_height);
            _ox = (DEMO_W - list.desktop_width * _s) / 2 - list.desktop_x * _s;
            _oy = 92 - list.desktop_y * _s;
        }
        var _dx = list.desktop_x * _s + _ox, _dy = list.desktop_y * _s + _oy, _dw = list.desktop_width * _s, _dh = list.desktop_height * _s;
        draw_rectangle_color(_dx, _dy, _dx + _dw, _dy + _dh, #243b55, #243b55, #3a5b6e, #3a5b6e, false);
        for (var _i = list.count - 1; _i >= 0; _i--)
        {
            var _w = list.windows[_i];
            if (_w.is_game) continue;
            var _x = _w.x * _s + _ox, _y = _w.y * _s + _oy, _ww = _w.width * _s, _hh = _w.height * _s, _c = make_color_hsv((_w.id * 47) mod 255, 70, 90);
            demo_rect(_x, _y, _ww, _hh, _c);
            demo_rect(_x, _y, _ww, min(_hh, 22), merge_color(_c, c_white, 0.15));
            if (_ww > 90 && _hh > 22) demo_text(_x + 8, _y + 4, name_of(_w.id), c_white);
        }
        for (var _i = 0; _i < array_length(edges); _i++)
        {
            var _e = edges[_i];
            draw_line_width_color(_e.x * _s + _ox, _e.y * _s + _oy, (_e.x + _e.width) * _s + _ox, _e.y * _s + _oy, 4, _e.window == hero.on ? DEMO_GOOD : DEMO_HOT, _e.window == hero.on ? DEMO_GOOD : DEMO_HOT);
        }
        var _z = max(_s, 0.75); // in the small view the hero stays big enough to see
        if (star != undefined)
        {
            var _w = find(list, star.window);
            if (_w != undefined)
            {
                var _sx = (_w.x + star.dx) * _s + _ox, _sy = _w.y * _s + _oy - 40 * _z + 4 * sin(time / 12);
                draw_set_color(DEMO_HOT);
                for (var _i = 0; _i < 5; _i++)
                {
                    var _a = 90 + _i * 72 + time;
                    draw_triangle(_sx + lengthdir_x(16 * _z, _a), _sy + lengthdir_y(16 * _z, _a), _sx + lengthdir_x(8 * _z, _a + 72), _sy + lengthdir_y(8 * _z, _a + 72), _sx + lengthdir_x(8 * _z, _a - 72), _sy + lengthdir_y(8 * _z, _a - 72), false);
                }
                draw_set_color(c_white);
            }
        }
        draw_hero(hero.x * _s + _ox, hero.y * _s + _oy, _z);
        if (!glass) for (var _i = 0; _i < list.count; _i++) if (list.windows[_i].is_game)
        {
            var _w = list.windows[_i];
            draw_set_alpha(0.35);
            draw_set_color(c_white);
            draw_rectangle(_w.x * _s + _ox, _w.y * _s + _oy, (_w.x + _w.width) * _s + _ox, (_w.y + _w.height) * _s + _oy, true);
            draw_set_alpha(1);
        }
        demo_box(24, 64, 360, 30, DEMO_PANEL);
        demo_text(36, 70, $"Stars {stars}     {array_length(edges)} edges of {list.count} windows", DEMO_HOT, 1.1);
        if (demo_click(DEMO_W - 230, 62, 206, 32, glass ? "Whole desktop (G)" : "Looking glass (G)")) glass = !glass;
        var _limit = desktop_input_windows_get_coverage() == DesktopInputWindowsCoverage.OnlyX11 ? " Wayland only tells about older (X11) programs." : "";
        demo_note((pretend ? "Made-up windows. " : "") + (glass ? "This window shows what is behind it: drag it around to follow the hero." : "Arrows or WASD and Space. Drag one of your windows while the hero stands on it!") + _limit);
    };
    static draw_hero = function(_x, _y, _z)
    {
        var _w = HOP_WIDE * _z, _h = HOP_TALL * _z, _leg = sin(hero.step * 2) * 6 * _z * (hero.on != 0);
        demo_rect(_x - 8 * _z + _leg, _y - 12 * _z, 6 * _z, 12 * _z, #2b3a67);
        demo_rect(_x + 2 * _z - _leg, _y - 12 * _z, 6 * _z, 12 * _z, #2b3a67);
        draw_set_color(#e4572e);
        draw_roundrect_ext(_x - _w / 2, _y - _h + 14 * _z, _x + _w / 2, _y - 9 * _z, 10 * _z, 10 * _z, false);
        draw_set_color(#ffd9b0);
        draw_circle(_x, _y - _h + 9 * _z, 11 * _z, false);
        draw_set_color(#20252b);
        draw_circle(_x + 4 * _z * hero.face, _y - _h + 8 * _z, 2 * _z, false);
        demo_rect(_x - 12 * _z, _y - _h - 4 * _z, 24 * _z, 6 * _z, #2f6f8f);
        draw_set_color(c_white);
    };
    static clean = function() { desktop_input_windows_stop(); if (pretend) desktop_input_test_mode(DesktopInput.DesktopWindows, false); };
}

// ------------------------------------------------------------------------------------------------ Crocodile

/// The lid is the crocodile's mouth: open it, wait until a fish is inside, and shut it quickly (not all the way: the Mac would sleep)
function DemoLid(_pretend = false) constructor
{
    pretend = _pretend || !desktop_input_is_available(DesktopInput.LidAngle);
    if (pretend) desktop_input_test_mode(DesktopInput.LidAngle, true);
    angle = 110;
    if (pretend) desktop_input_test_lid(angle);
    desktop_input_lid_start(1, function(_event) { angle = _event.angle; speed_seen = _event.velocity; });
    speed_seen = 0;
    jaw = 1;
    eaten = 0;
    missed = 0;
    fish = [];
    time = 0;
    splash = 0;
    static step = function()
    {
        time++;
        splash *= 0.93;
        if (pretend)
        {
            var _y = global.demo_auto ? 400 + 220 * sin(time / 25) : device_mouse_y_to_gui(0);
            desktop_input_test_lid(round(clamp(130 - (_y - 120) / 5, 45, 130)));
        }
        // 60 degrees is shut, 110 wide open
        var _before = jaw;
        jaw += (clamp((angle - 60) / 50, 0, 1) - jaw) * 0.5;
        if (time mod 70 == 1) array_push(fish, { x: DEMO_W + 40, y: random_range(380, 480), v: random_range(5, 8), hue: irandom(255), out: 0 });
        for (var _i = array_length(fish) - 1; _i >= 0; _i--)
        {
            var _f = fish[_i];
            _f.x -= _f.v;
            var _inside = _f.x < 640 && _f.x > 380;
            if (_inside && _before > 0.25 && jaw <= 0.25) { eaten++; splash = 1; array_delete(fish, _i, 1); continue; }
            if (_f.x < 660 && _f.x > 620 && jaw < 0.35) { _f.v = -abs(_f.v) * 1.4; missed++; } // the mouth is shut: it turns round
            if (_f.x < 330 || _f.x > DEMO_W + 80) array_delete(fish, _i, 1);
        }
    };
    static draw = function()
    {
        draw_rectangle_color(0, 60, DEMO_W, DEMO_H, #2d6a7a, #2d6a7a, #12323f, #12323f, false);
        for (var _i = 0; _i < 14; _i++) { draw_set_alpha(0.25); draw_circle_color((_i * 97 + time * 0.3) mod DEMO_W, 640 - (time * (1 + _i mod 3) + _i * 90) mod 560, 4 + _i mod 5, c_white, c_aqua, true); }
        draw_set_alpha(1);
        for (var _i = 0; _i < array_length(fish); _i++)
        {
            var _f = fish[_i], _c = make_color_hsv(_f.hue, 170, 240), _d = sign(_f.v);
            draw_set_color(_c);
            draw_ellipse(_f.x - 26, _f.y - 13, _f.x + 26, _f.y + 13, false);
            draw_triangle(_f.x + 22 * _d, _f.y, _f.x + 44 * _d, _f.y - 15, _f.x + 44 * _d, _f.y + 15, false);
            draw_circle_color(_f.x - 14 * _d, _f.y - 4, 3, c_black, c_black, false);
        }
        // the head is at the left, the jaws open to the right
        var _a = jaw * 34, _hx = 330, _hy = 430;
        draw_set_color(#3f7d3a);
        draw_ellipse(-120, 330, 380, 560, false);
        jaw_draw(_hx, _hy, _a, #4f9a48, 1);
        jaw_draw(_hx, _hy, -_a * 0.6, #3f7d3a, -1);
        draw_circle_color(280, 350 - _a * 0.5, 26, #6fbf66, #4f9a48, false);
        draw_circle_color(286, 348 - _a * 0.5, 13, c_white, c_white, false);
        draw_circle_color(290, 348 - _a * 0.5, 6, c_black, c_black, false);
        if (splash > 0.05) demo_text(600, 330 - 60 * (1 - splash), "SNAP!", merge_color(#2d6a7a, DEMO_HOT, splash), 4, fa_center);
        draw_set_color(c_white);
        demo_text(40, 80, $"Eaten {eaten}", DEMO_HOT, 2);
        // the lid, from the side
        var _x = 1130, _y = 200;
        draw_line_width_color(_x, _y, _x + 100, _y, 7, DEMO_TEXT, DEMO_TEXT);
        draw_line_width_color(_x, _y, _x + lengthdir_x(100, angle), _y + lengthdir_y(100, angle), 7, DEMO_HOT, DEMO_HOT);
        demo_text(_x + 10, _y + 14, $"{round(angle)} degrees", DEMO_TEXT, 1.2, fa_center);
        demo_note(pretend ? "No lid sensor here: the mouse, up and down, moves a made-up lid." : "Move the lid of your MacBook: open the mouth, and snap when a fish is inside. Don't shut it all the way.");
    };
    static jaw_draw = function(_x, _y, _a, _c, _up)
    {
        var _ex = _x + lengthdir_x(330, _a), _ey = _y + lengthdir_y(330, _a), _nx = lengthdir_x(54, _a + 90 * _up), _ny = lengthdir_y(54, _a + 90 * _up);
        draw_set_color(c_white);
        for (var _i = 1; _i < 11; _i++)
        {
            var _px = lerp(_x, _ex, _i / 11), _py = lerp(_y, _ey, _i / 11);
            draw_triangle(_px - 11, _py, _px + 11, _py, _px - _nx * 0.4, _py - _ny * 0.4, false);
        }
        draw_set_color(_c);
        draw_triangle(_x - 60, _y, _ex, _ey, _x - 20 + _nx * 1.6, _y + _ny * 1.6, false);
        draw_triangle(_x - 20 + _nx * 1.6, _y + _ny * 1.6, _ex, _ey, _ex + _nx * 0.7, _ey + _ny * 0.7, false);
        draw_circle(_ex + _nx * 0.35, _ey + _ny * 0.35, 20, false);
    };
    static clean = function() { desktop_input_lid_stop(); if (pretend) desktop_input_test_mode(DesktopInput.LidAngle, false); };
}

// ------------------------------------------------------------------------------------------------ Balloon

/// Pressing blows the balloon up, a deep press lets it fly: as close to the ring as you can, for the most points
function DemoTrackpad(_pretend = false) constructor
{
    force = !_pretend && desktop_input_is_available(DesktopInput.TrackpadPressure);
    fingers = !_pretend && desktop_input_is_available(DesktopInput.TrackpadTouches);
    pretend = !force && !fingers;
    if (pretend) { desktop_input_test_mode(DesktopInput.TrackpadPressure, true); desktop_input_test_mode(DesktopInput.TrackpadTouches, true); }
    deep = false;
    desktop_input_trackpad_start(function(_event) { if (_event.stage == 2) deep = true; });
    size = 20;
    ring = 90;
    fly = 0;
    flown = 20;
    said = "";
    points = 0;
    held = 0;
    time = 0;
    static step = function()
    {
        time++;
        var _down = global.demo_auto ? (time mod 110) < 70 : mouse_check_button(mb_left) && device_mouse_y_to_gui(0) > 64;
        held = _down ? min(1, held + 0.014) : 0;
        if (pretend)
        {
            // holding the button longer presses harder
            desktop_input_test_pressure(_down ? (held >= 1 ? 2 : 1) : 0, held);
            desktop_input_test_touch(1, clamp(device_mouse_x_to_gui(0) / DEMO_W, 0, 1), clamp(device_mouse_y_to_gui(0) / DEMO_H, 0, 1), true);
        }
        var _p = desktop_input_trackpad_get_pressure(), _stage = desktop_input_trackpad_get_stage();
        if (!force && !pretend) { _p = held; _stage = _down; if (held >= 1) deep = true; } // fingers but no pressure: the time of the click
        if (fly > 0) { fly -= 0.012; return; }
        if (_stage == 1) size += 0.4 + _p * 1.6;
        if (deep)
        {
            deep = false;
            flown = size;
            var _off = abs(size - ring);
            said = _off < 6 ? "Perfect! +10" : (_off < 18 ? "Good, +5" : (size > ring ? "Too big" : "Too small"));
            points += _off < 6 ? 10 : (_off < 18 ? 5 : 0);
            send();
        }
        else if (size > 190) { said = "Bang!"; flown = 0; send(); }
    };
    static send = function() { fly = 1; size = 20; held = 0; ring = irandom_range(60, 150); };
    static draw = function()
    {
        draw_rectangle_color(0, 60, DEMO_W, DEMO_H, #5b7fb5, #5b7fb5, #c9b6a4, #c9b6a4, false);
        if (fly > 0 && flown > 0) balloon(640 + 60 * sin(fly * 9), 360 - (1 - fly) * 620, flown);
        if (fly > 0) demo_text(640, 250, said, c_white, 3, fa_center);
        else balloon(640, 360, size);
        if (fly <= 0) for (var _i = 0; _i < 40; _i++) draw_circle(640 + lengthdir_x(ring, _i * 9), 360 + lengthdir_y(ring, _i * 9), 2, false);
        demo_text(40, 80, $"Points {points}", c_white, 2);
        // how hard
        var _p = desktop_input_trackpad_get_pressure(), _stage = desktop_input_trackpad_get_stage();
        demo_box(60, 180, 46, 400, #33465c);
        demo_box(66, 574 - 388 * _p, 34, 388 * _p, _stage == 2 ? #e4572e : DEMO_HOT);
        demo_text(83, 590, ["not pressed", "click", "deep"][_stage], c_white, 1.2, fa_center);
        // the trackpad and its fingers
        demo_box(960, 420, 280, 180, #33465c);
        var _t = desktop_input_trackpad_get_touches();
        for (var _i = 0; _i < _t.count; _i++) draw_circle_color(960 + 280 * _t.touches[_i].x, 420 + 180 * _t.touches[_i].y, 16, DEMO_HOT, #e4572e, false);
        demo_text(1100, 606, $"{_t.count} finger{_t.count == 1 ? "" : "s"}", c_white, 1.2, fa_center);
        demo_note(pretend ? "No trackpad here: hold the mouse button, longer is harder. Let it fly at the ring's size." : (force ? "Press the trackpad to blow, press deeper to let it fly at the ring's size." : "This trackpad knows fingers but no pressure: hold the click instead."));
    };
    static balloon = function(_x, _y, _r)
    {
        draw_line_width_color(_x, _y + _r, _x + 8 * sin(time / 14), _y + _r + 110, 3, c_white, #8a7a70);
        draw_set_color(#c8392f);
        draw_triangle(_x - 9, _y + _r + 10, _x + 9, _y + _r + 10, _x, _y + _r - 6, false);
        draw_circle_color(_x, _y, _r, #f0675a, #c8392f, false);
        draw_set_alpha(0.5);
        draw_ellipse_color(_x - _r * 0.55, _y - _r * 0.65, _x - _r * 0.15, _y - _r * 0.2, c_white, #f0675a, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
    };
    static clean = function()
    {
        desktop_input_trackpad_stop();
        if (pretend) { desktop_input_test_mode(DesktopInput.TrackpadPressure, false); desktop_input_test_mode(DesktopInput.TrackpadTouches, false); }
    };
}

// ------------------------------------------------------------------------------------------------ Night Train

/// Typing drives the train: faster typing, more speed. An uneven rhythm shakes it, and the glasses on the wagon fall
function DemoTyping(_pretend = false) constructor
{
    pretend = _pretend;
    if (pretend) desktop_input_test_mode(DesktopInput.TypingRhythm, true);
    puffs = [];
    event_text = "";
    stroke = function(_event)
    {
        if (_event.type == DesktopInputTypingType.Stroke) array_push(puffs, { x: 985, y: 330, r: 8, a: 1 });
        if (_event.type == DesktopInputTypingType.BurstEnded) event_text = $"{_event.count} keys in {string_format(_event.duration_ms / 1000, 0, 1)} s, {round(_event.steadiness * 100)} % steady";
    };
    desktop_input_typing_start(900, stroke);
    glasses = 5;
    tilt = 0;
    far = 0;
    pace = 0;
    time = 0;
    static step = function()
    {
        time++;
        if (pretend) desktop_input_test_typing(1000 / 60, time mod 11 == 0);
        var _t = desktop_input_typing_get();
        pace += (min(_t.keys_per_second, 14) - pace) * 0.04;
        far += pace * 0.12;
        // shaking: an uneven rhythm, the more the faster
        var _shake = _t.in_burst && _t.burst_count > 5 ? max(0, 0.72 - _t.steadiness) * 2 : 0;
        tilt = clamp(tilt + _shake * 0.03 - 0.008, 0, 1);
        if (tilt >= 1 && glasses > 0) { glasses--; tilt = 0.4; }
        for (var _i = array_length(puffs) - 1; _i >= 0; _i--) { var _p = puffs[_i]; _p.x -= pace * 0.9 + 1; _p.y -= 1.6; _p.r += 0.7; _p.a -= 0.014; if (_p.a <= 0) array_delete(puffs, _i, 1); }
    };
    static draw = function()
    {
        draw_rectangle_color(0, 60, DEMO_W, 500, #141a33, #141a33, #3b3560, #3b3560, false);
        draw_circle_color(1100, 170, 44, #fff3c9, #f2dfa0, false);
        for (var _i = 0; _i < 9; _i++) { var _x = ((_i * 260 - far * 4) mod 2340 + 2340) mod 2340 - 300; draw_set_color(#1d2444); draw_triangle(_x, 500, _x + 420, 500, _x + 210, 250 + (_i * 61) mod 120, false); }
        for (var _i = 0; _i < 12; _i++) { var _x = ((_i * 150 - far * 22) mod 1800 + 1800) mod 1800 - 150; draw_set_color(#10162c); draw_triangle(_x, 505, _x + 70, 505, _x + 35, 380 + (_i * 37) mod 60, false); }
        demo_rect(0, 500, DEMO_W, 220, #20263f);
        for (var _i = 0; _i < 24; _i++) demo_rect(((_i * 60 - far * 60) mod 1440 + 1440) mod 1440 - 60, 518, 30, 10, #6b5a4a);
        demo_rect(0, 510, DEMO_W, 6, #a9b4c4);
        for (var _i = 0; _i < array_length(puffs); _i++) { var _p = puffs[_i]; draw_set_alpha(_p.a * 0.6); draw_circle_color(_p.x, _p.y, _p.r, #cfd6e6, #8790a8, false); }
        draw_set_alpha(1);
        var _j = tilt * 5 * sin(time * 0.9);
        // the engine
        demo_box(760, 400 + _j, 250, 80, #b23a48);
        demo_box(760, 340 + _j, 90, 120, #8f2d3a);
        demo_rect(776, 356 + _j, 56, 38, #ffe08a);
        demo_rect(970, 345 + _j, 28, 60, #5a1f28);
        wheels(800, 4);
        // the wagon with the glasses
        demo_box(380, 430 + _j, 330, 46, #4a6fa5);
        demo_rect(700, 462, 70, 8, #555f70);
        wheels(430, 3);
        for (var _i = 0; _i < 5; _i++)
        {
            if (_i >= glasses) continue;
            var _a = 25 * tilt * sin(time * 0.7 + _i), _gx = 420 + _i * 62, _gy = 430 + _j, _tx = _gx + lengthdir_x(54, 90 + _a), _ty = _gy + lengthdir_y(54, 90 + _a);
            draw_line_width_color(_gx, _gy, _tx, _ty, 4, c_white, c_white);
            draw_circle_color(_tx, _ty, 14, #e8a0b4, #b34765, false);
        }
        draw_set_color(c_white);
        var _t = desktop_input_typing_get();
        demo_text(40, 80, $"{round(far)} m", DEMO_HOT, 2.4);
        demo_text(40, 130, $"{round(_t.words_per_minute)} words a minute", DEMO_TEXT, 1.5);
        demo_text(40, 160, $"steady: {round(_t.steadiness * 100)} %", _t.steadiness > 0.72 || !_t.in_burst ? DEMO_GOOD : #e07a5f, 1.5);
        demo_text(40, 190, $"glasses: {glasses} of 5", DEMO_TEXT, 1.5);
        demo_text(640, 590, event_text, DEMO_SOFT, 1.5, fa_center);
        if (glasses == 0 && demo_click(540, 620, 200, 44, "New glasses")) glasses = 5;
        demo_note("Type anything: fast makes speed, a steady rhythm keeps the glasses whole. The game never learns which keys.");
    };
    static wheels = function(_x, _n)
    {
        for (var _i = 0; _i < _n; _i++)
        {
            var _cx = _x + _i * 62, _a = -far * 40;
            draw_circle_color(_cx, 490, 22, #3a4152, #23283a, false);
            draw_line_width_color(_cx - lengthdir_x(18, _a), 490 - lengthdir_y(18, _a), _cx + lengthdir_x(18, _a), 490 + lengthdir_y(18, _a), 4, #a9b4c4, #a9b4c4);
        }
    };
    static clean = function() { desktop_input_typing_stop(); if (pretend) desktop_input_test_mode(DesktopInput.TypingRhythm, false); };
}

// ------------------------------------------------------------------------------------------------ Three Lamps

/// The lock lights of the keyboard show a row of flashes, one longer each time; the player repeats it with 1, 2 and 3
function DemoLights(_pretend = false) constructor
{
    real_ones = [false, false, false];
    for (var _i = 0; _i < 3; _i++) real_ones[_i] = !_pretend && desktop_input_light_is_available(_i);
    lit = [0, 0, 0];
    row = [];
    at = 0;
    state = "wait"; // wait, show, listen, wrong
    timer = 50;
    best = 0;
    static names = ["Caps Lock", "Num Lock", "Scroll Lock"];
    static lamp = function(_i, _on)
    {
        lit[_i] = _on;
        if (real_ones[_i]) desktop_input_light_set(_i, _on);
    };
    static dark = function() { for (var _i = 0; _i < 3; _i++) lamp(_i, false); };
    static step = function()
    {
        timer--;
        switch (state)
        {
            case "wait":
                if (timer > 0) break;
                array_push(row, irandom(2));
                state = "show";
                at = 0;
                timer = 60;
                dark();
                break;
            case "show": // dark for 12 steps, lit for 22, for each flash
                if (timer == 22) lamp(row[at], true);
                if (timer > 0) break;
                lamp(row[at], false);
                at++;
                timer = 34;
                if (at >= array_length(row)) { state = "listen"; at = 0; timer = 0; }
                break;
            case "listen":
                for (var _i = 0; _i < 3; _i++)
                {
                    var _hit = keyboard_check_pressed(ord("1") + _i) || (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), 250 + _i * 280, 200, 470 + _i * 280, 460));
                    if (_hit) { hit(_i); break; }
                }
                if (timer == 0) dark();
                break;
            case "wrong": if (timer <= 0) { row = []; state = "wait"; timer = 30; dark(); } break;
        }
    };
    static hit = function(_i)
    {
        dark();
        if (_i != row[at]) { state = "wrong"; timer = 80; for (var _k = 0; _k < 3; _k++) lamp(_k, true); return; }
        lamp(_i, true);
        timer = 14;
        at++;
        if (at < array_length(row)) return;
        best = max(best, array_length(row));
        state = "wait";
        timer = 50;
    };
    static draw = function()
    {
        demo_text(640, 90, state == "listen" ? "Your turn: 1, 2, 3" : (state == "wrong" ? "Not that one. Again!" : "Watch the keyboard ..."), state == "wrong" ? #e07a5f : DEMO_HOT, 2.4, fa_center);
        for (var _i = 0; _i < 3; _i++)
        {
            var _x = 250 + _i * 280;
            demo_box(_x, 200, 220, 260, DEMO_PANEL);
            if (lit[_i])
            {
                gpu_set_blendmode(bm_add);
                draw_set_alpha(0.12);
                for (var _k = 1; _k < 7; _k++) draw_circle_color(_x + 110, 300, 40 + _k * 16, #49ff8b, c_black, false);
                draw_set_alpha(1);
                gpu_set_blendmode(bm_normal);
            }
            draw_circle_color(_x + 110, 300, 40, lit[_i] ? c_white : #2b3b34, lit[_i] ? #49ff8b : #1a2520, false);
            demo_text(_x + 110, 380, string(_i + 1), DEMO_TEXT, 2, fa_center);
            demo_text(_x + 110, 425, names[_i] + (real_ones[_i] ? "" : " (only here)"), DEMO_SOFT, 1, fa_center);
        }
        demo_text(640, 520, $"Longest row: {best}", DEMO_TEXT, 1.6, fa_center);
        demo_note(real_ones[0] || real_ones[1] || real_ones[2] ? "The lamps are the real ones of your keyboard. They go back to how they were when you leave." : "This computer doesn't let a game switch the keyboard's lamps: play on the screen.");
    };
    static clean = function() { desktop_input_lights_release(); };
}
