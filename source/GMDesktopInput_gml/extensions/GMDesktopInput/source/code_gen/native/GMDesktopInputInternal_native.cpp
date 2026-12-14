// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMDesktopInputInternal_native.h"
#include "GMDesktopInputInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMDesktopInput_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

GMEXPORT char* __EXT_NATIVE__desktop_input_get_version()
{
    static std::string __result;
    __result = desktop_input_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__desktop_input_last_error_code()
{
    auto&& __result = desktop_input_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__desktop_input_last_error()
{
    static std::string __result;
    __result = desktop_input_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__desktop_input_is_available(double input)
{
    auto&& __result = desktop_input_is_available(static_cast<std::int32_t>(input));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_get_availability(double input)
{
    auto&& __result = desktop_input_get_availability(static_cast<std::int32_t>(input));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_set_window_handle(double handle)
{
    auto&& __result = desktop_input_set_window_handle(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_shutdown()
{
    desktop_input_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__desktop_input_lid_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: min_change, type: Float64
    double min_change = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = desktop_input_lid_start(min_change, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_lid_stop()
{
    auto&& __result = desktop_input_lid_stop();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_lid_is_active()
{
    auto&& __result = desktop_input_lid_is_active();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_lid_get_angle()
{
    auto&& __result = desktop_input_lid_get_angle();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_lid_get_velocity()
{
    auto&& __result = desktop_input_lid_get_velocity();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = desktop_input_trackpad_start(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_stop()
{
    auto&& __result = desktop_input_trackpad_stop();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_is_active()
{
    auto&& __result = desktop_input_trackpad_is_active();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_get_stage()
{
    auto&& __result = desktop_input_trackpad_get_stage();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_get_pressure()
{
    auto&& __result = desktop_input_trackpad_get_pressure();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_trackpad_get_touches(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = desktop_input_trackpad_get_touches();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DesktopInputTouchList
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__desktop_input_typing_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: pause_ms, type: Float64
    double pause_ms = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = desktop_input_typing_start(pause_ms, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_typing_stop()
{
    auto&& __result = desktop_input_typing_stop();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_typing_is_active()
{
    auto&& __result = desktop_input_typing_is_active();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_typing_get(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = desktop_input_typing_get();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DesktopInputTyping
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__desktop_input_typing_reset()
{
    auto&& __result = desktop_input_typing_reset();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_windows_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: rate, type: Float64
    double rate = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = desktop_input_windows_start(rate, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_windows_stop()
{
    auto&& __result = desktop_input_windows_stop();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_windows_is_active()
{
    auto&& __result = desktop_input_windows_is_active();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_windows_get_coverage()
{
    auto&& __result = desktop_input_windows_get_coverage();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_windows_get(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = desktop_input_windows_get();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DesktopInputWindowList
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__desktop_input_windows_get_platforms(double min_width, double with_game, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = desktop_input_windows_get_platforms(static_cast<double>(min_width), static_cast<bool>(with_game));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DesktopInputPlatformList
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__desktop_input_window_get_title(double id)
{
    static std::string __result;
    __result = desktop_input_window_get_title(static_cast<double>(id));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__desktop_input_window_get_app(double id)
{
    static std::string __result;
    __result = desktop_input_window_get_app(static_cast<double>(id));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__desktop_input_light_is_available(double light)
{
    auto&& __result = desktop_input_light_is_available(static_cast<std::int32_t>(light));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_light_get(double light)
{
    auto&& __result = desktop_input_light_get(static_cast<std::int32_t>(light));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_light_set(double light, double on)
{
    auto&& __result = desktop_input_light_set(static_cast<std::int32_t>(light), static_cast<bool>(on));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_lights_release()
{
    auto&& __result = desktop_input_lights_release();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_lights_are_held()
{
    auto&& __result = desktop_input_lights_are_held();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_test_mode(double input, double enable)
{
    auto&& __result = desktop_input_test_mode(static_cast<std::int32_t>(input), static_cast<bool>(enable));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_test_lid(double angle)
{
    auto&& __result = desktop_input_test_lid(static_cast<double>(angle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_test_pressure(double stage, double pressure)
{
    auto&& __result = desktop_input_test_pressure(static_cast<std::int32_t>(stage), static_cast<double>(pressure));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_test_touch(double id, double x, double y, double down)
{
    auto&& __result = desktop_input_test_touch(static_cast<std::int32_t>(id), static_cast<double>(x), static_cast<double>(y), static_cast<bool>(down));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_test_typing(double ms, double key)
{
    auto&& __result = desktop_input_test_typing(static_cast<double>(ms), static_cast<bool>(key));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_test_window(double id, double x, double y, double width, double height)
{
    auto&& __result = desktop_input_test_window(static_cast<double>(id), static_cast<double>(x), static_cast<double>(y), static_cast<double>(width), static_cast<double>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__desktop_input_test_window_order(double id, double front)
{
    auto&& __result = desktop_input_test_window_order(static_cast<double>(id), static_cast<bool>(front));
    return static_cast<double>(__result);
}

