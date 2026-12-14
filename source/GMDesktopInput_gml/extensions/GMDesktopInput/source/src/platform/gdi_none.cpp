// Phones: the same functions, and every answer is NotSupported.
#include "gdi_core.h"

namespace gdi::plat {
const char* name() {
#if defined(__ANDROID__)
    return "android";
#else
    return "ios";
#endif
}
bool desktop() { return false; }
int available(int) { return fail(NotSupported); }
int set_window_handle(double) { return fail(NotSupported); }
int lid_start() { return fail(NotSupported); }
void lid_stop() {}
double lid_read() { return -1; }
int trackpad_start() { return fail(NotSupported); }
void trackpad_stop() {}
int typing_start() { return fail(NotSupported); }
void typing_stop() {}
double typing_now() { return 0; }
int windows_coverage() { return CoverNone; }
int windows_list(std::vector<Window>&, Rect&) { return fail(NotSupported); }
int window_text(double, bool, std::string&) { return fail(NotSupported); }
int light_available(int) { return fail(NotSupported); }
bool light_get(int) { return false; }
int light_set(int, bool) { return fail(NotSupported); }
int lights_release() { return Ok; }
void shutdown() {}
}  // namespace gdi::plat
