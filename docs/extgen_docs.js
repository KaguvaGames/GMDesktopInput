/**
 * @function_partial desktop_input_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial desktop_input_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial desktop_input_is_available
 * @param {Real} input
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_get_availability
 * @param {Real} input
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_set_window_handle
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_shutdown
 * @function_end
 */

/**
 * @function_partial desktop_input_lid_start
 * @param {Real} min_change
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_lid_stop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_lid_is_active
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_lid_get_angle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_lid_get_velocity
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_trackpad_start
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_trackpad_stop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_trackpad_is_active
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_trackpad_get_stage
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_trackpad_get_pressure
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_trackpad_get_touches
 * @returns {Struct.DesktopInputTouchList}
 * @function_end
 */

/**
 * @function_partial desktop_input_typing_start
 * @param {Real} pause_ms
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_typing_stop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_typing_is_active
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_typing_get
 * @returns {Struct.DesktopInputTyping}
 * @function_end
 */

/**
 * @function_partial desktop_input_typing_reset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_windows_start
 * @param {Real} rate
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_windows_stop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_windows_is_active
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_windows_get_coverage
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_windows_get
 * @returns {Struct.DesktopInputWindowList}
 * @function_end
 */

/**
 * @function_partial desktop_input_windows_get_platforms
 * @param {Real} min_width
 * @param {Bool} with_game
 * @returns {Struct.DesktopInputPlatformList}
 * @function_end
 */

/**
 * @function_partial desktop_input_window_get_title
 * @param {Real} id
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial desktop_input_window_get_app
 * @param {Real} id
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial desktop_input_light_is_available
 * @param {Real} light
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_light_get
 * @param {Real} light
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_light_set
 * @param {Real} light
 * @param {Bool} on
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_lights_release
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_lights_are_held
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial desktop_input_test_mode
 * @param {Real} input
 * @param {Bool} enable
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_test_lid
 * @param {Real} angle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_test_pressure
 * @param {Real} stage
 * @param {Real} pressure
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_test_touch
 * @param {Real} id
 * @param {Real} x
 * @param {Real} y
 * @param {Bool} down
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_test_typing
 * @param {Real} ms
 * @param {Bool} key
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_test_window
 * @param {Real} id
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial desktop_input_test_window_order
 * @param {Real} id
 * @param {Bool} front
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial DesktopInputLidEvent
 * @member {Real} angle
 * @member {Real} previous
 * @member {Real} velocity
 * @struct_end
 */

/**
 * @struct_partial DesktopInputPressureEvent
 * @member {Real} stage
 * @member {Real} previous
 * @member {Real} pressure
 * @struct_end
 */

/**
 * @struct_partial DesktopInputTouch
 * @member {Real} id
 * @member {Real} x
 * @member {Real} y
 * @member {Real} pressure
 * @struct_end
 */

/**
 * @struct_partial DesktopInputTyping
 * @member {Real} error
 * @member {Real} keys_per_second
 * @member {Real} words_per_minute
 * @member {Real} steadiness
 * @member {Bool} in_burst
 * @member {Real} burst_count
 * @member {Real} burst_ms
 * @member {Real} since_last_ms
 * @member {Real} total
 * @struct_end
 */

/**
 * @struct_partial DesktopInputTypingEvent
 * @member {Real} type
 * @member {Real} gap_ms
 * @member {Real} count
 * @member {Real} duration_ms
 * @member {Real} keys_per_second
 * @member {Real} steadiness
 * @struct_end
 */

/**
 * @struct_partial DesktopInputWindow
 * @member {Real} id
 * @member {Real} x
 * @member {Real} y
 * @member {Real} width
 * @member {Real} height
 * @member {Real} order
 * @member {Bool} is_game
 * @struct_end
 */

/**
 * @struct_partial DesktopInputPlatform
 * @member {Real} window
 * @member {Real} x
 * @member {Real} y
 * @member {Real} width
 * @struct_end
 */

/**
 * @struct_partial DesktopInputWindowsEvent
 * @member {Real} version
 * @member {Array[Real]} added
 * @member {Array[Real]} removed
 * @member {Array[Real]} moved
 * @member {Bool} order_changed
 * @struct_end
 */

/**
 * @struct_partial DesktopInputTouchList
 * @member {Real} error
 * @member {Real} count
 * @member {Array[Struct.DesktopInputTouch]} touches
 * @struct_end
 */

/**
 * @struct_partial DesktopInputWindowList
 * @member {Real} error
 * @member {Real} version
 * @member {Real} desktop_x
 * @member {Real} desktop_y
 * @member {Real} desktop_width
 * @member {Real} desktop_height
 * @member {Real} count
 * @member {Array[Struct.DesktopInputWindow]} windows
 * @struct_end
 */

/**
 * @struct_partial DesktopInputPlatformList
 * @member {Real} error
 * @member {Real} version
 * @member {Real} count
 * @member {Array[Struct.DesktopInputPlatform]} platforms
 * @struct_end
 */

/**
 * @enum_partial DesktopInputError
 * @member Ok
 * @member NotSupported
 * @member NotAvailable
 * @member PermissionNeeded
 * @member InvalidArgument
 * @member NoWindow
 * @member NotStarted
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial DesktopInput
 * @member LidAngle
 * @member TrackpadPressure
 * @member TrackpadTouches
 * @member TypingRhythm
 * @member DesktopWindows
 * @member LockLights
 * @enum_end
 */

/**
 * @enum_partial DesktopInputLight
 * @member CapsLock
 * @member NumLock
 * @member ScrollLock
 * @enum_end
 */

/**
 * @enum_partial DesktopInputTypingType
 * @member Stroke
 * @member BurstStarted
 * @member BurstEnded
 * @enum_end
 */

/**
 * @enum_partial DesktopInputWindowsCoverage
 * @member None
 * @member All
 * @member OnlyX11
 * @enum_end
 */

