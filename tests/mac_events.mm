// macOS: key presses and the end of a click with events of the system's own kind, put into this program's own event queue. Needs no
// trackpad, no permission and no unlocked screen. The real code of gdi_mac.mm listens, as in a game.
//   clang++ -std=c++17 -fobjc-arc -Isrc/core tests/mac_events.mm src/core/*.cpp src/platform/gdi_mac.mm -framework AppKit -framework IOKit -framework CoreGraphics
#import <AppKit/AppKit.h>

#include "gdi_core.h"

#include <cstdio>
#include <vector>
using namespace gdi;
static int bad = 0, good = 0;
#define CHECK(c) ((c) ? (void)good++ : (void)(bad++, std::printf("FAIL line %d: %s  (%s)\n", __LINE__, #c, last_text().c_str())))

static void pump(double s) {
    NSDate* end = [NSDate dateWithTimeIntervalSinceNow:s];
    while (NSEvent* e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:end inMode:NSDefaultRunLoopMode dequeue:YES]) [NSApp sendEvent:e];
}
static void key(NSWindow* w, NSEventType type, bool again) {
    [NSApp postEvent:[NSEvent keyEventWithType:type location:NSZeroPoint modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:w.windowNumber context:nil
                                        characters:@"x" charactersIgnoringModifiers:@"x" isARepeat:again keyCode:7] atStart:NO];
}
int main() {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSApp.activationPolicy = NSApplicationActivationPolicyAccessory;
        [NSApp finishLaunching];
        NSWindow* w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
        NSWindow* other = [[NSWindow alloc] initWithContentRect:NSMakeRect(700, 200, 100, 100) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
        [w orderFrontRegardless];
        [other orderFrontRegardless];
        pump(0.3);

        CHECK(set_window_handle((double)(std::uintptr_t)(__bridge void*)w) == Ok);
        __block std::vector<TypingEvent> t;
        std::vector<TypingEvent>* tp = &t;
        CHECK(typing_start(400, [tp](const TypingEvent& e) { tp->push_back(e); }) == Ok);
        for (int i = 0; i < 6; i++) {
            key(w, NSEventTypeKeyDown, false);
            key(w, NSEventTypeKeyDown, true);  // held: the system repeats it
            key(w, NSEventTypeKeyUp, false);
            pump(0.1);
        }
        TypingState s;
        typing_read(s);
        CHECK(s.total == 6);
        CHECK(s.kps > 7 && s.kps < 11);
        key(other, NSEventTypeKeyDown, false);
        pump(0.1);
        typing_read(s);
        CHECK(s.total == 6);
        pump(0.7);
        CHECK(!t.empty() && t.back().type == 2 && t.back().count == 6);
        for (auto& e : t) std::printf("  %d gap %g count %d\n", e.type, e.gap_ms, e.count);
        typing_stop();
        key(w, NSEventTypeKeyDown, false);
        pump(0.1);
        CHECK(!typing_active());
        std::printf("keys: %g a second, steady %g, %zu events\n", s.kps, s.steadiness, t.size());

        // the game may start the trackpad only where there is one; here the platform's part is started by itself
        std::vector<PressureEvent> p;
        test_mode(Pressure, true);
        trackpad_start([&p](const PressureEvent& e) { p.push_back(e); });
        CHECK(plat::trackpad_start() == Ok);
        on_pressure(1, 0.4);  // the system doesn't let a program make a pressure event: from here on it is the same
        int stage;
        double pressure;
        trackpad_read(stage, pressure);
        CHECK(stage == 1 && pressure == 0.4);
        [NSApp postEvent:[NSEvent mouseEventWithType:NSEventTypeLeftMouseUp location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:w.windowNumber context:nil eventNumber:0 clickCount:1 pressure:0] atStart:NO];
        pump(0.1);
        trackpad_read(stage, pressure);
        CHECK(stage == 0 && pressure == 0 && p.size() == 2);
        // a mouse wheel and other events without fingers must not raise anything
        CGEventRef wheel = CGEventCreateScrollWheelEvent(nullptr, kCGScrollEventUnitPixel, 1, 3);
        [NSApp postEvent:[NSEvent eventWithCGEvent:wheel] atStart:NO];
        CFRelease(wheel);
        pump(0.1);
        plat::trackpad_stop();
        shutdown();
        std::printf("%d good, %d bad\n", good, bad);
    }
    return bad != 0;
}
