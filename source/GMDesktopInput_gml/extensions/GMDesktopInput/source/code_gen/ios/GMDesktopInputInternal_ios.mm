// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMDesktopInputInternal_ios.h"
#import "native/GMDesktopInputInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMDesktopInputInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMDesktopInputInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__desktop_input_get_version
{
    return __EXT_NATIVE__desktop_input_get_version();
}
- (double)__EXT_NATIVE__desktop_input_last_error_code
{
    return __EXT_NATIVE__desktop_input_last_error_code();
}
- (char*)__EXT_NATIVE__desktop_input_last_error
{
    return __EXT_NATIVE__desktop_input_last_error();
}
- (double)__EXT_NATIVE__desktop_input_is_available:(double)input
{
    return __EXT_NATIVE__desktop_input_is_available(input);
}
- (double)__EXT_NATIVE__desktop_input_get_availability:(double)input
{
    return __EXT_NATIVE__desktop_input_get_availability(input);
}
- (double)__EXT_NATIVE__desktop_input_set_window_handle:(double)handle
{
    return __EXT_NATIVE__desktop_input_set_window_handle(handle);
}
- (double)__EXT_NATIVE__desktop_input_shutdown
{
    return __EXT_NATIVE__desktop_input_shutdown();
}
- (double)__EXT_NATIVE__desktop_input_lid_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__desktop_input_lid_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__desktop_input_lid_stop
{
    return __EXT_NATIVE__desktop_input_lid_stop();
}
- (double)__EXT_NATIVE__desktop_input_lid_is_active
{
    return __EXT_NATIVE__desktop_input_lid_is_active();
}
- (double)__EXT_NATIVE__desktop_input_lid_get_angle
{
    return __EXT_NATIVE__desktop_input_lid_get_angle();
}
- (double)__EXT_NATIVE__desktop_input_lid_get_velocity
{
    return __EXT_NATIVE__desktop_input_lid_get_velocity();
}
- (double)__EXT_NATIVE__desktop_input_trackpad_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__desktop_input_trackpad_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__desktop_input_trackpad_stop
{
    return __EXT_NATIVE__desktop_input_trackpad_stop();
}
- (double)__EXT_NATIVE__desktop_input_trackpad_is_active
{
    return __EXT_NATIVE__desktop_input_trackpad_is_active();
}
- (double)__EXT_NATIVE__desktop_input_trackpad_get_stage
{
    return __EXT_NATIVE__desktop_input_trackpad_get_stage();
}
- (double)__EXT_NATIVE__desktop_input_trackpad_get_pressure
{
    return __EXT_NATIVE__desktop_input_trackpad_get_pressure();
}
- (double)__EXT_NATIVE__desktop_input_trackpad_get_touches:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__desktop_input_trackpad_get_touches(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__desktop_input_typing_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__desktop_input_typing_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__desktop_input_typing_stop
{
    return __EXT_NATIVE__desktop_input_typing_stop();
}
- (double)__EXT_NATIVE__desktop_input_typing_is_active
{
    return __EXT_NATIVE__desktop_input_typing_is_active();
}
- (double)__EXT_NATIVE__desktop_input_typing_get:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__desktop_input_typing_get(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__desktop_input_typing_reset
{
    return __EXT_NATIVE__desktop_input_typing_reset();
}
- (double)__EXT_NATIVE__desktop_input_windows_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__desktop_input_windows_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__desktop_input_windows_stop
{
    return __EXT_NATIVE__desktop_input_windows_stop();
}
- (double)__EXT_NATIVE__desktop_input_windows_is_active
{
    return __EXT_NATIVE__desktop_input_windows_is_active();
}
- (double)__EXT_NATIVE__desktop_input_windows_get_coverage
{
    return __EXT_NATIVE__desktop_input_windows_get_coverage();
}
- (double)__EXT_NATIVE__desktop_input_windows_get:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__desktop_input_windows_get(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__desktop_input_windows_get_platforms:(double)min_width arg1:(double)with_game arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__desktop_input_windows_get_platforms(min_width, with_game, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__desktop_input_window_get_title:(double)id
{
    return __EXT_NATIVE__desktop_input_window_get_title(id);
}
- (char*)__EXT_NATIVE__desktop_input_window_get_app:(double)id
{
    return __EXT_NATIVE__desktop_input_window_get_app(id);
}
- (double)__EXT_NATIVE__desktop_input_light_is_available:(double)light
{
    return __EXT_NATIVE__desktop_input_light_is_available(light);
}
- (double)__EXT_NATIVE__desktop_input_light_get:(double)light
{
    return __EXT_NATIVE__desktop_input_light_get(light);
}
- (double)__EXT_NATIVE__desktop_input_light_set:(double)light arg1:(double)on
{
    return __EXT_NATIVE__desktop_input_light_set(light, on);
}
- (double)__EXT_NATIVE__desktop_input_lights_release
{
    return __EXT_NATIVE__desktop_input_lights_release();
}
- (double)__EXT_NATIVE__desktop_input_lights_are_held
{
    return __EXT_NATIVE__desktop_input_lights_are_held();
}
- (double)__EXT_NATIVE__desktop_input_test_mode:(double)input arg1:(double)enable
{
    return __EXT_NATIVE__desktop_input_test_mode(input, enable);
}
- (double)__EXT_NATIVE__desktop_input_test_lid:(double)angle
{
    return __EXT_NATIVE__desktop_input_test_lid(angle);
}
- (double)__EXT_NATIVE__desktop_input_test_pressure:(double)stage arg1:(double)pressure
{
    return __EXT_NATIVE__desktop_input_test_pressure(stage, pressure);
}
- (double)__EXT_NATIVE__desktop_input_test_touch:(double)id arg1:(double)x arg2:(double)y arg3:(double)down
{
    return __EXT_NATIVE__desktop_input_test_touch(id, x, y, down);
}
- (double)__EXT_NATIVE__desktop_input_test_typing:(double)ms arg1:(double)key
{
    return __EXT_NATIVE__desktop_input_test_typing(ms, key);
}
- (double)__EXT_NATIVE__desktop_input_test_window:(double)id arg1:(double)x arg2:(double)y arg3:(double)width arg4:(double)height
{
    return __EXT_NATIVE__desktop_input_test_window(id, x, y, width, height);
}
- (double)__EXT_NATIVE__desktop_input_test_window_order:(double)id arg1:(double)front
{
    return __EXT_NATIVE__desktop_input_test_window_order(id, front);
}
- (double)__EXT_NATIVE__GMDesktopInput_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMDesktopInput_invocation_handler(__arg_buffer, __arg_buffer_length);
}
@end

