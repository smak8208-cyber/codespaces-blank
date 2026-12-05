#!/bin/sh

# 1. Render health check server on port 10000
python3 -m http.server 10000 &

# 2. Continuous auto-reconnect broadcast loop (tuned for 512MB RAM)
while true; do
  pkill -f Xvfb || true
  pkill -f pulseaudio || true
  pkill -f chromium || true
  sleep 1

  pulseaudio -D --exit-idle-time=-1
  pactl load-module module-virtual-sink sink_name=v1
  pactl set-default-sink v1

  Xvfb :99 -screen 0 854x480x16 -ac &
  export DISPLAY=:99
  sleep 3

  mkdir -p /tmp/chrome-profile

  SUB="sseplus"
  DOM="netlify.app"
  PATH_SEG="sse-tv"
  TARGET_URL="https://${SUB}.${DOM}/${PATH_SEG}"

  chromium-browser \
    --display=:99 \
    --user-data-dir=/tmp/chrome-profile \
    --no-first-run \
    --no-default-browser-check \
    --no-sandbox \
    --disable-gpu \
    --disable-dev-shm-usage \
    --disable-software-rasterizer \
    --js-flags="--max-old-space-size=256" \
    --autoplay-policy=no-user-gesture-required \
    --kiosk \
    --window-size=854,480 \
    "$TARGET_URL" &

  sleep 8

  RTMP_HOST="a.rtmp.youtube.com"
  RTMP_OUT="rtmp://${RTMP_HOST}/live2/${YOUTUBE_STREAM_KEY}"

  ffmpeg -thread_queue_size 512 -f x11grab -video_size 854x480 -framerate 24 -i :99.0 \
    -thread_queue_size 512 -f pulse -i v1.monitor \
    -c:v libx264 -preset ultrafast -b:v 1200k -minrate 1200k -maxrate 1200k -bufsize 2400k \
    -pix_fmt yuv420p -g 48 -keyint_min 48 -sc_threshold 0 \
    -c:a aac -b:a 96k -ar 44100 \
    -f flv "$RTMP_OUT"

  echo "Stream interrupted — restarting in 3 seconds..."
  sleep 3
done
