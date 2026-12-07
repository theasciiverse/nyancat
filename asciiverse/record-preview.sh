#!/bin/sh
# Records the catalog preview at 100x30 (hub/RECORDING.md): nyancat as av
# starts it, with no arguments, in 24-bit colour, ended by SIGTERM after
# the given seconds, then each frame's chunks joined into one event
# (cast-join-frames.py, from lavat). Needs tmux and asciinema 3.
#
#   asciiverse/record-preview.sh out/nyancat asciiverse/nyancat.cast [seconds]
set -eu
binary=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
out=$(pwd)/$2
seconds=${3:-16}
here=$(cd "$(dirname "$0")" && pwd)
home=$(mktemp -d)
session=nyancat-preview-$$
tmux="tmux -L $session"
trap '$tmux kill-server 2>/dev/null || true; rm -rf "$home"' EXIT
mkdir "$home/bin" && cp "$binary" "$home/bin/nyancat"
cd "$home"  # nothing in the recording names a local path
$tmux new-session -d -s "$session" -x 100 -y 30 -c "$home" \
  "HOME='$home' PATH='$home/bin:$PATH' TERM=xterm-256color COLORTERM=truecolor LANG=C.UTF-8 \
   asciinema rec --overwrite -q --window-size 100x30 --idle-time-limit 2 \
   --capture-env TERM,COLORTERM,LANG --title nyancat \
   --command 'timeout --foreground -s TERM $seconds nyancat' '$home/raw.cast'"
while $tmux has-session -t "$session" 2>/dev/null; do sleep 0.5; done  # asciinema ends with the timeout
python3 -I "$here/cast-join-frames.py" "$home/raw.cast" "$out"
