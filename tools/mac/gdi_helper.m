// The autotest's helper on macOS: another program with a window of its own. The game writes "<n> <command> end" into
// gmdesktopinput_autotest_req.txt in its save folder, this answers "<n> ok ... end" in gmdesktopinput_autotest_res.txt.
//   clang -fobjc-arc tools/mac/gdi_helper.m -framework AppKit -o gdi_helper ; ./gdi_helper <save folder> [minutes]
// Real key presses need a permission of the system (Accessibility) and an unlocked screen, so here the answer is "no";
// tests/mac_events.mm checks keys, pressure and fingers with events of the system's own kind.
#import <AppKit/AppKit.h>

static NSWindow* w;
static NSString* place(void) {
    const double h = CGDisplayBounds(CGMainDisplayID()).size.height;
    NSRect f = w.frame;
    return [NSString stringWithFormat:@"ok %g %g %g %g", f.origin.x, h - f.origin.y - f.size.height, f.size.width, f.size.height];
}
static NSString* run(NSArray<NSString*>* p) {
    NSString* c = p[0];
    if ([c isEqual:@"ping"]) return @"ok";
    if ([c isEqual:@"window"] || [c isEqual:@"frame"]) {
        const double h = CGDisplayBounds(CGMainDisplayID()).size.height;
        NSRect r = NSMakeRect(p[1].doubleValue, h - p[2].doubleValue - p[4].doubleValue, p[3].doubleValue, p[4].doubleValue);
        const NSWindowStyleMask style = NSWindowStyleMaskMiniaturizable | ([c isEqual:@"frame"] ? NSWindowStyleMaskTitled : NSWindowStyleMaskBorderless);
        if (!w) {
            w = [[NSWindow alloc] initWithContentRect:r styleMask:style backing:NSBackingStoreBuffered defer:NO];
            w.releasedWhenClosed = NO;
            w.title = @"GMDesktopInput helper";
            w.backgroundColor = NSColor.orangeColor;
        }
        if (w.styleMask != style) w.styleMask = style;
        [w setFrame:r display:YES];
        [w orderFrontRegardless];
        return place();
    }
    if ([c isEqual:@"minimize"]) { 
        [w miniaturize:nil];
        [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:1]];
        return w.miniaturized ? @"ok" : @"no";  // a locked Mac doesn't minimise
    }
    if ([c isEqual:@"close"]) { [w orderOut:nil]; return @"ok"; }
    if ([c isEqual:@"lamps"]) return [NSString stringWithFormat:@"ok %d 0 0", (NSEvent.modifierFlags & NSEventModifierFlagCapsLock) != 0];
    if ([c isEqual:@"quit"]) { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 5), dispatch_get_main_queue(), ^{ exit(0); }); return @"ok"; }
    return @"no";
}
int main(int n, char** a) {
    @autoreleasepool {
        NSString* save = @(a[1]);
        NSString *req = [save stringByAppendingPathComponent:@"gmdesktopinput_autotest_req.txt"], *res = [save stringByAppendingPathComponent:@"gmdesktopinput_autotest_res.txt"];
        [NSApplication sharedApplication];
        NSApp.activationPolicy = NSApplicationActivationPolicyAccessory;
        __block NSString* last = @"";
        [NSTimer scheduledTimerWithTimeInterval:0.03 repeats:YES block:^(NSTimer* t) {
            NSString* q = [NSString stringWithContentsOfFile:req encoding:NSUTF8StringEncoding error:nil];
            NSArray* p = [[q stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] componentsSeparatedByString:@" "];
            if (p.count < 3 || ![p.lastObject isEqual:@"end"] || [p[0] isEqual:last]) return;
            last = p[0];
            NSMutableArray* words = [[p subarrayWithRange:NSMakeRange(1, p.count - 2)] mutableCopy];
            [words removeObject:@""];
            NSString* out = [NSString stringWithFormat:@"%@ %@ end\n", last, run(words)];
            printf("%s -> %s", q.UTF8String, out.UTF8String);
            fflush(stdout);
            [out writeToFile:res atomically:YES encoding:NSUTF8StringEncoding error:nil];
        }];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((n > 2 ? atof(a[2]) : 8) * 60 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ exit(0); });
        [NSApp run];
    }
}
