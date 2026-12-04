FROM alpine:3.20
LABEL org.opencontainers.image.source="https://github.com/xmsu7m-art/crane-xray"

# Xray v26.11.9, sha256 b651f7e1d9966ee2c1b1ee1bf8b52c72771824d3065dce96bbc8bcc19ed95f82 (verified against GitHub release digest)
COPY Xray-linux-64.zip /tmp/xray.zip
RUN apk add --no-cache unzip ca-certificates nginx \
 && unzip -o /tmp/xray.zip -d /usr/local/bin xray \
 && chmod +x /usr/local/bin/xray \
 && rm -f /tmp/xray.zip \
 && apk del unzip

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh && mkdir -p /www && echo "OK" > /www/index.html

ENV PORT=8080 WS_PATH=/tk-rail
EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
