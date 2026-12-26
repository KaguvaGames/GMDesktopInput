# GMDesktopInput

Unusual inputs every computer already has, for GameMaker: the angle of a MacBook's lid, how hard the trackpad is pressed, the
rhythm of the player's typing, the windows of the desktop as platforms to stand on, and the keyboard's lock lights as three small
lamps. Functions start with **`desktop_input_`**. No device to buy, no permission to ask for.

| Input | Windows 10+ | macOS 11+ | Linux (X11) | Linux (Wayland, through XWayland) |
|---|---|---|---|---|
| Lid angle | – | MacBooks with the sensor | – | – |
| Trackpad pressure, click stages | – | Force Touch trackpads | – | – |
| Trackpad fingers | precision touchpads | trackpads, Magic Trackpad | touchpads, if the player is in the group `input` | same as X11 |
| Typing rhythm | yes | yes | yes | yes |
| Windows of the desktop | all | all | all | **only X11 programs** |
| Lock lights | Caps, Num, Scroll | Caps Lock | Caps, Num, Scroll | – |

On **Android, iOS and HTML5** the same functions exist and answer `NotSupported`, so a game can keep its calls.
Ask first with `desktop_input_is_available(input)`; `desktop_input_get_availability(input)` and `desktop_input_last_error()` say why not.

## When to use it

**A good choice for:**

- Playful experiments on computers: heroes on the edges of real windows, or a train driven by typing rhythm.
- Desktop pets that need to know where other windows are.

**Better with something else:**

- Main controls of a game: use the keyboard, mouse or gamepad functions, since most of these inputs need certain hardware.
- Transparent or click-through game windows: use GMWindow. This one only tells where other windows are.
- Games that depend on a MacBook's lid or trackpad pressure: we have never tested them on a real MacBook.

## Quick start

```gml
// the lid
if (desktop_input_is_available(DesktopInput.LidAngle))
    desktop_input_lid_start(1, function(_e) { cave_open = clamp((_e.angle - 60) / 50, 0, 1); });

// the trackpad: stage 0 not pressed, 1 clicked, 2 deep
desktop_input_trackpad_start(function(_e) { if (_e.stage == 2) strong_attack(); });
var _fingers = desktop_input_trackpad_get_touches().touches;    // [{ id, x, y, pressure }], 0 to 1

// the rhythm of typing: a pause of 700 ms ends a burst
desktop_input_typing_start(700, function(_e)
{
    if (_e.type == DesktopInputTypingType.BurstEnded) show_debug_message($"{_e.count} keys, {_e.steadiness * 100} % steady");
});
train_speed = desktop_input_typing_get().keys_per_second;

// the windows of the desktop, 60 looks a second
desktop_input_windows_start(60, function(_e)
{
    platforms = desktop_input_windows_get_platforms(26, false).platforms;   // [{ window, x, y, width }] in desktop pixels
});

// the lock lights
desktop_input_light_set(DesktopInputLight.ScrollLock, true);
desktop_input_lights_release();     // as the keyboard wants them; also done at the end of the game
```

Everything stops by itself at the end of the game, or with `desktop_input_shutdown()`. Every function that can fail returns a
`DesktopInputError`. All functions: [spec.gmidl](source/GMDesktopInput_gml/extensions/GMDesktopInput/source/spec.gmidl).

**Without the hardware:** `desktop_input_test_mode(DesktopInput.LidAngle, true)` and then `desktop_input_test_lid(80)` put a
made-up lid in its place, on every computer. There is one for each input, so you can build the whole game on a desktop PC.

## Privacy

- **Typing:** the extension listens only to the keys the system sends to the game's own window. What is typed in other programs
  never reaches it. It looks at the *time* of a press and nothing else: which key it was is neither kept nor given to the game, not
  even in the callback. At most the times of the last 24 presses are in memory.
- **Windows:** the list has places, sizes and the order, nothing else. `desktop_input_window_get_app(id)` gives the program's name
  and `desktop_input_window_get_title(id)` the title, only when the game asks. Titles can hold private things (a document, a
  person's name): show them if you like, but don't send them anywhere. Pictures of other windows are never taken.
- Other programs' windows are only looked at. The extension never moves, closes or changes one.

## The inputs, one by one

### Lid angle (macOS)

The angle in whole degrees, 0 is shut, about 30 times a second. Apple doesn't document the sensor. What is known comes from
[LidAngleSensor](https://github.com/samhenrigold/LidAngleSensor) (Apache 2.0; no code copied).

- **Has it, as reported by that project:** MacBook Pro 16" 2019, MacBook Pro 14" and 16" from 2021 (M1 Pro/Max) on, MacBook Air
  from M2 on. Its README warns that M1 and M2 machines may not answer; its list of models has the 2021 ones. So ask
  `is_available`, which really reads the sensor, and never go by the model.
- **Doesn't:** MacBooks before 2019, MacBook Air M1, 13" MacBook Pros (M1 and M2 too), 12" MacBook, MacBook Neo, all desktop Macs.
- The Mac goes to sleep when the lid is shut: let a game use 60 to 130 degrees.
- **Mac App Store:** unknown. The functions used (IOKit's HID manager) are public and no permission is asked, but the sensor is
  undocumented, and a sandboxed game may not be allowed to open it (then `is_available` is false and nothing else happens). Nobody
  here has sent a game with it to review. For the store, don't make the lid necessary to play.

### Trackpad

- **Pressure** comes only from Force Touch trackpads (MacBooks since 2015, Magic Trackpad 2 and newer): stage 1 is the normal
  click, stage 2 the deep one, and `desktop_input_trackpad_get_pressure()` goes from 0 to 1 inside each stage. The player's own
  setting for the click's strength counts. Windows and Linux have no such stages.
- **Fingers** come while the pointer is over the game's window (macOS) or the game is in front (Windows). macOS tells about them
  only while they make a gesture: two or more fingers. Windows tells about every finger. Linux needs the player to be in the group
  `input` (`PermissionNeeded` says so); a game should not ask for that.

### Typing rhythm

`keys_per_second`, `words_per_minute` (5 keys are a word), `steadiness` (1 is a metronome), and bursts: three or more keys
without a pause longer than `pause_ms`. A held key counts once; Shift, Ctrl and Alt don't count by themselves.

### The windows of the desktop

- `desktop_input_windows_get()` lists them front to back, in desktop pixels, the same ones as `window_get_x()`. The frame is what
  the player sees, without invisible borders and shadows. Minimised and invisible windows, the taskbar, docks, menus and the
  desktop itself are left out.
- `desktop_input_windows_get_platforms(min_width, with_game)` cuts the top edges where a window in front covers them.
- **Carrying the hero:** remember the window's id it stands on, and move it by the difference of that window's `x` and `y`
  whenever `_e.moved` has the id. `DemoDesktop.take` in the demo does it in five lines.
- **A real overlay:** put the game over the whole desktop, see-through and click-through, with
  the GMWindow extension and use `with_game = false`. This extension only tells where to stand.
- At most 1400 windows and 2000 platforms come back, the front ones first.
- **Wayland:** there a program is not told about other programs' windows, on purpose, and no permission changes that. GameMaker's
  games run through XWayland and see the windows of other X11 programs only (Steam, many games, older programs; not the files
  window, not the terminal, usually not the browser). `desktop_input_windows_get_coverage()` answers `OnlyX11`. Even the places of
  those can be wrong when the desktop is scaled. Offer made-up platforms there, as the demo does.
- A locked Mac draws its desktop at 90 %, and the list then has those sizes.

### Lock lights

- **Windows, Linux:** only the lamps change. Caps Lock itself stays as it is, so typing is not disturbed.
- **macOS:** only Caps Lock has a lamp, and switching the lamp alone needs a permission (Input Monitoring). So Caps Lock itself is
  switched: letters typed in the game come as capitals meanwhile. It is put back while another program is in front.
- **They are always put back:** by `desktop_input_lights_release()`, at the end of the game and at `desktop_input_shutdown()`. When
  the game crashes or is killed, a tiny second process puts them back on Linux and macOS. On Windows a crash is covered, but not
  "End task": then the lamps are right again at the next press of any lock key.
- Many laptops have no Num or Scroll Lock lamp, and can't say so. Show the lamps on the screen too.
- Wireless keyboards with a battery often switch their lamps off by themselves. Don't blink faster than about 10 times a second.

## Demo

`source/GMDesktopInput_gml`, one tiny game per input:

- **Window Hopper:** a little hero runs along the edges of your real windows, collects stars, and rides along when you drag the
  window it stands on. The *looking glass* shows the desktop behind the game in its real size: drag the game to follow the hero.
- **Crocodile:** the lid is its mouth. Open it, wait for a fish, snap.
- **Balloon:** press to blow it up, press deep to let it fly at the size of the ring.
- **Night Train:** fast typing makes speed, an uneven rhythm breaks the glasses.
- **Three Lamps:** the keyboard's lights show a row, you repeat it.
- **Tests:** the autotest.

## What is verified

2026-12-13, GameMaker runtime 2024.14.4.268.

| | Autotest | Not checked there |
|---|---|---|
| Windows 11 (a laptop) | **315 passed, 0 failed** | |
| macOS 27 (Mac mini, locked) | **287 passed, 0 failed** | key presses and Caps Lock inside the game, a trackpad |
| Ubuntu 24.04, X11 | **310 passed, 0 failed**, and 50 / 0 with a virtual touchpad | |
| Ubuntu 24.04, XWayland (a GNOME shell inside a window) | **291 passed, 0 failed** | lamps (not available there) |
| HTML5 (headless Edge) | 49 passed, 0 failed (`NotSupported`) | |
| Android 15 (emulator) | 49 passed, 0 failed (`NotSupported`) | |
| iOS (simulator) | 49 passed, 0 failed (`NotSupported`) | |

**Tried with the real thing**

- *Windows of the desktop:* on all three systems another program opens a window, moves it, gets a system frame, is minimised and
  closes; the list followed each time. Our own window against GameMaker's numbers. 1300 made-up windows.
- *Typing:* on Windows and Linux another program presses keys through the system: each counts once, a held key counts once, Shift,
  Ctrl and Alt don't count, keys in the other program's window don't count. On macOS the same with key events made by a small
  native program (`tests/mac_events.mm`), not inside a running game.
- *Lamps:* on Windows and Linux all three were switched, looked at by another program, and put back; the locks didn't change.
  Caps Lock on the Mac with the native test. A crash with the lamps lit: put back on all three systems.
- *Fingers:* on Linux with a virtual touchpad of the kernel (two fingers, places, missing permission).

**Not tried at all**

- **The lid sensor:** no MacBook was here. Only the made-up lid is tested. Same for the Mac App Store.
- **Trackpad pressure and click stages, and fingers on a Mac:** no trackpad was here, and macOS can't make such events up.
- **Fingers on a Windows touchpad:** a precision touchpad was found and listened to, but nobody touched it during the tests.
- A real Linux touchpad, a real desktop session on Wayland, several screens with different scaling, external keyboards of many
  makers, "End task" on Windows, real phones (they only answer `NotSupported`).

## Building

`source/GMDesktopInput_gml/extensions/GMDesktopInput/source/spec.gmidl` is the API; `src/` is ours; everything in `code_gen` and
`scripts/GMDesktopInput_API` is made by extgen (`bash tools/mac/extgen.sh`, which also runs the patches in `tools/`).

| | Build | Autotest |
|---|---|---|
| Windows | `tools/windows/gdi_build.ps1` | `tools/windows/gdi_task.ps1` (with `gdi_helper.ps1`, another program that opens windows and presses keys) |
| macOS | `tools/mac/gdi_run_mac.sh` | the same script (with `gdi_helper.m`) |
| Linux | `tools/linux/gdi_build.sh` | `tools/linux/gdi_run_linux.sh`, `gdi_run_xwayland.sh` (with `gdi_helper.py`) |
| Android | `tools/windows/gdi_android.ps1`, `gdi_apk.ps1` | `gdi_apk.ps1 -Autotest` |
| iOS | `tools/mac/gdi_ios_build.sh` | `tools/mac/gdi_ios_sim.sh` |
| HTML5 | `tools/web/make_web.py` | `tools/web/run_web.sh` |

Without GameMaker: `tests/core_test.cpp` (the engine, this machine's windows, the lamps, a crash with the lamps held) and
`tests/mac_events.mm` (key presses on macOS).

GMDesktopInput: free to use, also in games you sell. Your game's credits must say "Uses GMDesktopInput by Kaguva Games". See [LICENSE](LICENSE). No third-party code.

## Support

GMDesktopInput is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.
