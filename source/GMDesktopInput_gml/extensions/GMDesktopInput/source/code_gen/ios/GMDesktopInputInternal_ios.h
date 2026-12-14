// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMDesktopInputInternal : NSObject
- (char*)__EXT_NATIVE__desktop_input_get_version;
- (double)__EXT_NATIVE__desktop_input_last_error_code;
- (char*)__EXT_NATIVE__desktop_input_last_error;
- (double)__EXT_NATIVE__desktop_input_is_available:(double)input;
- (double)__EXT_NATIVE__desktop_input_get_availability:(double)input;
- (double)__EXT_NATIVE__desktop_input_set_window_handle:(double)handle;
- (double)__EXT_NATIVE__desktop_input_shutdown;
- (double)__EXT_NATIVE__desktop_input_lid_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__desktop_input_lid_stop;
- (double)__EXT_NATIVE__desktop_input_lid_is_active;
- (double)__EXT_NATIVE__desktop_input_lid_get_angle;
- (double)__EXT_NATIVE__desktop_input_lid_get_velocity;
- (double)__EXT_NATIVE__desktop_input_trackpad_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__desktop_input_trackpad_stop;
- (double)__EXT_NATIVE__desktop_input_trackpad_is_active;
- (double)__EXT_NATIVE__desktop_input_trackpad_get_stage;
- (double)__EXT_NATIVE__desktop_input_trackpad_get_pressure;
- (double)__EXT_NATIVE__desktop_input_trackpad_get_touches:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__desktop_input_typing_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__desktop_input_typing_stop;
- (double)__EXT_NATIVE__desktop_input_typing_is_active;
- (double)__EXT_NATIVE__desktop_input_typing_get:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__desktop_input_typing_reset;
- (double)__EXT_NATIVE__desktop_input_windows_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__desktop_input_windows_stop;
- (double)__EXT_NATIVE__desktop_input_windows_is_active;
- (double)__EXT_NATIVE__desktop_input_windows_get_coverage;
- (double)__EXT_NATIVE__desktop_input_windows_get:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__desktop_input_windows_get_platforms:(double)min_width arg1:(double)with_game arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__desktop_input_window_get_title:(double)id;
- (char*)__EXT_NATIVE__desktop_input_window_get_app:(double)id;
- (double)__EXT_NATIVE__desktop_input_light_is_available:(double)light;
- (double)__EXT_NATIVE__desktop_input_light_get:(double)light;
- (double)__EXT_NATIVE__desktop_input_light_set:(double)light arg1:(double)on;
- (double)__EXT_NATIVE__desktop_input_lights_release;
- (double)__EXT_NATIVE__desktop_input_lights_are_held;
- (double)__EXT_NATIVE__desktop_input_test_mode:(double)input arg1:(double)enable;
- (double)__EXT_NATIVE__desktop_input_test_lid:(double)angle;
- (double)__EXT_NATIVE__desktop_input_test_pressure:(double)stage arg1:(double)pressure;
- (double)__EXT_NATIVE__desktop_input_test_touch:(double)id arg1:(double)x arg2:(double)y arg3:(double)down;
- (double)__EXT_NATIVE__desktop_input_test_typing:(double)ms arg1:(double)key;
- (double)__EXT_NATIVE__desktop_input_test_window:(double)id arg1:(double)x arg2:(double)y arg3:(double)width arg4:(double)height;
- (double)__EXT_NATIVE__desktop_input_test_window_order:(double)id arg1:(double)front;
- (double)__EXT_NATIVE__GMDesktopInput_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end

