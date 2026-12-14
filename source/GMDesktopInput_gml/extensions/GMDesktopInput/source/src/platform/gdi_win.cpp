// Windows.
//   Typing    a WH_GETMESSAGE hook on the thread of the game's own window: it sees that window's messages and nothing else.
//   Trackpad  raw input from precision touchpads (HID usage page 0x0D, usage 0x05) on a thread with a hidden window. Windows has no
//             pressure stages, so TrackpadPressure is NotSupported.
//   Windows   EnumWindows, which goes from front to back, with the frames as DWM draws them (without the invisible borders).
//   Lights    IOCTL_KEYBOARD_SET_INDICATORS to every keyboard: only the lamps change, the locks stay as they are.
//   Lid       no Windows laptop tells its lid angle in a common way.
#include "gdi_core.h"

#include <windows.h>
#include <winioctl.h>
#include <dwmapi.h>
#include <hidsdi.h>

#include <algorithm>
#include <atomic>
#include <map>
#include <mutex>
#include <thread>

namespace gdi::plat {
namespace {

std::string narrow(const wchar_t* w) {
    const int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr, nullptr);
    if (n <= 1) return {};
    std::string s((size_t)n - 1, '\0');
    WideCharToMultiByte(CP_UTF8, 0, w, -1, s.data(), n, nullptr, nullptr);
    return s;
}
int fail_os(const char* what) { return fail(Failed, std::string(what) + " failed (" + std::to_string(GetLastError()) + ")"); }

// ------------------------------------------------------------------------------------------------ the game's window

std::atomic<HWND> g_forced{nullptr};

BOOL CALLBACK find_proc(HWND h, LPARAM lp) {
    DWORD pid = 0;
    GetWindowThreadProcessId(h, &pid);
    if (pid != GetCurrentProcessId() || GetWindow(h, GW_OWNER)) return TRUE;
    wchar_t cls[64] = {};
    GetClassNameW(h, cls, 64);
    const bool gm = wcscmp(cls, L"YYGameMakerYY") == 0;
    auto* best = reinterpret_cast<HWND*>(lp);
    if (gm || (!*best && IsWindowVisible(h))) *best = h;
    return gm ? FALSE : TRUE;
}
HWND game_window() {
    if (const HWND f = g_forced; f && IsWindow(f)) return f;
    static std::atomic<HWND> known{nullptr};  // asked from several threads
    HWND found = known;
    if (found && IsWindow(found)) return found;
    found = nullptr;
    EnumWindows(find_proc, (LPARAM)&found);
    known = found;
    return found;
}
bool in_game(HWND h) {
    const HWND g = game_window();
    return g && (h == g || IsChild(g, h));
}

// ------------------------------------------------------------------------------------------------ typing

HHOOK g_hook = nullptr;

bool counts(WPARAM key) {  // keys that write or do something, not the ones held beside them
    switch (key) {
        case VK_SHIFT: case VK_LSHIFT: case VK_RSHIFT: case VK_CONTROL: case VK_LCONTROL: case VK_RCONTROL: case VK_MENU: case VK_LMENU:
        case VK_RMENU: case VK_LWIN: case VK_RWIN: case VK_CAPITAL: case VK_NUMLOCK: case VK_SCROLL: return false;
        default: return true;
    }
}
LRESULT CALLBACK hook_proc(int code, WPARAM removed, LPARAM lp) {
    if (code == HC_ACTION && removed == PM_REMOVE) {
        const MSG* m = reinterpret_cast<const MSG*>(lp);
        // bit 30: the key was already down, so this is the keyboard repeating it
        if ((m->message == WM_KEYDOWN || m->message == WM_SYSKEYDOWN) && !(m->lParam & (1 << 30)) && counts(m->wParam) && in_game(m->hwnd))
            on_key(typing_now() - (double)(DWORD)(GetTickCount() - m->time));
    }
    return CallNextHookEx(nullptr, code, removed, lp);
}

// ------------------------------------------------------------------------------------------------ touchpad

std::thread g_pad_thread;
HWND g_pad_window = nullptr;

struct PadDevice {
    struct Finger {
        USHORT link = 0;
        LONG x0 = 0, x1 = 1, y0 = 0, y1 = 1, p0 = 0, p1 = 0;
        bool has_x = false, has_y = false;
    };
    std::vector<BYTE> parsed;
    std::vector<Finger> fingers;
    // a report can carry fewer fingers than there are: the count comes with the first one
    int wait = 0;
    std::vector<Touch> got;
};
std::map<HANDLE, PadDevice> g_pads;  // only on the touchpad thread

bool is_touchpad(HANDLE device) {
    RID_DEVICE_INFO info{};
    info.cbSize = sizeof(info);
    UINT size = sizeof(info);
    return GetRawInputDeviceInfoW(device, RIDI_DEVICEINFO, &info, &size) != (UINT)-1 && info.dwType == RIM_TYPEHID && info.hid.usUsagePage == 0x0D &&
           info.hid.usUsage == 0x05;
}
bool has_touchpad() {
    UINT n = 0;
    if (GetRawInputDeviceList(nullptr, &n, sizeof(RAWINPUTDEVICELIST)) == (UINT)-1 || n == 0) return false;
    std::vector<RAWINPUTDEVICELIST> list(n);
    n = GetRawInputDeviceList(list.data(), &n, sizeof(RAWINPUTDEVICELIST));
    if (n == (UINT)-1) return false;
    for (UINT i = 0; i < n; i++)
        if (list[i].dwType == RIM_TYPEHID && is_touchpad(list[i].hDevice)) return true;
    return false;
}

PadDevice& pad_device(HANDLE h) {
    const auto it = g_pads.find(h);
    if (it != g_pads.end()) return it->second;
    PadDevice& d = g_pads[h];
    UINT size = 0;
    GetRawInputDeviceInfoW(h, RIDI_PREPARSEDDATA, nullptr, &size);
    d.parsed.resize(size);
    if (size == 0 || GetRawInputDeviceInfoW(h, RIDI_PREPARSEDDATA, d.parsed.data(), &size) == (UINT)-1) {
        d.parsed.clear();
        return d;
    }
    const auto pp = reinterpret_cast<PHIDP_PREPARSED_DATA>(d.parsed.data());
    HIDP_CAPS caps{};
    if (HidP_GetCaps(pp, &caps) != HIDP_STATUS_SUCCESS || caps.NumberInputValueCaps == 0) return d;
    std::vector<HIDP_VALUE_CAPS> values(caps.NumberInputValueCaps);
    USHORT n = caps.NumberInputValueCaps;
    if (HidP_GetValueCaps(HidP_Input, values.data(), &n, pp) != HIDP_STATUS_SUCCESS) return d;
    std::map<USHORT, PadDevice::Finger> by_link;
    for (USHORT i = 0; i < n; i++) {
        const auto& v = values[i];
        const USAGE u = v.IsRange ? v.Range.UsageMin : v.NotRange.Usage;
        auto& f = by_link[v.LinkCollection];
        if (v.UsagePage == 1 && u == 0x30) { f.has_x = true; f.x0 = v.LogicalMin; f.x1 = v.LogicalMax; }
        if (v.UsagePage == 1 && u == 0x31) { f.has_y = true; f.y0 = v.LogicalMin; f.y1 = v.LogicalMax; }
        if (v.UsagePage == 0x0D && u == 0x30) { f.p0 = v.LogicalMin; f.p1 = v.LogicalMax; }
    }
    for (auto& [link, f] : by_link)
        if (f.has_x && f.has_y && f.x1 > f.x0 && f.y1 > f.y0) {
            f.link = link;
            d.fingers.push_back(f);
        }
    return d;
}

void pad_report(PadDevice& d, BYTE* report, ULONG size) {
    const auto pp = reinterpret_cast<PHIDP_PREPARSED_DATA>(d.parsed.data());
    const auto value = [&](USAGE page, USHORT link, USAGE usage, ULONG& out) {
        return HidP_GetUsageValue(HidP_Input, page, link, usage, &out, pp, reinterpret_cast<PCHAR>(report), size) == HIDP_STATUS_SUCCESS;
    };
    ULONG count = 0;
    if (!value(0x0D, 0, 0x54, count)) return;
    if (count > 0 || d.wait <= 0) {
        d.wait = (int)count;
        d.got.clear();
    }
    for (const auto& f : d.fingers) {
        if (d.wait <= 0) break;
        ULONG id = 0, x = 0, y = 0, p = 0;
        if (!value(0x0D, f.link, 0x51, id) || !value(1, f.link, 0x30, x) || !value(1, f.link, 0x31, y)) continue;
        d.wait--;
        USAGE down[16];
        ULONG n = 16;
        if (HidP_GetUsages(HidP_Input, 0x0D, f.link, down, &n, pp, reinterpret_cast<PCHAR>(report), size) != HIDP_STATUS_SUCCESS) continue;
        if (std::find(down, down + n, (USAGE)0x42) == down + n) continue;  // the finger has left
        Touch t;
        t.id = (int)id;
        t.x = (double)((LONG)x - f.x0) / (f.x1 - f.x0);
        t.y = (double)((LONG)y - f.y0) / (f.y1 - f.y0);
        if (f.p1 > f.p0 && value(0x0D, f.link, 0x30, p)) t.pressure = std::clamp((double)((LONG)p - f.p0) / (f.p1 - f.p0), 0.0, 1.0);
        d.got.push_back(t);
    }
    if (d.wait > 0) return;
    // the system sends touchpads to every program that asks, so drop what isn't meant for the game
    on_touches(GetForegroundWindow() == game_window() ? d.got : std::vector<Touch>());
}

LRESULT CALLBACK pad_proc(HWND h, UINT msg, WPARAM wp, LPARAM lp) {
    if (msg == WM_INPUT) {
        UINT size = 0;
        GetRawInputData(reinterpret_cast<HRAWINPUT>(lp), RID_INPUT, nullptr, &size, sizeof(RAWINPUTHEADER));
        std::vector<BYTE> data(size);
        if (size > 0 && GetRawInputData(reinterpret_cast<HRAWINPUT>(lp), RID_INPUT, data.data(), &size, sizeof(RAWINPUTHEADER)) == size) {
            auto* raw = reinterpret_cast<RAWINPUT*>(data.data());
            if (raw->header.dwType == RIM_TYPEHID && raw->header.hDevice) {
                PadDevice& d = pad_device(raw->header.hDevice);
                if (!d.fingers.empty())
                    for (DWORD i = 0; i < raw->data.hid.dwCount; i++) pad_report(d, raw->data.hid.bRawData + i * raw->data.hid.dwSizeHid, raw->data.hid.dwSizeHid);
            }
        }
    }
    return DefWindowProcW(h, msg, wp, lp);
}

void pad_thread(HANDLE ready, bool* good) {
    WNDCLASSW c{};
    c.lpfnWndProc = pad_proc;
    c.hInstance = GetModuleHandleW(nullptr);
    c.lpszClassName = L"GMDesktopInputPad";
    RegisterClassW(&c);
    const HWND w = CreateWindowExW(0, c.lpszClassName, L"", 0, 0, 0, 0, 0, HWND_MESSAGE, nullptr, c.hInstance, nullptr);
    RAWINPUTDEVICE r{0x0D, 0x05, RIDEV_INPUTSINK, w};
    *good = w && RegisterRawInputDevices(&r, 1, sizeof(r));
    g_pad_window = w;
    const bool run = *good;
    SetEvent(ready);  // `good` is gone after this
    MSG m;
    while (run && GetMessageW(&m, nullptr, 0, 0) > 0) DispatchMessageW(&m);
    r.dwFlags = RIDEV_REMOVE;
    r.hwndTarget = nullptr;
    if (run) RegisterRawInputDevices(&r, 1, sizeof(r));
    if (w) DestroyWindow(w);
    UnregisterClassW(c.lpszClassName, c.hInstance);
    g_pads.clear();
}

// ------------------------------------------------------------------------------------------------ windows

struct Listing {
    std::vector<Window>* out;
    HWND game;
};
BOOL CALLBACK list_proc(HWND h, LPARAM lp) {
    auto& l = *reinterpret_cast<Listing*>(lp);
    if (!IsWindowVisible(h) || IsIconic(h)) return TRUE;
    const LONG_PTR style = GetWindowLongPtrW(h, GWL_STYLE), ex = GetWindowLongPtrW(h, GWL_EXSTYLE);
    const bool game = h == l.game, caption = (style & WS_CAPTION) == WS_CAPTION;
    if (!game) {
        // helpers without a title bar, and windows the mouse goes through: tooltips, overlays, menus
        if (!caption && (ex & (WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE))) return TRUE;
        if (ex & WS_EX_TRANSPARENT) return TRUE;
        BYTE alpha = 255;
        DWORD how = 0;
        if ((ex & WS_EX_LAYERED) && GetLayeredWindowAttributes(h, nullptr, &alpha, &how) && (how & LWA_ALPHA) && alpha == 0) return TRUE;
        DWORD cloaked = 0;  // on another virtual desktop, or a store app that sleeps
        if (SUCCEEDED(DwmGetWindowAttribute(h, DWMWA_CLOAKED, &cloaked, sizeof(cloaked))) && cloaked) return TRUE;
        wchar_t cls[64] = {};
        GetClassNameW(h, cls, 64);
        for (const wchar_t* shell : {L"Progman", L"WorkerW", L"Shell_TrayWnd", L"Shell_SecondaryTrayWnd"})
            if (wcscmp(cls, shell) == 0) return TRUE;
    }
    RECT r{};
    if (FAILED(DwmGetWindowAttribute(h, DWMWA_EXTENDED_FRAME_BOUNDS, &r, sizeof(r))) && !GetWindowRect(h, &r)) return TRUE;
    if (r.right - r.left < 8 || r.bottom - r.top < 8) return TRUE;
    l.out->push_back(Window{(double)(UINT_PTR)h, (double)r.left, (double)r.top, (double)(r.right - r.left), (double)(r.bottom - r.top), game});
    return TRUE;
}

// ------------------------------------------------------------------------------------------------ lights

constexpr DWORD SetIndicators = CTL_CODE(FILE_DEVICE_KEYBOARD, 2, METHOD_BUFFERED, FILE_ANY_ACCESS);
struct Indicators {
    USHORT unit, flags;  // 1 Scroll Lock, 2 Num Lock, 4 Caps Lock
};
const int LightKey[3] = {VK_CAPITAL, VK_NUMLOCK, VK_SCROLL};
const USHORT LightBit[3] = {4, 2, 1};
HANDLE g_keyboards[16];
int g_keyboard_count = -1;
bool g_lights_held = false;
USHORT g_lights = 0;
LPTOP_LEVEL_EXCEPTION_FILTER g_old_filter = nullptr;

void open_keyboards() {
    if (g_keyboard_count >= 0) return;
    g_keyboard_count = 0;
    for (int i = 0; i < 16; i++) {
        const std::wstring path = L"\\\\?\\GLOBALROOT\\Device\\KeyboardClass" + std::to_wstring(i);
        const HANDLE h = CreateFileW(path.c_str(), 0, FILE_SHARE_READ | FILE_SHARE_WRITE, nullptr, OPEN_EXISTING, 0, nullptr);
        if (h == INVALID_HANDLE_VALUE) continue;
        DWORD got = 0;
        Indicators now{};
        // a keyboard without lamps refuses this question
        if (DeviceIoControl(h, CTL_CODE(FILE_DEVICE_KEYBOARD, 16, METHOD_BUFFERED, FILE_ANY_ACCESS), &now, sizeof(now), &now, sizeof(now), &got, nullptr))
            g_keyboards[g_keyboard_count++] = h;
        else
            CloseHandle(h);
    }
}
void close_keyboards() {
    for (int i = 0; i < g_keyboard_count; i++) CloseHandle(g_keyboards[i]);
    g_keyboard_count = -1;
}
bool write_lights(USHORT flags) {
    bool good = false;
    for (int i = 0; i < g_keyboard_count; i++) {
        Indicators set{0, flags};
        DWORD got = 0;
        if (DeviceIoControl(g_keyboards[i], SetIndicators, &set, sizeof(set), nullptr, 0, &got, nullptr)) good = true;
    }
    return good;
}
USHORT locks() {
    USHORT f = 0;
    for (int i = 0; i < 3; i++)
        if (GetKeyState(LightKey[i]) & 1) f |= LightBit[i];
    return f;
}
// The game crashes: lamps first, then whatever the game's own crash handler does
LONG WINAPI crash_filter(EXCEPTION_POINTERS* e) {
    if (g_lights_held) write_lights(locks());
    g_lights_held = false;
    return g_old_filter ? g_old_filter(e) : EXCEPTION_CONTINUE_SEARCH;
}
// The game ends without desktop_input_shutdown
struct AtExit {
    ~AtExit() {
        if (g_lights_held) write_lights(locks());
    }
} g_at_exit;

}  // namespace

const char* name() { return "windows"; }
bool desktop() { return true; }

int available(int input) {
    switch (input) {
        case Lid: return fail(NotSupported, "Windows laptops don't tell the angle of the lid");
        case Pressure: return fail(NotSupported, "Windows touchpads have no pressure stages");
        case Touches: return has_touchpad() ? (int)Ok : fail(NotAvailable, "no precision touchpad was found");
        case Typing: return game_window() ? (int)Ok : fail(NoWindow);
        case Lights: open_keyboards(); return g_keyboard_count > 0 ? (int)Ok : fail(NotAvailable, "no keyboard with lamps was found");
        default: return Ok;
    }
}

int set_window_handle(double handle) {
    const HWND h = reinterpret_cast<HWND>((UINT_PTR)handle);
    DWORD pid = 0;
    if (h && (!IsWindow(h) || !GetWindowThreadProcessId(h, &pid) || pid != GetCurrentProcessId())) return fail(NoWindow, "the handle is not a window of this game");
    g_forced = h;
    return Ok;
}

int lid_start() { return fail(NotSupported); }
void lid_stop() {}
double lid_read() { return -1; }

int trackpad_start() {
    const HANDLE ready = CreateEventW(nullptr, TRUE, FALSE, nullptr);
    bool good = false;
    g_pad_thread = std::thread(pad_thread, ready, &good);
    WaitForSingleObject(ready, INFINITE);
    CloseHandle(ready);
    return good ? (int)Ok : fail(Failed, "the touchpad could not be registered");
}
void trackpad_stop() {
    if (!g_pad_thread.joinable()) return;
    PostThreadMessageW(GetThreadId(g_pad_thread.native_handle()), WM_QUIT, 0, 0);
    g_pad_thread.join();
    g_pad_window = nullptr;
}

int typing_start() {
    const HWND h = game_window();
    if (!h) return fail(NoWindow);
    g_hook = SetWindowsHookExW(WH_GETMESSAGE, hook_proc, nullptr, GetWindowThreadProcessId(h, nullptr));
    return g_hook ? (int)Ok : fail_os("SetWindowsHookEx");
}
void typing_stop() {
    if (g_hook) UnhookWindowsHookEx(g_hook);
    g_hook = nullptr;
}
double typing_now() { return (double)GetTickCount64(); }

int windows_coverage() { return CoverAll; }
int windows_list(std::vector<Window>& out, Rect& desktop) {
    Listing l{&out, game_window()};
    EnumWindows(list_proc, (LPARAM)&l);
    desktop = {(double)GetSystemMetrics(SM_XVIRTUALSCREEN), (double)GetSystemMetrics(SM_YVIRTUALSCREEN), (double)GetSystemMetrics(SM_CXVIRTUALSCREEN),
               (double)GetSystemMetrics(SM_CYVIRTUALSCREEN)};
    return Ok;
}
int window_text(double id, bool title, std::string& out) {
    const HWND h = reinterpret_cast<HWND>((UINT_PTR)id);
    if (!IsWindow(h)) return fail(InvalidArgument, "unknown window");
    wchar_t text[1024] = {};
    if (title) {
        GetWindowTextW(h, text, 1024);
        out = narrow(text);
        return Ok;
    }
    DWORD pid = 0, size = 1024;
    GetWindowThreadProcessId(h, &pid);
    const HANDLE p = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
    if (!p) return fail_os("OpenProcess");
    const BOOL got = QueryFullProcessImageNameW(p, 0, text, &size);
    CloseHandle(p);
    if (!got) return fail_os("QueryFullProcessImageName");
    out = narrow(text);
    const size_t slash = out.find_last_of('\\');
    if (slash != std::string::npos) out.erase(0, slash + 1);
    const size_t dot = out.find_last_of('.');
    if (dot != std::string::npos) out.erase(dot);
    return Ok;
}

int light_available(int) { return available(Lights); }
bool light_get(int light) { return ((g_lights_held ? g_lights : locks()) & LightBit[light]) != 0; }
int light_set(int light, bool on) {
    if (!g_lights_held) {
        g_lights = locks();
        static bool watching = false;
        if (!watching) g_old_filter = SetUnhandledExceptionFilter(crash_filter);
        watching = true;
    }
    const USHORT next = on ? (USHORT)(g_lights | LightBit[light]) : (USHORT)(g_lights & ~LightBit[light]);
    if (!write_lights(next)) return fail_os("IOCTL_KEYBOARD_SET_INDICATORS");
    g_lights = next;
    g_lights_held = true;
    return Ok;
}
int lights_release() {
    if (!g_lights_held) return Ok;
    g_lights_held = false;
    return write_lights(locks()) ? (int)Ok : fail_os("IOCTL_KEYBOARD_SET_INDICATORS");
}

void shutdown() {
    close_keyboards();
    g_forced = nullptr;
}

}  // namespace gdi::plat
