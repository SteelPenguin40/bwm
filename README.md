# bwm

A dynamic tiling window manager for X11 in the style of [dwm](https://dwm.suckless.org/), written in
[Blood](https://github.com/anomalyco/blood). It speaks the X11 protocol itself: no Xlib, no XCB, only libc.

**Early version.** It passes its tests on a virtual display and runs on a real two-monitor desktop.

The look is dwm's default with its blue swapped for red, and white text.

## Features

- Master and stack tiling, monocle and floating layouts, with optional gaps
- Nine tags per monitor, and several monitors through RandR
- A bar with tags, layout, window title and status text (`xsetroot -name "text"`)
- Focus follows the mouse. Super + left drag moves a window, Super + right drag resizes it
- Fullscreen, dialogs, window rules and the basic EWMH hints

## Build and run

Needs Blood 0.0.26 and Clang.

    ./apply                  # check the settings and build
    exec /path/to/bwm        # last line of ~/.xinitrc

## Make it yours

Everything is in one commented file, [`src/config.blood`](src/config.blood): colours, sizes, tags, keys,
window rules and programs to start. Edit it, run `./apply`, press Super+Shift+R. Your windows stay open.
A mistake is reported with its line number and the old bwm is kept.

## Keys

| Key | Action |
|---|---|
| Super+Return, Super+d | terminal (`$TERMINAL`), rofi |
| Super+j / k | focus next / previous |
| Super+h / l | shrink / grow the master column |
| Super+i / o | more / fewer master windows |
| Super+Shift+Return | make the focused window master |
| Super+t / m, Super+Shift+f | tile, monocle, floating layout |
| Super+Shift+t, Super+Shift+Space | previous layout, float this window |
| Super+f, Super+b | fullscreen, toggle bar |
| Super+1..9, Super+0 | view a tag, view all |
| Super+Shift+1..9 | send the window to a tag |
| Super+Tab | previous tag |
| Super+comma / period | other monitor (with Shift: send the window) |
| Super+q | close window |
| Super+Shift+r, Super+Shift+e | load a rebuilt bwm, quit |

## Limits

- The bar uses core X fonts, so it shows only ASCII. Other characters appear as `?`
- No system tray, and no reserved space for docks or other bars
- X11 only

## Tests

    blood test .
    tests/xvfb.sh            # real windows on a private virtual display

## Licence

MIT
