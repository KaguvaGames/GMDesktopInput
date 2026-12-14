package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMDesktopInputBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMDesktopInput");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMDesktopInput_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__desktop_input_get_version();
    public static native double __EXT_JNI__desktop_input_last_error_code();
    public static native String __EXT_JNI__desktop_input_last_error();
    public static native double __EXT_JNI__desktop_input_is_available(double input);
    public static native double __EXT_JNI__desktop_input_get_availability(double input);
    public static native double __EXT_JNI__desktop_input_set_window_handle(double handle);
    public static native double __EXT_JNI__desktop_input_shutdown();
    public static native double __EXT_JNI__desktop_input_lid_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__desktop_input_lid_stop();
    public static native double __EXT_JNI__desktop_input_lid_is_active();
    public static native double __EXT_JNI__desktop_input_lid_get_angle();
    public static native double __EXT_JNI__desktop_input_lid_get_velocity();
    public static native double __EXT_JNI__desktop_input_trackpad_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__desktop_input_trackpad_stop();
    public static native double __EXT_JNI__desktop_input_trackpad_is_active();
    public static native double __EXT_JNI__desktop_input_trackpad_get_stage();
    public static native double __EXT_JNI__desktop_input_trackpad_get_pressure();
    public static native double __EXT_JNI__desktop_input_trackpad_get_touches(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__desktop_input_typing_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__desktop_input_typing_stop();
    public static native double __EXT_JNI__desktop_input_typing_is_active();
    public static native double __EXT_JNI__desktop_input_typing_get(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__desktop_input_typing_reset();
    public static native double __EXT_JNI__desktop_input_windows_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__desktop_input_windows_stop();
    public static native double __EXT_JNI__desktop_input_windows_is_active();
    public static native double __EXT_JNI__desktop_input_windows_get_coverage();
    public static native double __EXT_JNI__desktop_input_windows_get(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__desktop_input_windows_get_platforms(double min_width, double with_game, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__desktop_input_window_get_title(double id);
    public static native String __EXT_JNI__desktop_input_window_get_app(double id);
    public static native double __EXT_JNI__desktop_input_light_is_available(double light);
    public static native double __EXT_JNI__desktop_input_light_get(double light);
    public static native double __EXT_JNI__desktop_input_light_set(double light, double on);
    public static native double __EXT_JNI__desktop_input_lights_release();
    public static native double __EXT_JNI__desktop_input_lights_are_held();
    public static native double __EXT_JNI__desktop_input_test_mode(double input, double enable);
    public static native double __EXT_JNI__desktop_input_test_lid(double angle);
    public static native double __EXT_JNI__desktop_input_test_pressure(double stage, double pressure);
    public static native double __EXT_JNI__desktop_input_test_touch(double id, double x, double y, double down);
    public static native double __EXT_JNI__desktop_input_test_typing(double ms, double key);
    public static native double __EXT_JNI__desktop_input_test_window(double id, double x, double y, double width, double height);
    public static native double __EXT_JNI__desktop_input_test_window_order(double id, double front);
}