// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMDesktopInput_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT char* __EXT_NATIVE__desktop_input_get_version();
GMEXPORT double __EXT_NATIVE__desktop_input_last_error_code();
GMEXPORT char* __EXT_NATIVE__desktop_input_last_error();
GMEXPORT double __EXT_NATIVE__desktop_input_is_available(double input);
GMEXPORT double __EXT_NATIVE__desktop_input_get_availability(double input);
GMEXPORT double __EXT_NATIVE__desktop_input_set_window_handle(double handle);
GMEXPORT double __EXT_NATIVE__desktop_input_shutdown();
GMEXPORT double __EXT_NATIVE__desktop_input_lid_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__desktop_input_lid_stop();
GMEXPORT double __EXT_NATIVE__desktop_input_lid_is_active();
GMEXPORT double __EXT_NATIVE__desktop_input_lid_get_angle();
GMEXPORT double __EXT_NATIVE__desktop_input_lid_get_velocity();
GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_stop();
GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_is_active();
GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_get_stage();
GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_get_pressure();
GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_get_touches(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__desktop_input_typing_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__desktop_input_typing_stop();
GMEXPORT double __EXT_NATIVE__desktop_input_typing_is_active();
GMEXPORT double __EXT_NATIVE__desktop_input_typing_get(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__desktop_input_typing_reset();
GMEXPORT double __EXT_NATIVE__desktop_input_windows_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__desktop_input_windows_stop();
GMEXPORT double __EXT_NATIVE__desktop_input_windows_is_active();
GMEXPORT double __EXT_NATIVE__desktop_input_windows_get_coverage();
GMEXPORT double __EXT_NATIVE__desktop_input_windows_get(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__desktop_input_windows_get_platforms(double min_width, double with_game, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__desktop_input_window_get_title(double id);
GMEXPORT char* __EXT_NATIVE__desktop_input_window_get_app(double id);
GMEXPORT double __EXT_NATIVE__desktop_input_light_is_available(double light);
GMEXPORT double __EXT_NATIVE__desktop_input_light_get(double light);
GMEXPORT double __EXT_NATIVE__desktop_input_light_set(double light, double on);
GMEXPORT double __EXT_NATIVE__desktop_input_lights_release();
GMEXPORT double __EXT_NATIVE__desktop_input_lights_are_held();
GMEXPORT double __EXT_NATIVE__desktop_input_test_mode(double input, double enable);
GMEXPORT double __EXT_NATIVE__desktop_input_test_lid(double angle);
GMEXPORT double __EXT_NATIVE__desktop_input_test_pressure(double stage, double pressure);
GMEXPORT double __EXT_NATIVE__desktop_input_test_touch(double id, double x, double y, double down);
GMEXPORT double __EXT_NATIVE__desktop_input_test_typing(double ms, double key);
GMEXPORT double __EXT_NATIVE__desktop_input_test_window(double id, double x, double y, double width, double height);
GMEXPORT double __EXT_NATIVE__desktop_input_test_window_order(double id, double front);

