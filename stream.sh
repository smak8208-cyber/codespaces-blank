#!/bin/bash
CHROME_BIN=$(find /home/codespace/.cache/ms-playwright -name "chrome" -type f | head -n 1)

while true; do
  pkill -f Xvfb || true
  pkill -f pulseaudio || true
  pkill -f chrome || true
  sleep 1

  pulseaudio -D --exit-idle-time=-1
  pactl load-module module-virtual-sink sink_name=v1
  pactl set-default-sink v1

  Xvfb :99 -screen 0 1280x720x24 -ac &
  export DISPLAY=99
  sleep 4

  $CHROME_BIN \
    --display=:99 \
    --no-sandbox \
    --disable-gpu \
    --disable-dev-shm-usage \
    --autoplay-policy=no-user-gesture-required \
    --kiosk \
    --window-size=1280,720 \
    "https://sseplus.netlify.app/sse-tv" &

  sleep 8

  ffmpeg -use_wallclock_as_timestamps 1 -thread_queue_size 1024 -f x11grab -video_size 1280x720 -framerate 24 -i :99.0 \
    -use_wallclock_as_timestamps 1 -thread_queue_size 1024 -f pulse -i v1.monitor \
    -c:v libx264 -preset ultrafast -tune zerolatency -b:v 2500k -maxrate 2500k -bufsize 5000k \
    -pix_fmt yuv420p -g 48 -max_interleave_delta 0 \
    -c:a aac -b:a 128k -ar 44100 -async 1 \
   -f flv "rtmp://a.rtmp.youtube.com/live2/sfkx-ss5c-dm1p-ba75-543d"

  echo "Stream interrupted -- restarting in 3 seconds..."
  sleep 3
done
