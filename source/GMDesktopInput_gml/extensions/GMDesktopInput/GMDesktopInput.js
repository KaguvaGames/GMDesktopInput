// Made by tools/web/make_web.py: in a browser every function of GMDesktopInput answers NotSupported.
var GMDesktopInput_web = {
    text: "",
    no: function() { this.text = "a browser does not give this to a page"; return -1; },
    // a struct whose first field is the error, with everything else 0 and empty
    nothing: function(buffer, size) {
        var view = new DataView(GMDesktopInput_web.bytes(buffer), 0);
        for (var i = 0; i < size && i < view.byteLength; i++) view.setUint8(i, 0);
        view.setInt32(0, this.no(), true);
        return 0;
    },
    bytes: function(buffer) { return buffer instanceof ArrayBuffer ? buffer : buffer.buffer; }
};
function __EXT_NATIVE__GMDesktopInput_invocation_handler(a, b) { return 0; }
function __EXT_NATIVE__desktop_input_get_version() { return 'GMDesktopInput 1.0.0 (browser)'; }
function __EXT_NATIVE__desktop_input_last_error_code() { return GMDesktopInput_web.text === "" ? 0 : -1; }
function __EXT_NATIVE__desktop_input_last_error() { return GMDesktopInput_web.text; }
function __EXT_NATIVE__desktop_input_is_available(a) { GMDesktopInput_web.no(); return 0; }
function __EXT_NATIVE__desktop_input_get_availability(a) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_set_window_handle(a) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_shutdown() { return 0; }
function __EXT_NATIVE__desktop_input_lid_start(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_lid_stop() { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_lid_is_active() { return 0; }
function __EXT_NATIVE__desktop_input_lid_get_angle() { return -1; }
function __EXT_NATIVE__desktop_input_lid_get_velocity() { return 0; }
function __EXT_NATIVE__desktop_input_trackpad_start(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_trackpad_stop() { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_trackpad_is_active() { return 0; }
function __EXT_NATIVE__desktop_input_trackpad_get_stage() { return 0; }
function __EXT_NATIVE__desktop_input_trackpad_get_pressure() { return 0; }
function __EXT_NATIVE__desktop_input_trackpad_get_touches(a, b) { return GMDesktopInput_web.nothing(a, b); }
function __EXT_NATIVE__desktop_input_typing_start(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_typing_stop() { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_typing_is_active() { return 0; }
function __EXT_NATIVE__desktop_input_typing_get(a, b) { return GMDesktopInput_web.nothing(a, b); }
function __EXT_NATIVE__desktop_input_typing_reset() { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_windows_start(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_windows_stop() { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_windows_is_active() { return 0; }
function __EXT_NATIVE__desktop_input_windows_get_coverage() { return 0; }
function __EXT_NATIVE__desktop_input_windows_get(a, b) { return GMDesktopInput_web.nothing(a, b); }
function __EXT_NATIVE__desktop_input_windows_get_platforms(a, b, c, d) { return GMDesktopInput_web.nothing(c, d); }
function __EXT_NATIVE__desktop_input_window_get_title(a) { GMDesktopInput_web.no(); return ''; }
function __EXT_NATIVE__desktop_input_window_get_app(a) { GMDesktopInput_web.no(); return ''; }
function __EXT_NATIVE__desktop_input_light_is_available(a) { GMDesktopInput_web.no(); return 0; }
function __EXT_NATIVE__desktop_input_light_get(a) { return 0; }
function __EXT_NATIVE__desktop_input_light_set(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_lights_release() { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_lights_are_held() { return 0; }
function __EXT_NATIVE__desktop_input_test_mode(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_test_lid(a) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_test_pressure(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_test_touch(a, b, c, d) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_test_typing(a, b) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_test_window(a, b, c, d, e) { return GMDesktopInput_web.no(); }
function __EXT_NATIVE__desktop_input_test_window_order(a, b) { return GMDesktopInput_web.no(); }
