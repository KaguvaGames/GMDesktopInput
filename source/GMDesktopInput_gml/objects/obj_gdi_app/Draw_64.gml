draw_clear(DEMO_BACK);
if (!works && page != TESTS)
{
    demo_text(DEMO_W / 2, 320, "These inputs only exist on computers: Windows, macOS and Linux.", DEMO_TEXT, 2, fa_center);
    demo_text(DEMO_W / 2, 370, desktop_input_last_error(), DEMO_SOFT, 1.4, fa_center);
}
else if (scene != undefined) scene.draw();
var _n = array_length(names), _w = DEMO_W / _n;
demo_rect(0, 0, DEMO_W, 56, DEMO_BACK);
for (var _i = 0; _i < _n; _i++)
{
    demo_box(_i * _w + 3, 4, _w - 6, 46, _i == page ? #2f6f8f : #26313d);
    demo_text((_i + 0.5) * _w, 16, names[_i], c_white, 1.3, fa_center);
}
if (page == TESTS)
{
    var _t = global.gt_state, _k = array_length(_t.lines);
    demo_text(24, 70, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? DEMO_GOOD : #e07a5f, 1.6);
    for (var _i = max(0, _k - 26); _i < _k; _i++) demo_text(24, 110 + (_i - max(0, _k - 26)) * 22, _t.lines[_i]);
}
