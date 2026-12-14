// macOS.
//   Lid       the lid sensor of recent MacBooks: an HID device that answers with the angle in whole degrees. Apple doesn't document
//             it; what is known comes from github.com/samhenrigold/LidAngleSensor. No permission is asked.
//   Trackpad  events the system sends to the game's own window: NSEventTypePressure, and the touches of gesture events.
//   Typing    key events the system sends to the game itself (a local monitor, which needs no permission and sees no other program).
//   Windows   CGWindowListCopyWindowInfo: places, order and program names need no permission. Titles do (screen recording).
//   Lights    Caps Lock itself is switched (IOHIDSetModifierLockState): switching only its lamp needs the Input Monitoring
//             permission. It is put back while another program is in front.
#include "gdi_core.h"

#import <AppKit/AppKit.h>
#import <IOKit/hid/IOHIDLib.h>
#import <IOKit/hidsystem/IOHIDLib.h>
#include <fcntl.h>
#include <spawn.h>
#include <sys/wait.h>
#include <unistd.h>

#include <atomic>
#include <map>

extern char** environ;

namespace gdi::plat {
namespace {

// The runner's frames are on the main thread, and so is AppKit. An Objective-C exception must never leave the block: it would
// unwind through GameMaker's frame, and the game would stand still
template <class F>
bool on_main(F&& f) {
    __block bool good = true;
    dispatch_block_t b = ^{
        @try {
            f();
        } @catch (NSException* e) {
            NSLog(@"GMDesktopInput: %@: %@", e.name, e.reason);
            good = false;
        }
    };
    if (NSThread.isMainThread)
        b();
    else
        dispatch_sync(dispatch_get_main_queue(), b);
    return good;
}

// ------------------------------------------------------------------------------------------------ the game's window

NSWindow* g_forced = nil;
std::atomic<double> g_game_id{0};  // for the engine's thread

NSWindow* game_window() {  // main thread
    NSWindow* w = g_forced;
    if (!w)
        for (NSWindow* o in NSApp.windows)
            if (o.visible && !o.parentWindow && (!w || o.frame.size.width * o.frame.size.height > w.frame.size.width * w.frame.size.height)) w = o;
    if (w) g_game_id = (double)w.windowNumber;
    return w;
}

// ------------------------------------------------------------------------------------------------ lid

IOHIDDeviceRef g_lid = nullptr;

bool lid_value(IOHIDDeviceRef d, double& angle) {
    uint8_t r[8] = {};
    CFIndex n = sizeof(r);
    if (IOHIDDeviceGetReport(d, kIOHIDReportTypeFeature, 1, r, &n) != kIOReturnSuccess || n < 3) return false;
    angle = (double)(r[1] | r[2] << 8);
    return angle <= 360;
}
// Opened and answering, or null
IOHIDDeviceRef open_lid() {
    IOHIDManagerRef m = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    NSDictionary* match = @{@kIOHIDVendorIDKey : @0x05AC, @kIOHIDProductIDKey : @0x8104, @kIOHIDDeviceUsagePageKey : @0x20, @kIOHIDDeviceUsageKey : @0x8A};
    IOHIDManagerSetDeviceMatching(m, (__bridge CFDictionaryRef)match);
    NSSet* found = CFBridgingRelease(IOHIDManagerCopyDevices(m));
    IOHIDDeviceRef out = nullptr;
    for (id o in found) {
        IOHIDDeviceRef d = (__bridge IOHIDDeviceRef)o;
        double a = 0;
        if (IOHIDDeviceOpen(d, kIOHIDOptionsTypeNone) != kIOReturnSuccess) continue;
        if (lid_value(d, a)) {
            out = (IOHIDDeviceRef)CFRetain(d);
            break;
        }
        IOHIDDeviceClose(d, kIOHIDOptionsTypeNone);
    }
    CFRelease(m);
    return out;
}

// ------------------------------------------------------------------------------------------------ trackpad

// What the multitouch driver says about the pads that are connected
void pads(bool& any, bool& force) {
    any = force = false;
    io_iterator_t it = 0;
    if (IOServiceGetMatchingServices(MACH_PORT_NULL, IOServiceMatching("AppleMultitouchDevice"), &it) != KERN_SUCCESS) return;
    while (io_service_t s = IOIteratorNext(it)) {
        const auto get = [s](CFStringRef key) -> id { return CFBridgingRelease(IORegistryEntryCreateCFProperty(s, key, kCFAllocatorDefault, 0)); };
        id product = get(CFSTR("Product")), built_in = get(CFSTR("MT Built-In")), f = get(CFSTR("ForceSupported"));
        // a Magic Mouse is in this list too
        const bool pad = [built_in isKindOfClass:NSNumber.class] && [built_in boolValue];
        if (pad || ([product isKindOfClass:NSString.class] && [product containsString:@"rackpad"])) {
            any = true;
            if ([f isKindOfClass:NSNumber.class] && [f boolValue]) force = true;
        }
        IOObjectRelease(s);
    }
    IOObjectRelease(it);
}

id g_pad_monitor = nil;
__weak NSView* g_pad_view = nil;
NSTouchTypeMask g_old_types = 0;
std::map<std::uintptr_t, int> g_fingers;  // the system's names for the fingers, and ours

int finger(id identity) {
    const auto key = (std::uintptr_t)[identity hash];
    const auto it = g_fingers.find(key);
    if (it != g_fingers.end()) return it->second;
    int id = 0;  // the lowest free number
    for (bool used = true; used; id += used) {
        used = false;
        for (const auto& f : g_fingers)
            if (f.second == id) used = true;
    }
    return g_fingers[key] = id;
}

void touches_of(NSEvent* e) {
    std::vector<Touch> out;
    for (NSTouch* t in [e touchesMatchingPhase:NSTouchPhaseAny inView:nil]) {
        if (t.type != NSTouchTypeIndirect) continue;
        if (t.phase == NSTouchPhaseEnded || t.phase == NSTouchPhaseCancelled) {
            g_fingers.erase((std::uintptr_t)[t.identity hash]);
            continue;
        }
        out.push_back({finger(t.identity), t.normalizedPosition.x, 1 - t.normalizedPosition.y, -1});
    }
    on_touches(std::move(out));
}

// ------------------------------------------------------------------------------------------------ typing

id g_key_monitor = nil;

// ------------------------------------------------------------------------------------------------ lights

io_connect_t g_hid = 0;
bool g_held = false, g_want = false, g_base = false;
NSArray* g_watch = nil;

bool hid_open() {
    if (g_hid) return true;
    const io_service_t s = IOServiceGetMatchingService(MACH_PORT_NULL, IOServiceMatching("IOHIDSystem"));
    if (!s) return false;
    const bool good = IOServiceOpen(s, mach_task_self(), kIOHIDParamConnectType, &g_hid) == KERN_SUCCESS;
    IOObjectRelease(s);
    return good;
}
bool caps_get() {
    bool on = false;
    if (hid_open()) IOHIDGetModifierLockState(g_hid, kIOHIDCapsLockState, &on);
    return on;
}
bool caps_set(bool on) { return hid_open() && IOHIDSetModifierLockState(g_hid, kIOHIDCapsLockState, on) == KERN_SUCCESS; }
bool has_keyboard() {
    const io_service_t s = IOServiceGetMatchingService(MACH_PORT_NULL, IOServiceMatching("IOHIDKeyboard"));
    if (s) IOObjectRelease(s);
    if (s) return true;
    IOHIDManagerRef m = IOHIDManagerCreate(kCFAllocatorDefault, kIOHIDOptionsTypeNone);
    IOHIDManagerSetDeviceMatching(m, (__bridge CFDictionaryRef) @{@kIOHIDDeviceUsagePageKey : @1, @kIOHIDDeviceUsageKey : @6});
    NSSet* found = CFBridgingRelease(IOHIDManagerCopyDevices(m));
    CFRelease(m);
    return found.count > 0;
}

// A tiny second process that puts Caps Lock back when the game dies without doing it, even when it was killed. It reads what Caps
// Lock has to be from a pipe, a line each time that changes; "q" ends it. The pipe's end without a "q" means that the game is gone.
// A process of one's own is started here with the system's shell, because fork() without exec can't use the system's services.
int g_guard = -1;

void guard_say(const char* line) {
    if (g_guard >= 0 && write(g_guard, line, strlen(line)) < 0) {}  // it is gone: nothing to do about it
}
void start_guard() {
    static const char* script =
        "while read -r x; do [ \"$x\" = q ] && exit 0; b=$x; done; exec /usr/bin/osascript -l JavaScript -e \""
        "ObjC.import('IOKit'); ObjC.bindFunction('mach_task_self', ['unsigned int', []]); var c = Ref(); "
        "\\$.IOServiceOpen(\\$.IOServiceGetMatchingService(0, \\$.IOServiceMatching('IOHIDSystem')), \\$.mach_task_self(), 1, c); "
        "\\$.IOHIDSetModifierLockState(c[0], 1, $b)\"";
    int p[2];
    if (pipe(p) != 0) return;
    fcntl(p[1], F_SETFD, FD_CLOEXEC);
    fcntl(p[1], F_SETNOSIGPIPE, 1);
    posix_spawn_file_actions_t files;
    posix_spawn_file_actions_init(&files);
    posix_spawn_file_actions_adddup2(&files, p[0], 0);
    posix_spawn_file_actions_addopen(&files, 1, "/dev/null", O_WRONLY, 0);
    posix_spawn_file_actions_addopen(&files, 2, "/dev/null", O_WRONLY, 0);
    posix_spawnattr_t how;
    posix_spawnattr_init(&how);
    // its own group, so that what ends the game's group doesn't end it; and none of the game's open files
    posix_spawnattr_setflags(&how, POSIX_SPAWN_SETPGROUP | POSIX_SPAWN_CLOEXEC_DEFAULT);
    const char* args[] = {"sh", "-c", script, nullptr};
    pid_t pid = 0;
    const bool good = posix_spawn(&pid, "/bin/sh", &files, &how, const_cast<char**>(args), environ) == 0;
    posix_spawnattr_destroy(&how);
    posix_spawn_file_actions_destroy(&files);
    close(p[0]);
    if (!good) {  // a sandbox may forbid it: then only a normal end puts Caps Lock back
        close(p[1]);
        return;
    }
    g_guard = p[1];
    // collect it when it ends
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ waitpid(pid, nullptr, 0); });
    guard_say(g_base ? "true\n" : "false\n");
}
void stop_guard() {
    guard_say("q\n");
    if (g_guard >= 0) close(g_guard);
    g_guard = -1;
}

}  // namespace

const char* name() { return "macos"; }
bool desktop() { return true; }

int available(int input) {
    switch (input) {
        case Lid: {
            if (g_lid) return Ok;
            IOHIDDeviceRef d = open_lid();
            if (!d) return fail(NotAvailable, "this Mac has no lid angle sensor, or doesn't let programs read it");
            IOHIDDeviceClose(d, kIOHIDOptionsTypeNone);
            CFRelease(d);
            return Ok;
        }
        case Pressure: case Touches: {
            bool any, force;
            pads(any, force);
            if (!any) return fail(NotAvailable, "no trackpad is connected");
            return input == Touches || force ? (int)Ok : fail(NotAvailable, "the trackpad has no Force Touch");
        }
        case Typing: {
            bool good = false;
            on_main([&] { good = game_window() != nil; });
            return good ? (int)Ok : fail(NoWindow);
        }
        case Lights: return light_available(0);
        default: return Ok;
    }
}

int set_window_handle(double handle) {
    bool good = false;
    on_main([&] {
        g_forced = nil;
        if (handle == 0) good = true;
        for (NSWindow* w in NSApp.windows)
            if ((double)(std::uintptr_t)(__bridge void*)w == handle) {
                g_forced = w;
                good = true;
            }
        game_window();
    });
    return good ? (int)Ok : fail(NoWindow, "the handle is not a window of this game");
}

int lid_start() {
    g_lid = open_lid();
    return g_lid ? (int)Ok : fail(NotAvailable);
}
void lid_stop() {
    if (!g_lid) return;
    IOHIDDeviceClose(g_lid, kIOHIDOptionsTypeNone);
    CFRelease(g_lid);
    g_lid = nullptr;
}
double lid_read() {
    @autoreleasepool {
        double a = -1;
        return lid_value(g_lid, a) ? a : -1;
    }
}

int trackpad_start() {
    const bool good = on_main([] {
        // fingers are only told to a window whose view asks for them
        NSView* v = game_window().contentView;
        g_pad_view = v;
        g_old_types = v.allowedTouchTypes;
        v.allowedTouchTypes = g_old_types | NSTouchTypeMaskIndirect;
        const NSEventMask mask = NSEventMaskPressure | NSEventMaskLeftMouseUp | NSEventMaskGesture | NSEventMaskBeginGesture | NSEventMaskEndGesture |
                                 NSEventMaskMagnify | NSEventMaskRotate | NSEventMaskSwipe | NSEventMaskScrollWheel;
        g_pad_monitor = [NSEvent addLocalMonitorForEventsMatchingMask:mask handler:^NSEvent*(NSEvent* e) {
            @try {
                if (e.type == NSEventTypePressure)
                    on_pressure((int)e.stage, e.pressure);
                else if (e.type == NSEventTypeLeftMouseUp)
                    on_pressure(0, 0);
                else if (e.type != NSEventTypeScrollWheel || e.hasPreciseScrollingDeltas)
                    touches_of(e);
            } @catch (NSException*) {  // a wheel has no touches to ask for
            }
            return e;
        }];
    });
    return good && g_pad_monitor ? (int)Ok : fail(Failed);
}
void trackpad_stop() {
    on_main([] {
        if (g_pad_monitor) [NSEvent removeMonitor:g_pad_monitor];
        g_pad_monitor = nil;
        g_pad_view.allowedTouchTypes = g_old_types;
        g_fingers.clear();
    });
}

int typing_start() {
    const bool good = on_main([] {
        g_key_monitor = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskKeyDown handler:^NSEvent*(NSEvent* e) {
            // Shift and the like come as another event, so they don't count by themselves
            if (!e.ARepeat && (e.window == nil || e.window == game_window())) on_key(e.timestamp * 1000);
            return e;
        }];
    });
    return good && g_key_monitor ? (int)Ok : fail(Failed);
}
void typing_stop() {
    on_main([] {
        if (g_key_monitor) [NSEvent removeMonitor:g_key_monitor];
        g_key_monitor = nil;
    });
}
double typing_now() { return NSProcessInfo.processInfo.systemUptime * 1000; }

int windows_coverage() { return CoverAll; }

int windows_list(std::vector<Window>& out, Rect& desktop) {
    @autoreleasepool {
        CGDirectDisplayID ids[16];
        uint32_t n = 0;
        CGRect all = CGRectNull;
        CGGetActiveDisplayList(16, ids, &n);
        for (uint32_t i = 0; i < n; i++) all = CGRectUnion(all, CGDisplayBounds(ids[i]));
        if (!CGRectIsNull(all)) desktop = {all.origin.x, all.origin.y, all.size.width, all.size.height};
        // front to back already
        NSArray* list = CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID));
        if (!list) return fail(Failed, "there is no desktop session");
        const pid_t me = getpid();
        for (NSDictionary* w in list) {
            const double number = [w[(id)kCGWindowNumber] doubleValue];
            const bool mine = [w[(id)kCGWindowOwnerPID] intValue] == me;
            // layer 0 has the normal windows; menus, the Dock and the menu bar are above it. The game may float over the others
            if ((!mine && [w[(id)kCGWindowLayer] intValue] != 0) || [w[(id)kCGWindowAlpha] doubleValue] <= 0.01) continue;
            CGRect r;
            if (!CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(id)kCGWindowBounds], &r) || r.size.width < 8 || r.size.height < 8) continue;
            const double game = g_game_id;
            out.push_back({number, r.origin.x, r.origin.y, r.size.width, r.size.height, mine && (game == 0 || game == number)});
        }
        return Ok;
    }
}

int window_text(double number, bool title, std::string& out) {
    @autoreleasepool {
        NSArray* list = CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionIncludingWindow, (CGWindowID)number));
        NSDictionary* w = list.firstObject;
        if (!w) return fail(InvalidArgument, "unknown window");
        NSString* s = w[title ? (id)kCGWindowName : (id)kCGWindowOwnerName];
        if (s) out = s.UTF8String;
        // asking would open the system's window; this only looks whether the player said yes before
        if (title && !s && !CGPreflightScreenCaptureAccess())
            return fail(PermissionNeeded, "macOS shows titles of windows only to programs that may record the screen");
        return Ok;
    }
}

int light_available(int light) {
    if (light != 0) return fail(NotAvailable, "Macs only have a lamp for Caps Lock");
    if (!has_keyboard()) return fail(NotAvailable, "no keyboard is connected");
    return hid_open() ? (int)Ok : fail(Failed, "the system's keyboard service can't be opened");
}
bool light_get(int) { return caps_get(); }
int light_set(int, bool on) {
    if (!g_held) {
        g_base = caps_get();
        g_held = true;
        start_guard();
        on_main([] {
            NSNotificationCenter* c = NSNotificationCenter.defaultCenter;
            // the player types in another program: there Caps Lock has to be what they made it
            g_watch = @[ [c addObserverForName:NSApplicationDidResignActiveNotification object:nil queue:nil usingBlock:^(NSNotification*) {
                             if (g_held) caps_set(g_base);
                         }],
                         [c addObserverForName:NSApplicationDidBecomeActiveNotification object:nil queue:nil usingBlock:^(NSNotification*) {
                             if (!g_held) return;
                             g_base = caps_get();
                             guard_say(g_base ? "true\n" : "false\n");
                             caps_set(g_want);
                         }] ];
        });
    }
    g_want = on;
    bool front = true;
    if (NSApp) on_main([&] { front = NSApp.active; });
    if (!front) return Ok;  // when the game comes back to the front
    return caps_set(on) ? (int)Ok : fail(Failed, "Caps Lock could not be switched");
}
int lights_release() {
    if (!g_held) return Ok;
    const bool good = caps_set(g_base);
    g_held = false;
    stop_guard();
    on_main([] {
        for (id o in g_watch) [NSNotificationCenter.defaultCenter removeObserver:o];
        g_watch = nil;
    });
    return good ? (int)Ok : fail(Failed, "Caps Lock could not be put back");
}

void shutdown() {
    if (g_hid) IOServiceClose(g_hid);
    g_hid = 0;
    g_forced = nil;
    g_game_id = 0;
}

}  // namespace gdi::plat
