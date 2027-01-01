#!/bin/sh
# Regenerate the README screenshot: bwm tiling three terminals on a private virtual display.
# The terminals only print files from this repository. Never run a shell prompt, htop, ps, ls or
# neofetch here: they put the host name, user name and running programs in a public image.
set -eu
cd "$(dirname "$0")/.."
OUT=${1:-screenshot.png}
fake=$(mktemp -d)
XPID= BPID= TERMS=
trap 'kill $TERMS $BPID $XPID 2>/dev/null || true; rm -rf "$fake"' EXIT
# A stand-in, so bwm's autostart does not touch the real input method.
printf '#!/bin/sh\n' >"$fake/fcitx5"; chmod +x "$fake/fcitx5"
export PATH="$fake:$PATH"
Xvfb :77 -screen 0 1920x1080x24 -nolisten tcp >/dev/null 2>&1 & XPID=$!
sleep 1.5
kill -0 "$XPID"   # stop if :77 was taken, so no other display is ever captured
export DISPLAY=:77
./bwm >/dev/null 2>&1 & BPID=$!
sleep 1
show() {
	xterm -T "$1" -fa "DejaVu Sans Mono" -fs 13 -bg "#111111" -fg "#eeeeee" \
		-e sh -c 'printf "\033[?25l"; head -n "$1" "$2"; exec sleep 60' sh "$2" "$1" >/dev/null 2>&1 &
	TERMS="$TERMS $!"
	sleep 1
}
show package.blood 20
show src/layout.blood 24
show src/config.blood 48
sleep 1
import -window root -strip "$OUT"
echo "wrote $OUT"
