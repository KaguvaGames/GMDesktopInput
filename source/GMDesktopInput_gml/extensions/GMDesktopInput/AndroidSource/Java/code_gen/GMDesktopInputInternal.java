package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMDesktopInputBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMDesktopInputInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMDesktopInput_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMDesktopInput_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__desktop_input_get_version()
    {
        return __EXT_JNI__desktop_input_get_version();
    }
    public double __EXT_NATIVE__desktop_input_last_error_code()
    {
        return __EXT_JNI__desktop_input_last_error_code();
    }
    public String __EXT_NATIVE__desktop_input_last_error()
    {
        return __EXT_JNI__desktop_input_last_error();
    }
    public double __EXT_NATIVE__desktop_input_is_available(double input)
    {
        return __EXT_JNI__desktop_input_is_available(input);
    }
    public double __EXT_NATIVE__desktop_input_get_availability(double input)
    {
        return __EXT_JNI__desktop_input_get_availability(input);
    }
    public double __EXT_NATIVE__desktop_input_set_window_handle(double handle)
    {
        return __EXT_JNI__desktop_input_set_window_handle(handle);
    }
    public double __EXT_NATIVE__desktop_input_shutdown()
    {
        return __EXT_JNI__desktop_input_shutdown();
    }
    public double __EXT_NATIVE__desktop_input_lid_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__desktop_input_lid_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__desktop_input_lid_stop()
    {
        return __EXT_JNI__desktop_input_lid_stop();
    }
    public double __EXT_NATIVE__desktop_input_lid_is_active()
    {
        return __EXT_JNI__desktop_input_lid_is_active();
    }
    public double __EXT_NATIVE__desktop_input_lid_get_angle()
    {
        return __EXT_JNI__desktop_input_lid_get_angle();
    }
    public double __EXT_NATIVE__desktop_input_lid_get_velocity()
    {
        return __EXT_JNI__desktop_input_lid_get_velocity();
    }
    public double __EXT_NATIVE__desktop_input_trackpad_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__desktop_input_trackpad_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__desktop_input_trackpad_stop()
    {
        return __EXT_JNI__desktop_input_trackpad_stop();
    }
    public double __EXT_NATIVE__desktop_input_trackpad_is_active()
    {
        return __EXT_JNI__desktop_input_trackpad_is_active();
    }
    public double __EXT_NATIVE__desktop_input_trackpad_get_stage()
    {
        return __EXT_JNI__desktop_input_trackpad_get_stage();
    }
    public double __EXT_NATIVE__desktop_input_trackpad_get_pressure()
    {
        return __EXT_JNI__desktop_input_trackpad_get_pressure();
    }
    public double __EXT_NATIVE__desktop_input_trackpad_get_touches(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__desktop_input_trackpad_get_touches(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__desktop_input_typing_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__desktop_input_typing_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__desktop_input_typing_stop()
    {
        return __EXT_JNI__desktop_input_typing_stop();
    }
    public double __EXT_NATIVE__desktop_input_typing_is_active()
    {
        return __EXT_JNI__desktop_input_typing_is_active();
    }
    public double __EXT_NATIVE__desktop_input_typing_get(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__desktop_input_typing_get(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__desktop_input_typing_reset()
    {
        return __EXT_JNI__desktop_input_typing_reset();
    }
    public double __EXT_NATIVE__desktop_input_windows_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__desktop_input_windows_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__desktop_input_windows_stop()
    {
        return __EXT_JNI__desktop_input_windows_stop();
    }
    public double __EXT_NATIVE__desktop_input_windows_is_active()
    {
        return __EXT_JNI__desktop_input_windows_is_active();
    }
    public double __EXT_NATIVE__desktop_input_windows_get_coverage()
    {
        return __EXT_JNI__desktop_input_windows_get_coverage();
    }
    public double __EXT_NATIVE__desktop_input_windows_get(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__desktop_input_windows_get(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__desktop_input_windows_get_platforms(double min_width, double with_game, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__desktop_input_windows_get_platforms(min_width, with_game, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__desktop_input_window_get_title(double id)
    {
        return __EXT_JNI__desktop_input_window_get_title(id);
    }
    public String __EXT_NATIVE__desktop_input_window_get_app(double id)
    {
        return __EXT_JNI__desktop_input_window_get_app(id);
    }
    public double __EXT_NATIVE__desktop_input_light_is_available(double light)
    {
        return __EXT_JNI__desktop_input_light_is_available(light);
    }
    public double __EXT_NATIVE__desktop_input_light_get(double light)
    {
        return __EXT_JNI__desktop_input_light_get(light);
    }
    public double __EXT_NATIVE__desktop_input_light_set(double light, double on)
    {
        return __EXT_JNI__desktop_input_light_set(light, on);
    }
    public double __EXT_NATIVE__desktop_input_lights_release()
    {
        return __EXT_JNI__desktop_input_lights_release();
    }
    public double __EXT_NATIVE__desktop_input_lights_are_held()
    {
        return __EXT_JNI__desktop_input_lights_are_held();
    }
    public double __EXT_NATIVE__desktop_input_test_mode(double input, double enable)
    {
        return __EXT_JNI__desktop_input_test_mode(input, enable);
    }
    public double __EXT_NATIVE__desktop_input_test_lid(double angle)
    {
        return __EXT_JNI__desktop_input_test_lid(angle);
    }
    public double __EXT_NATIVE__desktop_input_test_pressure(double stage, double pressure)
    {
        return __EXT_JNI__desktop_input_test_pressure(stage, pressure);
    }
    public double __EXT_NATIVE__desktop_input_test_touch(double id, double x, double y, double down)
    {
        return __EXT_JNI__desktop_input_test_touch(id, x, y, down);
    }
    public double __EXT_NATIVE__desktop_input_test_typing(double ms, double key)
    {
        return __EXT_JNI__desktop_input_test_typing(ms, key);
    }
    public double __EXT_NATIVE__desktop_input_test_window(double id, double x, double y, double width, double height)
    {
        return __EXT_JNI__desktop_input_test_window(id, x, y, width, height);
    }
    public double __EXT_NATIVE__desktop_input_test_window_order(double id, double front)
    {
        return __EXT_JNI__desktop_input_test_window_order(id, front);
    }
}