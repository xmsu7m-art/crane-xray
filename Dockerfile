FROM alpine:3.20
ARG TARGETARCH
RUN apk add --no-cache nginx ca-certificates curl unzip \
 && case "$TARGETARCH" in \
      amd64) ZIP=Xray-linux-64.zip; SHA=b651f7e1d9966ee2c1b1ee1bf8b52c72771824d3065dce96bbc8bcc19ed95f82 ;; \
      arm64) ZIP=Xray-linux-arm64-v8a.zip; SHA=64ed6858982a7f5eb85d88b811089063bd4f17561f4c8f44e0f1dc8e6f6430be ;; \
      *) echo "unsupported arch $TARGETARCH" >&2; exit 1 ;; \
    esac \
 && curl -fsSL -o /tmp/xray.zip "https://github.com/XTLS/Xray-core/releases/download/v26.11.9/$ZIP" \
 && echo "$SHA  /tmp/xray.zip" | sha256sum -c - \
 && unzip -o /tmp/xray.zip xray -d /usr/local/bin && chmod +x /usr/local/bin/xray && rm /tmp/xray.zip
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENV PORT=8080 WS_PATH=/tk-rail
EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
