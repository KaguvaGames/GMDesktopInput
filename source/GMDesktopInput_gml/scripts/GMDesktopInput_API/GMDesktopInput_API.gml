// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum DesktopInputError
{
    Ok = 0,
    NotSupported = -1,
    NotAvailable = -2,
    PermissionNeeded = -3,
    InvalidArgument = -4,
    NoWindow = -5,
    NotStarted = -6,
    Failed = -7
}

enum DesktopInput
{
    LidAngle = 0,
    TrackpadPressure = 1,
    TrackpadTouches = 2,
    TypingRhythm = 3,
    DesktopWindows = 4,
    LockLights = 5
}

enum DesktopInputLight
{
    CapsLock = 0,
    NumLock = 1,
    ScrollLock = 2
}

enum DesktopInputTypingType
{
    Stroke = 0,
    BurstStarted = 1,
    BurstEnded = 2
}

enum DesktopInputWindowsCoverage
{
    None = 0,
    All = 1,
    OnlyX11 = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.DesktopInputLidEvent}
 */
function DesktopInputLidEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3491654310;

    self.angle = undefined;
    self.previous = undefined;
    self.velocity = undefined;

}

/**
 * @returns {Struct.DesktopInputPressureEvent}
 */
function DesktopInputPressureEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2811876130;

    self.stage = undefined;
    self.previous = undefined;
    self.pressure = undefined;

}

/**
 * @returns {Struct.DesktopInputTouch}
 */
function DesktopInputTouch() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3463802868;

    self.id = undefined;
    self.x = undefined;
    self.y = undefined;
    self.pressure = undefined;

}

/**
 * @returns {Struct.DesktopInputTyping}
 */
function DesktopInputTyping() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1794149514;

    self.error = undefined;
    self.keys_per_second = undefined;
    self.words_per_minute = undefined;
    self.steadiness = undefined;
    self.in_burst = undefined;
    self.burst_count = undefined;
    self.burst_ms = undefined;
    self.since_last_ms = undefined;
    self.total = undefined;

}

/**
 * @returns {Struct.DesktopInputTypingEvent}
 */
function DesktopInputTypingEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 577689926;

    self.type = undefined;
    self.gap_ms = undefined;
    self.count = undefined;
    self.duration_ms = undefined;
    self.keys_per_second = undefined;
    self.steadiness = undefined;

}

/**
 * @returns {Struct.DesktopInputWindow}
 */
function DesktopInputWindow() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2684245297;

    self.id = undefined;
    self.x = undefined;
    self.y = undefined;
    self.width = undefined;
    self.height = undefined;
    self.order = undefined;
    self.is_game = undefined;

}

/**
 * @returns {Struct.DesktopInputPlatform}
 */
function DesktopInputPlatform() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2362846966;

    self.window = undefined;
    self.x = undefined;
    self.y = undefined;
    self.width = undefined;

}

/**
 * @returns {Struct.DesktopInputWindowsEvent}
 */
function DesktopInputWindowsEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2783011474;

    self.version = undefined;
    self.added = undefined;
    self.removed = undefined;
    self.moved = undefined;
    self.order_changed = undefined;

}

/**
 * @returns {Struct.DesktopInputTouchList}
 */
function DesktopInputTouchList() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2515753724;

    self.error = undefined;
    self.count = undefined;
    self.touches = undefined;

}

/**
 * @returns {Struct.DesktopInputWindowList}
 */
function DesktopInputWindowList() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2702765437;

    self.error = undefined;
    self.version = undefined;
    self.desktop_x = undefined;
    self.desktop_y = undefined;
    self.desktop_width = undefined;
    self.desktop_height = undefined;
    self.count = undefined;
    self.windows = undefined;

}

/**
 * @returns {Struct.DesktopInputPlatformList}
 */
function DesktopInputPlatformList() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 466099042;

    self.error = undefined;
    self.version = undefined;
    self.count = undefined;
    self.platforms = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __DesktopInputLidEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputLidEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputLidEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: angle, type: Float64
        if (!is_numeric(self.angle)) show_error($"{_where} :: self.angle expected number", true);
        buffer_write(_buffer, buffer_f64, self.angle);

        // field: previous, type: Float64
        if (!is_numeric(self.previous)) show_error($"{_where} :: self.previous expected number", true);
        buffer_write(_buffer, buffer_f64, self.previous);

        // field: velocity, type: Float64
        if (!is_numeric(self.velocity)) show_error($"{_where} :: self.velocity expected number", true);
        buffer_write(_buffer, buffer_f64, self.velocity);

    }
}

/**
 * @func __DesktopInputLidEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputLidEvent}
 * @ignore
 */
function __DesktopInputLidEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputLidEvent();
    with (_inst)
    {
        // field: angle, type: Float64
        self.angle = buffer_read(_buffer, buffer_f64);

        // field: previous, type: Float64
        self.previous = buffer_read(_buffer, buffer_f64);

        // field: velocity, type: Float64
        self.velocity = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __DesktopInputPressureEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputPressureEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputPressureEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: stage, type: Int32
        if (!is_numeric(self.stage)) show_error($"{_where} :: self.stage expected number", true);
        buffer_write(_buffer, buffer_s32, self.stage);

        // field: previous, type: Int32
        if (!is_numeric(self.previous)) show_error($"{_where} :: self.previous expected number", true);
        buffer_write(_buffer, buffer_s32, self.previous);

        // field: pressure, type: Float64
        if (!is_numeric(self.pressure)) show_error($"{_where} :: self.pressure expected number", true);
        buffer_write(_buffer, buffer_f64, self.pressure);

    }
}

/**
 * @func __DesktopInputPressureEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputPressureEvent}
 * @ignore
 */
function __DesktopInputPressureEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputPressureEvent();
    with (_inst)
    {
        // field: stage, type: Int32
        self.stage = buffer_read(_buffer, buffer_s32);

        // field: previous, type: Int32
        self.previous = buffer_read(_buffer, buffer_s32);

        // field: pressure, type: Float64
        self.pressure = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __DesktopInputTouch_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputTouch} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputTouch_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: id, type: Int32
        if (!is_numeric(self.id)) show_error($"{_where} :: self.id expected number", true);
        buffer_write(_buffer, buffer_s32, self.id);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: pressure, type: Float64
        if (!is_numeric(self.pressure)) show_error($"{_where} :: self.pressure expected number", true);
        buffer_write(_buffer, buffer_f64, self.pressure);

    }
}

/**
 * @func __DesktopInputTouch_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputTouch}
 * @ignore
 */
function __DesktopInputTouch_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputTouch();
    with (_inst)
    {
        // field: id, type: Int32
        self.id = buffer_read(_buffer, buffer_s32);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: pressure, type: Float64
        self.pressure = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __DesktopInputTyping_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputTyping} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputTyping_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: keys_per_second, type: Float64
        if (!is_numeric(self.keys_per_second)) show_error($"{_where} :: self.keys_per_second expected number", true);
        buffer_write(_buffer, buffer_f64, self.keys_per_second);

        // field: words_per_minute, type: Float64
        if (!is_numeric(self.words_per_minute)) show_error($"{_where} :: self.words_per_minute expected number", true);
        buffer_write(_buffer, buffer_f64, self.words_per_minute);

        // field: steadiness, type: Float64
        if (!is_numeric(self.steadiness)) show_error($"{_where} :: self.steadiness expected number", true);
        buffer_write(_buffer, buffer_f64, self.steadiness);

        // field: in_burst, type: Bool
        if (!is_bool(self.in_burst)) show_error($"{_where} :: self.in_burst expected bool", true);
        buffer_write(_buffer, buffer_bool, self.in_burst);

        // field: burst_count, type: Int32
        if (!is_numeric(self.burst_count)) show_error($"{_where} :: self.burst_count expected number", true);
        buffer_write(_buffer, buffer_s32, self.burst_count);

        // field: burst_ms, type: Float64
        if (!is_numeric(self.burst_ms)) show_error($"{_where} :: self.burst_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.burst_ms);

        // field: since_last_ms, type: Float64
        if (!is_numeric(self.since_last_ms)) show_error($"{_where} :: self.since_last_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.since_last_ms);

        // field: total, type: Int32
        if (!is_numeric(self.total)) show_error($"{_where} :: self.total expected number", true);
        buffer_write(_buffer, buffer_s32, self.total);

    }
}

/**
 * @func __DesktopInputTyping_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputTyping}
 * @ignore
 */
function __DesktopInputTyping_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputTyping();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: keys_per_second, type: Float64
        self.keys_per_second = buffer_read(_buffer, buffer_f64);

        // field: words_per_minute, type: Float64
        self.words_per_minute = buffer_read(_buffer, buffer_f64);

        // field: steadiness, type: Float64
        self.steadiness = buffer_read(_buffer, buffer_f64);

        // field: in_burst, type: Bool
        self.in_burst = bool(buffer_read(_buffer, buffer_bool));

        // field: burst_count, type: Int32
        self.burst_count = buffer_read(_buffer, buffer_s32);

        // field: burst_ms, type: Float64
        self.burst_ms = buffer_read(_buffer, buffer_f64);

        // field: since_last_ms, type: Float64
        self.since_last_ms = buffer_read(_buffer, buffer_f64);

        // field: total, type: Int32
        self.total = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __DesktopInputTypingEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputTypingEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputTypingEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: Int32
        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: gap_ms, type: Float64
        if (!is_numeric(self.gap_ms)) show_error($"{_where} :: self.gap_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.gap_ms);

        // field: count, type: Int32
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_s32, self.count);

        // field: duration_ms, type: Float64
        if (!is_numeric(self.duration_ms)) show_error($"{_where} :: self.duration_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.duration_ms);

        // field: keys_per_second, type: Float64
        if (!is_numeric(self.keys_per_second)) show_error($"{_where} :: self.keys_per_second expected number", true);
        buffer_write(_buffer, buffer_f64, self.keys_per_second);

        // field: steadiness, type: Float64
        if (!is_numeric(self.steadiness)) show_error($"{_where} :: self.steadiness expected number", true);
        buffer_write(_buffer, buffer_f64, self.steadiness);

    }
}

/**
 * @func __DesktopInputTypingEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputTypingEvent}
 * @ignore
 */
function __DesktopInputTypingEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputTypingEvent();
    with (_inst)
    {
        // field: type, type: Int32
        self.type = buffer_read(_buffer, buffer_s32);

        // field: gap_ms, type: Float64
        self.gap_ms = buffer_read(_buffer, buffer_f64);

        // field: count, type: Int32
        self.count = buffer_read(_buffer, buffer_s32);

        // field: duration_ms, type: Float64
        self.duration_ms = buffer_read(_buffer, buffer_f64);

        // field: keys_per_second, type: Float64
        self.keys_per_second = buffer_read(_buffer, buffer_f64);

        // field: steadiness, type: Float64
        self.steadiness = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __DesktopInputWindow_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputWindow} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputWindow_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: id, type: Float64
        if (!is_numeric(self.id)) show_error($"{_where} :: self.id expected number", true);
        buffer_write(_buffer, buffer_f64, self.id);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: order, type: Int32
        if (!is_numeric(self.order)) show_error($"{_where} :: self.order expected number", true);
        buffer_write(_buffer, buffer_s32, self.order);

        // field: is_game, type: Bool
        if (!is_bool(self.is_game)) show_error($"{_where} :: self.is_game expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_game);

    }
}

/**
 * @func __DesktopInputWindow_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputWindow}
 * @ignore
 */
function __DesktopInputWindow_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputWindow();
    with (_inst)
    {
        // field: id, type: Float64
        self.id = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: order, type: Int32
        self.order = buffer_read(_buffer, buffer_s32);

        // field: is_game, type: Bool
        self.is_game = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __DesktopInputPlatform_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputPlatform} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputPlatform_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: window, type: Float64
        if (!is_numeric(self.window)) show_error($"{_where} :: self.window expected number", true);
        buffer_write(_buffer, buffer_f64, self.window);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

    }
}

/**
 * @func __DesktopInputPlatform_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputPlatform}
 * @ignore
 */
function __DesktopInputPlatform_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputPlatform();
    with (_inst)
    {
        // field: window, type: Float64
        self.window = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __DesktopInputWindowsEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputWindowsEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputWindowsEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: version, type: Int32
        if (!is_numeric(self.version)) show_error($"{_where} :: self.version expected number", true);
        buffer_write(_buffer, buffer_s32, self.version);

        // field: added, type: Float64[]
        if (!is_array(self.added)) show_error($"{_where} :: self.added expected array", true);
        var __length__ = array_length(self.added);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.added[_i])) show_error($"{_where} :: self.added[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.added[_i]);
        }

        // field: removed, type: Float64[]
        if (!is_array(self.removed)) show_error($"{_where} :: self.removed expected array", true);
        var __length__ = array_length(self.removed);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.removed[_i])) show_error($"{_where} :: self.removed[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.removed[_i]);
        }

        // field: moved, type: Float64[]
        if (!is_array(self.moved)) show_error($"{_where} :: self.moved expected array", true);
        var __length__ = array_length(self.moved);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.moved[_i])) show_error($"{_where} :: self.moved[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.moved[_i]);
        }

        // field: order_changed, type: Bool
        if (!is_bool(self.order_changed)) show_error($"{_where} :: self.order_changed expected bool", true);
        buffer_write(_buffer, buffer_bool, self.order_changed);

    }
}

/**
 * @func __DesktopInputWindowsEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputWindowsEvent}
 * @ignore
 */
function __DesktopInputWindowsEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputWindowsEvent();
    with (_inst)
    {
        // field: version, type: Int32
        self.version = buffer_read(_buffer, buffer_s32);

        // field: added, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.added = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.added[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: removed, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.removed = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.removed[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: moved, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.moved = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.moved[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: order_changed, type: Bool
        self.order_changed = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __DesktopInputTouchList_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputTouchList} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputTouchList_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: count, type: Int32
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_s32, self.count);

        // field: touches, type: struct DesktopInputTouch[]
        if (!is_array(self.touches)) show_error($"{_where} :: self.touches expected array", true);
        var __length__ = array_length(self.touches);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.touches[_i].__uid != 3463802868) show_error($"{_where} :: self.touches[_i] expected DesktopInputTouch", true);
            __DesktopInputTouch_encode(self.touches[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __DesktopInputTouchList_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputTouchList}
 * @ignore
 */
function __DesktopInputTouchList_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputTouchList();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: count, type: Int32
        self.count = buffer_read(_buffer, buffer_s32);

        // field: touches, type: struct DesktopInputTouch[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.touches = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.touches[_i] = __DesktopInputTouch_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

/**
 * @func __DesktopInputWindowList_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputWindowList} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputWindowList_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: version, type: Int32
        if (!is_numeric(self.version)) show_error($"{_where} :: self.version expected number", true);
        buffer_write(_buffer, buffer_s32, self.version);

        // field: desktop_x, type: Float64
        if (!is_numeric(self.desktop_x)) show_error($"{_where} :: self.desktop_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.desktop_x);

        // field: desktop_y, type: Float64
        if (!is_numeric(self.desktop_y)) show_error($"{_where} :: self.desktop_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.desktop_y);

        // field: desktop_width, type: Float64
        if (!is_numeric(self.desktop_width)) show_error($"{_where} :: self.desktop_width expected number", true);
        buffer_write(_buffer, buffer_f64, self.desktop_width);

        // field: desktop_height, type: Float64
        if (!is_numeric(self.desktop_height)) show_error($"{_where} :: self.desktop_height expected number", true);
        buffer_write(_buffer, buffer_f64, self.desktop_height);

        // field: count, type: Int32
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_s32, self.count);

        // field: windows, type: struct DesktopInputWindow[]
        if (!is_array(self.windows)) show_error($"{_where} :: self.windows expected array", true);
        var __length__ = array_length(self.windows);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.windows[_i].__uid != 2684245297) show_error($"{_where} :: self.windows[_i] expected DesktopInputWindow", true);
            __DesktopInputWindow_encode(self.windows[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __DesktopInputWindowList_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputWindowList}
 * @ignore
 */
function __DesktopInputWindowList_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputWindowList();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: version, type: Int32
        self.version = buffer_read(_buffer, buffer_s32);

        // field: desktop_x, type: Float64
        self.desktop_x = buffer_read(_buffer, buffer_f64);

        // field: desktop_y, type: Float64
        self.desktop_y = buffer_read(_buffer, buffer_f64);

        // field: desktop_width, type: Float64
        self.desktop_width = buffer_read(_buffer, buffer_f64);

        // field: desktop_height, type: Float64
        self.desktop_height = buffer_read(_buffer, buffer_f64);

        // field: count, type: Int32
        self.count = buffer_read(_buffer, buffer_s32);

        // field: windows, type: struct DesktopInputWindow[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.windows = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.windows[_i] = __DesktopInputWindow_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

/**
 * @func __DesktopInputPlatformList_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DesktopInputPlatformList} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DesktopInputPlatformList_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: version, type: Int32
        if (!is_numeric(self.version)) show_error($"{_where} :: self.version expected number", true);
        buffer_write(_buffer, buffer_s32, self.version);

        // field: count, type: Int32
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_s32, self.count);

        // field: platforms, type: struct DesktopInputPlatform[]
        if (!is_array(self.platforms)) show_error($"{_where} :: self.platforms expected array", true);
        var __length__ = array_length(self.platforms);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.platforms[_i].__uid != 2362846966) show_error($"{_where} :: self.platforms[_i] expected DesktopInputPlatform", true);
            __DesktopInputPlatform_encode(self.platforms[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __DesktopInputPlatformList_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DesktopInputPlatformList}
 * @ignore
 */
function __DesktopInputPlatformList_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DesktopInputPlatformList();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: version, type: Int32
        self.version = buffer_read(_buffer, buffer_s32);

        // field: count, type: Int32
        self.count = buffer_read(_buffer, buffer_s32);

        // field: platforms, type: struct DesktopInputPlatform[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.platforms = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.platforms[_i] = __DesktopInputPlatform_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function desktop_input_get_version (no wrapper is required)


// Skipping function desktop_input_last_error_code (no wrapper is required)


// Skipping function desktop_input_last_error (no wrapper is required)


// Skipping function desktop_input_is_available (no wrapper is required)


// Skipping function desktop_input_get_availability (no wrapper is required)


// Skipping function desktop_input_set_window_handle (no wrapper is required)


// Skipping function desktop_input_shutdown (no wrapper is required)


/**
 * @param {Real} _min_change
 * @param {Function} _callback
 * @returns {Real}
 */
function desktop_input_lid_start(_min_change, _callback)
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDesktopInput_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _min_change, type: Float64
    if (!is_numeric(_min_change)) show_error($"{_GMFUNCTION_} :: _min_change expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _min_change);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __desktop_input_lid_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function desktop_input_lid_stop (no wrapper is required)


// Skipping function desktop_input_lid_is_active (no wrapper is required)


// Skipping function desktop_input_lid_get_angle (no wrapper is required)


// Skipping function desktop_input_lid_get_velocity (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function desktop_input_trackpad_start(_callback)
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDesktopInput_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __desktop_input_trackpad_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function desktop_input_trackpad_stop (no wrapper is required)


// Skipping function desktop_input_trackpad_is_active (no wrapper is required)


// Skipping function desktop_input_trackpad_get_stage (no wrapper is required)


// Skipping function desktop_input_trackpad_get_pressure (no wrapper is required)


/**
 * @returns {Struct.DesktopInputTouchList}
 */
function desktop_input_trackpad_get_touches()
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __desktop_input_trackpad_get_touches(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DesktopInputTouchList_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _pause_ms
 * @param {Function} _callback
 * @returns {Real}
 */
function desktop_input_typing_start(_pause_ms, _callback)
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDesktopInput_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _pause_ms, type: Float64
    if (!is_numeric(_pause_ms)) show_error($"{_GMFUNCTION_} :: _pause_ms expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _pause_ms);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __desktop_input_typing_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function desktop_input_typing_stop (no wrapper is required)


// Skipping function desktop_input_typing_is_active (no wrapper is required)


/**
 * @returns {Struct.DesktopInputTyping}
 */
function desktop_input_typing_get()
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __desktop_input_typing_get(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DesktopInputTyping_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function desktop_input_typing_reset (no wrapper is required)


/**
 * @param {Real} _rate
 * @param {Function} _callback
 * @returns {Real}
 */
function desktop_input_windows_start(_rate, _callback)
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDesktopInput_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _rate, type: Float64
    if (!is_numeric(_rate)) show_error($"{_GMFUNCTION_} :: _rate expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rate);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __desktop_input_windows_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function desktop_input_windows_stop (no wrapper is required)


// Skipping function desktop_input_windows_is_active (no wrapper is required)


// Skipping function desktop_input_windows_get_coverage (no wrapper is required)


/**
 * @returns {Struct.DesktopInputWindowList}
 */
function desktop_input_windows_get()
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer(65536); // tools/patch_callbacks_web.py

    var __return_value__ = __desktop_input_windows_get(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DesktopInputWindowList_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _min_width
 * @param {Bool} _with_game
 * @returns {Struct.DesktopInputPlatformList}
 */
function desktop_input_windows_get_platforms(_min_width, _with_game)
{
    var __available__ = __GMDesktopInput_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer(65536); // tools/patch_callbacks_web.py

    var __return_value__ = __desktop_input_windows_get_platforms(_min_width, _with_game, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DesktopInputPlatformList_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function desktop_input_window_get_title (no wrapper is required)


// Skipping function desktop_input_window_get_app (no wrapper is required)


// Skipping function desktop_input_light_is_available (no wrapper is required)


// Skipping function desktop_input_light_get (no wrapper is required)


// Skipping function desktop_input_light_set (no wrapper is required)


// Skipping function desktop_input_lights_release (no wrapper is required)


// Skipping function desktop_input_lights_are_held (no wrapper is required)


// Skipping function desktop_input_test_mode (no wrapper is required)


// Skipping function desktop_input_test_lid (no wrapper is required)


// Skipping function desktop_input_test_pressure (no wrapper is required)


// Skipping function desktop_input_test_touch (no wrapper is required)


// Skipping function desktop_input_test_typing (no wrapper is required)


// Skipping function desktop_input_test_window (no wrapper is required)


// Skipping function desktop_input_test_window_order (no wrapper is required)


/// @ignore
function __GMDesktopInput_get_decoders()
{
    static __decoders__ = [
        __DesktopInputLidEvent_decode,
        __DesktopInputPressureEvent_decode,
        __DesktopInputTouch_decode,
        __DesktopInputTyping_decode,
        __DesktopInputTypingEvent_decode,
        __DesktopInputWindow_decode,
        __DesktopInputPlatform_decode,
        __DesktopInputWindowsEvent_decode,
        __DesktopInputTouchList_decode,
        __DesktopInputWindowList_decode,
        __DesktopInputPlatformList_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMDesktopInput_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMDesktopInput_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMDesktopInput_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMDesktopInput_is_available()
{
    static __available__ = extension_exists("GMDesktopInput");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export DesktopInputError, DesktopInput, DesktopInputLight, DesktopInputTypingType, DesktopInputWindowsCoverage, DesktopInputLidEvent, DesktopInputPressureEvent, DesktopInputTouch, DesktopInputTyping, DesktopInputTypingEvent, DesktopInputWindow, DesktopInputPlatform, DesktopInputWindowsEvent, DesktopInputTouchList, DesktopInputWindowList, DesktopInputPlatformList, desktop_input_lid_start, desktop_input_trackpad_start, desktop_input_trackpad_get_touches, desktop_input_typing_start, desktop_input_typing_get, desktop_input_windows_start, desktop_input_windows_get, desktop_input_windows_get_platforms
