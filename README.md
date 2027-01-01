# bwm

A dynamic tiling window manager for X11 in the style of [dwm](https://dwm.suckless.org/), written in
[Blood](https://github.com/anomalyco/blood). It speaks the X11 protocol itself: no Xlib, no XCB, only libc.

**Early version.** It passes its tests on a virtual display and runs on a real two-monitor desktop.

The look is dwm's default with its blue swapped for red, and white text.

![bwm tiling three terminals that show its own source files](screenshot.png)

## Features

- dwm's default behaviour: master and stack tiling, monocle and floating layouts, nine tags per monitor
- Dragged windows snap to screen edges. A tiled window floats only after a firm pull
- dwm's mouse clicks on the bar, and its marks for occupied tags, urgent and floating windows
- Size hints, window rules, dialogs, fullscreen and several monitors through RandR
- Restart in place: change the settings without closing your windows
- Optional gaps, bar at the top or bottom, and status text with `xsetroot -name "text"`

## Build and run

Needs Blood 0.0.26 and Clang.

    make                     # check, test, build and install to ~/.config/bwm/bwm
    exec ~/.config/bwm/bwm   # last line of ~/.xinitrc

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
| Super+Shift+1..9, Super+Shift+0 | send the window to a tag, or keep it on all |
| Super+Tab | previous tag |
| Super+comma / period | other monitor (with Shift: send the window) |
| Super+q | close window |
| Super+Shift+r, Super+Shift+e | load a rebuilt bwm, quit |

## Mouse

| Where | Action |
|---|---|
| Window | Super + left drag moves, right drag resizes, middle click floats or tiles |
| Tag | left: view, right: view as well. With Super: send the window, or keep it there as well |
| Layout sign | left: previous layout, right: monocle |
| Title, status text | middle: make main window, open a terminal |

## Limits

- The bar uses core X fonts, so it shows only ASCII. Other characters appear as `?`
- No system tray, and no reserved space for docks or other bars
- X11 only

## Tests

    blood test .
    tests/xvfb.sh            # real windows on a private virtual display

## Licence

Copyright (C) 2026 Patrick Risher

bwm is free software: you can redistribute it and/or modify it under the terms of the GNU General Public
License as published by the Free Software Foundation, either version 3 of the License, or (at your option)
any later version. It comes with no warranty. See [LICENSE](LICENSE) for the full text.

To use bwm in a closed-source product, ask me about a separate licence.

Versions before this change were released under the MIT licence.
