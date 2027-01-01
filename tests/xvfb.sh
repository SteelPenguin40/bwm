#!/bin/bash
# Copyright (C) 2026 Patrick Risher
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Runs bwm on a private virtual display and checks what real windows do. Shell, because it only
# drives other programs. Needs Xvfb, xterm, xdotool, xwininfo, xprop, xrandr and ImageMagick.
set -u
cd "$(dirname "$0")/.." || exit 1
shots=${1:-/tmp}
Xvfb :99 -screen 0 1920x600x24 -ac -noreset >/dev/null 2>&1 & xs=$!
trap 'kill $xs 2>/dev/null; rm -rf "$fake"' EXIT
export DISPLAY=:99 TERMINAL="xterm -fa monospace"
unset XAUTHORITY
# A stand-in, so the test shows autostart works without touching the real input method.
fake=$(mktemp -d); printf '#!/bin/sh\necho x >>"%s/started"\n' "$fake" >"$fake/fcitx5"; chmod +x "$fake/fcitx5"
export PATH="$fake:$PATH"
sleep 1
xrandr --setmonitor L 960/250x600/150+0+0 screen; xrandr --setmonitor R 960/250x600/150+960+0 none
./bwm & wm=$!
sleep 1
bad=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3', got '$2'"; bad=1; fi; }
key() { xdotool key --clearmodifiers "$1"; sleep 0.4; }
geo() { [ -n "$1" ] && [ "$1" != 0x0 ] && timeout 3 xwininfo -id "$1" | awk '/Absolute upper-left X/{x=$4} /Absolute upper-left Y/{y=$4} /Width/{w=$2} /Height/{h=$2} END{print x","y","w"x"h}'; }
active() { xprop -root _NET_ACTIVE_WINDOW | awk '{print $NF}'; }
count() { xprop -root _NET_CLIENT_LIST | grep -o 0x | wc -l; }
onscreen() { local x; x=$(geo "$1"); if [ -z "$x" ]; then echo missing; elif [ "${x%%,*}" -ge 0 ]; then echo yes; else echo no; fi; }

xdotool mousemove 300 300
ok "second manager refused" "$(./bwm 2>&1)" "bwm: another window manager is running"
key super+Return; sleep 0.8; a=$(active)
ok "terminal opens" "$(count)" 1
key super+Return; sleep 0.8; b=$(active)
key super+Return; sleep 0.8; c=$(active)
ok "three windows" "$(count)" 3
ok "windows differ" "$([ "$a" != "$b" ] && [ "$b" != "$c" ] && echo yes)" yes
echo "     a=$(geo "$a") b=$(geo "$b") c=$(geo "$c")"
import -window root "$shots/bwm-tile.png"
under=$(active); key super+j; xdotool click 1; sleep 0.3; ok "click focuses" "$(active)" "$under"
xev -event button >"$fake/xev" 2>/dev/null & sleep 0.8; v=$(active); key super+j; xdotool mousemove 200 400; sleep 0.2; key super+j
xdotool click 1; sleep 0.4; ok "and the program gets the click" "$(grep -c ButtonPress "$fake/xev")" 1
xdotool windowfocus "$v"; kill %xev 2>/dev/null; sleep 0.5; xdotool mousemove 300 300; sleep 0.2; c=$(active)
before=$(geo "$c"); key super+l
ok "ratio changes" "$([ "$before" != "$(geo "$c")" ] && echo yes)" yes
key super+j; ok "focus moves" "$([ "$(active)" != "$c" ] && echo yes)" yes
f=$(active); key super+shift+Return; ok "zoom makes it master" "$(geo "$f" | cut -d, -f1)" 0
key super+2; ok "empty tag hides windows" "$(onscreen "$a")$(onscreen "$b")$(onscreen "$c")" nonono
ok "nothing focused" "$(active)" 0x0
key super+Tab; ok "last view brings them back" "$(onscreen "$a")$(onscreen "$b")$(onscreen "$c")" yesyesyes
f=$(active); key super+shift+3; ok "send to tag 3 hides it" "$(onscreen "$f")" no
key super+3; ok "and it is there" "$(onscreen "$f")" yes
key super+1
key super+m; ok "monocle fills" "$(geo "$(active)" | awk -F'[,x]' '{print ($1 == 0 && $3 > 940) ? "yes" : "no"}')" yes
key super+t
f=$(active); key super+f; sleep 0.3
ok "fullscreen" "$(geo "$f")" 0,0,960x600
key super+f
f=$(active); key super+shift+period; sleep 0.3
ok "send to right monitor" "$([ "$(geo "$f" | cut -d, -f1)" -ge 960 ] && echo yes)" yes
key super+period; ok "focus follows monitor" "$(active)" "$f"
xdotool mousemove 1300 300; sleep 0.2
xdotool keydown super mousedown 1; sleep 0.2; xdotool mousemove 1350 340; sleep 0.2; xdotool mouseup 1 keyup super; sleep 0.3
ok "drag floats and moves it" "$(geo "$f" | cut -d, -f1)" 1010
import -window root "$shots/bwm-two.png"
drag() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool keydown super mousedown "$5"; sleep 0.2; xdotool mousemove "$3" "$4"; sleep 0.2; xdotool mouseup "$5" keyup super; sleep 0.3; }
pixel() { import -window root png:- | magick - -format "%[hex:p{$1,$2}]" info:; }
drag 1350 340 1310 340 1; ok "snaps to the left edge" "$(geo "$f" | cut -d, -f1)" 960
drag 1310 340 1310 322 1; ok "snaps under the bar" "$(geo "$f" | cut -d, -f2)" 19
drag 1310 340 1370 400 1; ok "pulls away from the edges" "$(geo "$f" | cut -d, -f1)" 1020
s1=$(geo "$f" | cut -d, -f3); drag 1370 400 1300 340 3; ok "right drag resizes" "$([ "$s1" != "$(geo "$f" | cut -d, -f3)" ] && echo yes)" yes
xdotool keydown super click 2 keyup super; sleep 0.4; ok "middle click tiles it again" "$(geo "$f" | cut -d, -f1,2)" 960,19
tiled=$(geo "$f"); drag 1370 340 1385 350 1; ok "a small tug leaves a tile alone" "$(geo "$f")" "$tiled"
drag 1370 340 1470 400 1; ok "a firm pull floats it" "$(geo "$f" | cut -d, -f1)" 1060
xdotool mousemove $((960 + 18 + 5)) 8 click 3; sleep 0.4; ok "right click adds tag 2" "$(pixel 992 16)$(pixel 974 16)" D8121BD8121B
xdotool click 3; sleep 0.4; ok "and removes it" "$(pixel 992 16)" 222222
xdotool keydown super click 1 keyup super; sleep 0.4; ok "super+click sends to tag 2" "$(onscreen "$f")" no
key super+2; ok "where it is" "$(onscreen "$f")" yes
xdotool mousemove 1300 300; sleep 0.3; key super+shift+0; key super+5; ok "on every tag" "$(onscreen "$f")" yes
key super+shift+1; key super+1
sign() { import -window root -crop 30x19+1122+0 png:- | magick - -format "%#" info:; }
p0=$(sign); xdotool mousemove $((960 + 9 * 18 + 5)) 8 click 3; sleep 0.4; p1=$(sign); xdotool click 1; sleep 0.4
ok "right click on the sign changes it, left click goes back" "$([ "$p0" != "$p1" ] && [ "$p0" = "$(sign)" ] && echo yes)" yes
u=$(xprop -root _NET_CLIENT_LIST | grep -oE '0x[0-9a-f]+' | grep -v "$f" | tail -1)
xdotool mousemove 300 300; sleep 0.3; key super+1; u=$(active); xdotool mousemove 1500 8; sleep 0.2; xdotool click 1; sleep 0.3
xdotool set_window --urgency 1 "$u"; sleep 0.4; ok "urgent window flips its tag" "$(pixel 14 16)" FFFFFF
xdotool set_window --urgency 0 "$u"; sleep 0.3; ok "and calms down" "$(pixel 14 16)" D8121B
xdotool mousemove 1300 300; sleep 0.2
xdotool mousemove $((960 + 18 + 5)) 8 click 1; sleep 0.4; ok "click on tag 2" "$(onscreen "$f")" no
xdotool mousemove $((960 + 5)) 8 click 1; sleep 0.4; ok "click on tag 1" "$(onscreen "$f")" yes
before=$(geo "$(active)"); key super+space; ok "Super+space is left for the input method" "$(geo "$(active)")" "$before"
key super+comma; h=$(active); key super+shift+4
g1=$(geo "$f"); key super+2; xdotool mousemove 1300 590; sleep 0.2; xdotool mousemove 300 300; sleep 0.3; key super+Return; sleep 0.8; e=$(active)
ok "empty monitor is picked by the mouse" "$(geo "$e" | cut -d, -f1)" 0
key super+q; sleep 0.4; key super+1
n=$(count); list=$(xprop -root _NET_CLIENT_LIST)
key super+shift+r; sleep 1.2
ok "restart keeps the process" "$(kill -0 $wm && echo yes)" yes
ok "autostart runs once, not again on restart" "$(grep -c x "$fake/started")" 1
ok "restart keeps every window" "$(count)" "$n"
ok "restart keeps the order" "$(xprop -root _NET_CLIENT_LIST)" "$list"
ok "restart keeps the floating place" "$(geo "$f")" "$g1"
ok "restart keeps hidden tags hidden" "$(onscreen "$h")" no
xdotool mousemove 300 300; sleep 0.2; key super+4; ok "and shows them on their tag" "$(onscreen "$h")" yes; key super+1
xdotool mousemove 1350 340; sleep 0.3; xdotool mousemove 1360 350; sleep 0.3
n=$(count); key super+q; sleep 0.5; ok "close" "$(count)" $((n - 1))
xdotool mousemove 300 300
xterm -fa monospace -geometry 40x10 -class Pavucontrol & sleep 1; ok "rule floats" "$(geo "$(active)" | cut -d, -f3 | cut -dx -f1 | awk '{print ($1<400)?"yes":"no"}')" yes
for i in $(seq 12); do xterm -fa monospace & done; sleep 3; ok "burst of windows" "$(count)" $((n + 12))
pkill -P $$ xterm; sleep 2; ok "burst closes, still alive" "$(kill -0 $wm && echo yes)" yes
xsetroot -name "hello status" 2>/dev/null || xprop -root -f WM_NAME 8s -set WM_NAME "hello status"; sleep 0.3
import -window root "$shots/bwm-end.png"
key super+shift+e; sleep 0.5; kill -0 $wm 2>/dev/null; ok "quits" "$?" 1
wait $wm; ok "clean exit" "$?" 0
for w in $(xdotool search --class xterm 2>/dev/null); do ok "window back on screen" "$(onscreen "$w")" yes; done
exit $bad
