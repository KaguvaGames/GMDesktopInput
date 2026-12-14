// The engine without GameMaker: the pure parts on every system, and (argument "real") a look at what this machine has.
//   Linux:  clang++ -std=c++17 -Isrc/core tests/core_test.cpp src/core/*.cpp src/platform/gdi_linux.cpp -lxcb -lpthread
//   Mac:    clang++ -std=c++17 -fobjc-arc ... src/platform/gdi_mac.mm -framework AppKit -framework IOKit -framework CoreGraphics
//   Windows: cl /std:c++17 /EHsc /DUNICODE /D_UNICODE /Isrc/core tests/core_test.cpp src/core/*.cpp src/platform/gdi_win.cpp user32.lib dwmapi.lib hid.lib
// "lights" switches each lamp and puts it back; "die" takes hold of the lamps and ends like a crash.
#include "gdi_core.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <thread>

using namespace gdi;
static int bad = 0, good = 0;
#define CHECK(c) ((c) ? (void)good++ : (void)(bad++, std::printf("FAIL line %d: %s  (%s)\n", __LINE__, #c, last_text().c_str())))
static void wait_ms(int ms) { std::this_thread::sleep_for(std::chrono::milliseconds(ms)); }

static void rhythm() {
    Rhythm r;
    std::vector<TypingEvent> e;
    r.start(700);
    for (int i = 0; i < 20; i++) r.key(1000 + i * 200, e);
    TypingState s = r.state(1000 + 19 * 200);
    CHECK(std::abs(s.kps - 5) < 0.05);
    CHECK(s.steadiness > 0.99);
    CHECK(s.burst_count == 20 && s.in_burst && s.total == 20);
    e.clear();
    r.tick(1000 + 19 * 200 + 600, e);
    CHECK(e.empty());
    r.tick(1000 + 19 * 200 + 701, e);
    CHECK(e.size() == 1 && e[0].type == 2 && e[0].count == 20 && std::abs(e[0].duration_ms - 3800) < 1);
}
static void edges() {
    std::vector<Window> w(2);
    w[0] = {1, 100, 100, 200, 200, false};  // in front
    w[1] = {2, 50, 150, 400, 300, false};
    auto p = platforms(w, 10, true);
    // window 2's top edge is cut by window 1: 50..100 and 300..450
    CHECK(p.size() == 3);
    if (p.size() == 3) CHECK(p[0].window == 1 && p[0].w == 200 && p[1].x == 50 && p[1].w == 50 && p[2].x == 300 && p[2].w == 150);
    CHECK(platforms(w, 60, true).size() == 2);
}

int main(int n, char** a) {
    rhythm();
    edges();
    std::printf("%d good, %d bad\n", good, bad);
    const std::string what = n > 1 ? a[1] : "";
    if (what.empty()) return bad != 0;
    std::printf("platform %s\n", version().c_str());
    for (int i = 0; i < InputCount; i++) {
        const int c = availability(i);
        std::printf("input %d: %d %s\n", i, c, c ? last_text().c_str() : "");
    }
    if (what == "real") {
        std::printf("windows_start %d coverage %d\n", windows_start(20, [](const WindowsEvent& e) { std::printf("  event v%d +%zu -%zu ~%zu\n", e.version, e.added.size(), e.removed.size(), e.moved.size()); }), windows_coverage());
        wait_ms(400);
        WindowsState s;
        const int c = windows_read(s);
        std::printf("read %d, desktop %g %g %g %g, %zu windows\n", c, s.desktop.x, s.desktop.y, s.desktop.w, s.desktop.h, s.list.size());
        for (auto& w : s.list) {
            std::string app;
            window_text(w.id, false, app);
            std::printf("  %.0f  %g %g %g %g game %d app %s\n", w.id, w.x, w.y, w.w, w.h, w.game, app.c_str());
        }
        for (auto& p : platforms(s.list, 40, true)) std::printf("  edge of %.0f: %g %g w %g\n", p.window, p.x, p.y, p.w);
    }
    if (what == "lights" || what == "die") {
        for (int l = 0; l < 3; l++) {
            const int c = light_available(l);
            std::printf("light %d: %d %s now %d\n", l, c, c ? last_text().c_str() : "", light_get(l));
            if (c) continue;
            const bool was = light_get(l);
            std::printf("  set %d", light_set(l, !was));
            wait_ms(400);
            std::printf(" reads %d (was %d)\n", light_get(l), was);
            if (n > 2) std::system(a[2]);  // a look from outside
        }
        if (what == "die") {
            if (n > 2) std::system(a[2]);
            std::fflush(stdout);
#ifdef _WIN32
            *(volatile int*)nullptr = 1;
#endif
            std::abort();
        }
        std::printf("release %d\n", lights_release());
        wait_ms(400);
        if (n > 2) std::system(a[2]);
    }
    shutdown();
    return bad != 0;
}
