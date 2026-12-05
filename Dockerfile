FROM alpine:3.19

RUN apk add --no-cache \
    chromium \
    ffmpeg \
    xvfb \
    pulseaudio \
    pulseaudio-utils \
    python3 \
    ttf-freefont \
    nss \
    freetype \
    harfbuzz \
    ca-certificates

WORKDIR /app
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh

EXPOSE 10000
CMD ["/app/start.sh"]
