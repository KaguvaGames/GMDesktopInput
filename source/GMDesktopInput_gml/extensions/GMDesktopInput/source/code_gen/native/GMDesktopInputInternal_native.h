// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class DesktopInputError : std::int32_t
    {
        Ok = 0,
        NotSupported = -1,
        NotAvailable = -2,
        PermissionNeeded = -3,
        InvalidArgument = -4,
        NoWindow = -5,
        NotStarted = -6,
        Failed = -7
    };

    enum class DesktopInput : std::int32_t
    {
        LidAngle = 0,
        TrackpadPressure = 1,
        TrackpadTouches = 2,
        TypingRhythm = 3,
        DesktopWindows = 4,
        LockLights = 5
    };

    enum class DesktopInputLight : std::int32_t
    {
        CapsLock = 0,
        NumLock = 1,
        ScrollLock = 2
    };

    enum class DesktopInputTypingType : std::int32_t
    {
        Stroke = 0,
        BurstStarted = 1,
        BurstEnded = 2
    };

    enum class DesktopInputWindowsCoverage : std::int32_t
    {
        None = 0,
        All = 1,
        OnlyX11 = 2
    };

}


namespace gm_structs
{
    struct DesktopInputLidEvent;
    struct DesktopInputPressureEvent;
    struct DesktopInputTouch;
    struct DesktopInputTyping;
    struct DesktopInputTypingEvent;
    struct DesktopInputWindow;
    struct DesktopInputPlatform;
    struct DesktopInputWindowsEvent;
    struct DesktopInputTouchList;
    struct DesktopInputWindowList;
    struct DesktopInputPlatformList;

    struct DesktopInputLidEvent
    {
        double angle;
        double previous;
        double velocity;
    };

    struct DesktopInputPressureEvent
    {
        std::int32_t stage;
        std::int32_t previous;
        double pressure;
    };

    struct DesktopInputTouch
    {
        std::int32_t id;
        double x;
        double y;
        double pressure;
    };

    struct DesktopInputTyping
    {
        std::int32_t error;
        double keys_per_second;
        double words_per_minute;
        double steadiness;
        bool in_burst;
        std::int32_t burst_count;
        double burst_ms;
        double since_last_ms;
        std::int32_t total;
    };

    struct DesktopInputTypingEvent
    {
        std::int32_t type;
        double gap_ms;
        std::int32_t count;
        double duration_ms;
        double keys_per_second;
        double steadiness;
    };

    struct DesktopInputWindow
    {
        double id;
        double x;
        double y;
        double width;
        double height;
        std::int32_t order;
        bool is_game;
    };

    struct DesktopInputPlatform
    {
        double window;
        double x;
        double y;
        double width;
    };

    struct DesktopInputWindowsEvent
    {
        std::int32_t version;
        std::vector<double> added;
        std::vector<double> removed;
        std::vector<double> moved;
        bool order_changed;
    };

    struct DesktopInputTouchList
    {
        std::int32_t error;
        std::int32_t count;
        std::vector<gm_structs::DesktopInputTouch> touches;
    };

    struct DesktopInputWindowList
    {
        std::int32_t error;
        std::int32_t version;
        double desktop_x;
        double desktop_y;
        double desktop_width;
        double desktop_height;
        std::int32_t count;
        std::vector<gm_structs::DesktopInputWindow> windows;
    };

    struct DesktopInputPlatformList
    {
        std::int32_t error;
        std::int32_t version;
        std::int32_t count;
        std::vector<gm_structs::DesktopInputPlatform> platforms;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::DesktopInputLidEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputLidEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.angle);
        gm::wire::codec::writeValue(_buf, obj.previous);
        gm::wire::codec::writeValue(_buf, obj.velocity);
    }

    template<>
    inline gm_structs::DesktopInputLidEvent readValue<gm_structs::DesktopInputLidEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputLidEvent obj;
        obj.angle = gm::wire::codec::readValue<double>(_buf);
        obj.previous = gm::wire::codec::readValue<double>(_buf);
        obj.velocity = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputPressureEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputPressureEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.stage);
        gm::wire::codec::writeValue(_buf, obj.previous);
        gm::wire::codec::writeValue(_buf, obj.pressure);
    }

    template<>
    inline gm_structs::DesktopInputPressureEvent readValue<gm_structs::DesktopInputPressureEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputPressureEvent obj;
        obj.stage = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.previous = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.pressure = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputTouch>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputTouch& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.id);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.pressure);
    }

    template<>
    inline gm_structs::DesktopInputTouch readValue<gm_structs::DesktopInputTouch>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputTouch obj;
        obj.id = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.pressure = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputTyping>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputTyping& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.keys_per_second);
        gm::wire::codec::writeValue(_buf, obj.words_per_minute);
        gm::wire::codec::writeValue(_buf, obj.steadiness);
        gm::wire::codec::writeValue(_buf, obj.in_burst);
        gm::wire::codec::writeValue(_buf, obj.burst_count);
        gm::wire::codec::writeValue(_buf, obj.burst_ms);
        gm::wire::codec::writeValue(_buf, obj.since_last_ms);
        gm::wire::codec::writeValue(_buf, obj.total);
    }

    template<>
    inline gm_structs::DesktopInputTyping readValue<gm_structs::DesktopInputTyping>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputTyping obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.keys_per_second = gm::wire::codec::readValue<double>(_buf);
        obj.words_per_minute = gm::wire::codec::readValue<double>(_buf);
        obj.steadiness = gm::wire::codec::readValue<double>(_buf);
        obj.in_burst = gm::wire::codec::readValue<bool>(_buf);
        obj.burst_count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.burst_ms = gm::wire::codec::readValue<double>(_buf);
        obj.since_last_ms = gm::wire::codec::readValue<double>(_buf);
        obj.total = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputTypingEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputTypingEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.gap_ms);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.duration_ms);
        gm::wire::codec::writeValue(_buf, obj.keys_per_second);
        gm::wire::codec::writeValue(_buf, obj.steadiness);
    }

    template<>
    inline gm_structs::DesktopInputTypingEvent readValue<gm_structs::DesktopInputTypingEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputTypingEvent obj;
        obj.type = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.gap_ms = gm::wire::codec::readValue<double>(_buf);
        obj.count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.duration_ms = gm::wire::codec::readValue<double>(_buf);
        obj.keys_per_second = gm::wire::codec::readValue<double>(_buf);
        obj.steadiness = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputWindow>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputWindow& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.id);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.order);
        gm::wire::codec::writeValue(_buf, obj.is_game);
    }

    template<>
    inline gm_structs::DesktopInputWindow readValue<gm_structs::DesktopInputWindow>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputWindow obj;
        obj.id = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.order = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.is_game = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputPlatform>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputPlatform& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.window);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.width);
    }

    template<>
    inline gm_structs::DesktopInputPlatform readValue<gm_structs::DesktopInputPlatform>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputPlatform obj;
        obj.window = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.width = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputWindowsEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputWindowsEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.version);
        gm::wire::codec::writeValue(_buf, obj.added);
        gm::wire::codec::writeValue(_buf, obj.removed);
        gm::wire::codec::writeValue(_buf, obj.moved);
        gm::wire::codec::writeValue(_buf, obj.order_changed);
    }

    template<>
    inline gm_structs::DesktopInputWindowsEvent readValue<gm_structs::DesktopInputWindowsEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputWindowsEvent obj;
        obj.version = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.added = gm::wire::codec::readVector<double>(_buf);
        obj.removed = gm::wire::codec::readVector<double>(_buf);
        obj.moved = gm::wire::codec::readVector<double>(_buf);
        obj.order_changed = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputTouchList>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputTouchList& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.touches);
    }

    template<>
    inline gm_structs::DesktopInputTouchList readValue<gm_structs::DesktopInputTouchList>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputTouchList obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.touches = gm::wire::codec::readVector<gm_structs::DesktopInputTouch>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputWindowList>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputWindowList& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.version);
        gm::wire::codec::writeValue(_buf, obj.desktop_x);
        gm::wire::codec::writeValue(_buf, obj.desktop_y);
        gm::wire::codec::writeValue(_buf, obj.desktop_width);
        gm::wire::codec::writeValue(_buf, obj.desktop_height);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.windows);
    }

    template<>
    inline gm_structs::DesktopInputWindowList readValue<gm_structs::DesktopInputWindowList>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputWindowList obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.version = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.desktop_x = gm::wire::codec::readValue<double>(_buf);
        obj.desktop_y = gm::wire::codec::readValue<double>(_buf);
        obj.desktop_width = gm::wire::codec::readValue<double>(_buf);
        obj.desktop_height = gm::wire::codec::readValue<double>(_buf);
        obj.count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.windows = gm::wire::codec::readVector<gm_structs::DesktopInputWindow>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DesktopInputPlatformList>(gm::byteio::IByteWriter& _buf, const gm_structs::DesktopInputPlatformList& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.version);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.platforms);
    }

    template<>
    inline gm_structs::DesktopInputPlatformList readValue<gm_structs::DesktopInputPlatformList>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DesktopInputPlatformList obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.version = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.platforms = gm::wire::codec::readVector<gm_structs::DesktopInputPlatform>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::DesktopInputLidEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputPressureEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputTouch>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputTyping>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputTypingEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputWindow>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputPlatform>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputWindowsEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputTouchList>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputWindowList>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::DesktopInputPlatformList>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

}

std::string desktop_input_get_version();
std::int32_t desktop_input_last_error_code();
std::string desktop_input_last_error();
bool desktop_input_is_available(std::int32_t input);
std::int32_t desktop_input_get_availability(std::int32_t input);
std::int32_t desktop_input_set_window_handle(double handle);
void desktop_input_shutdown();
std::int32_t desktop_input_lid_start(double min_change, const gm::wire::GMFunction& callback);
std::int32_t desktop_input_lid_stop();
bool desktop_input_lid_is_active();
double desktop_input_lid_get_angle();
double desktop_input_lid_get_velocity();
std::int32_t desktop_input_trackpad_start(const gm::wire::GMFunction& callback);
std::int32_t desktop_input_trackpad_stop();
bool desktop_input_trackpad_is_active();
std::int32_t desktop_input_trackpad_get_stage();
double desktop_input_trackpad_get_pressure();
gm_structs::DesktopInputTouchList desktop_input_trackpad_get_touches();
std::int32_t desktop_input_typing_start(double pause_ms, const gm::wire::GMFunction& callback);
std::int32_t desktop_input_typing_stop();
bool desktop_input_typing_is_active();
gm_structs::DesktopInputTyping desktop_input_typing_get();
std::int32_t desktop_input_typing_reset();
std::int32_t desktop_input_windows_start(double rate, const gm::wire::GMFunction& callback);
std::int32_t desktop_input_windows_stop();
bool desktop_input_windows_is_active();
std::int32_t desktop_input_windows_get_coverage();
gm_structs::DesktopInputWindowList desktop_input_windows_get();
gm_structs::DesktopInputPlatformList desktop_input_windows_get_platforms(double min_width, bool with_game);
std::string desktop_input_window_get_title(double id);
std::string desktop_input_window_get_app(double id);
bool desktop_input_light_is_available(std::int32_t light);
bool desktop_input_light_get(std::int32_t light);
std::int32_t desktop_input_light_set(std::int32_t light, bool on);
std::int32_t desktop_input_lights_release();
bool desktop_input_lights_are_held();
std::int32_t desktop_input_test_mode(std::int32_t input, bool enable);
std::int32_t desktop_input_test_lid(double angle);
std::int32_t desktop_input_test_pressure(std::int32_t stage, double pressure);
std::int32_t desktop_input_test_touch(std::int32_t id, double x, double y, bool down);
std::int32_t desktop_input_test_typing(double ms, bool key);
std::int32_t desktop_input_test_window(double id, double x, double y, double width, double height);
std::int32_t desktop_input_test_window_order(double id, bool front);
