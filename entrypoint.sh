#!/bin/bash
set -e

mkdir -p /config/.wine /workspace/results
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1

Xvfb :1 -screen 0 1280x800x24 -ac +extension GLX +render -noreset >/tmp/xvfb.log 2>&1 &
sleep 1

export DISPLAY=:1
openbox >/tmp/openbox.log 2>&1 &
tint2 >/tmp/tint2.log 2>&1 &
x11vnc -display :1 -forever -shared -nopw -rfbport 5900 >/tmp/x11vnc.log 2>&1 &
websockify --web=/usr/share/novnc 3001 localhost:5900 >/tmp/novnc.log 2>&1 &

echo "SPDBV desktop ready at http://127.0.0.1:3001/vnc.html?autoconnect=1"
exec tail -f /dev/null
