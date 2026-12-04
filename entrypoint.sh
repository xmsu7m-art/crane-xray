#!/bin/sh
set -e
UUID="${UUID:?UUID env var is required}"
PORT="${PORT:-8080}"
WS_PATH="${WS_PATH:-/tk-rail}"
XRAY_PORT=8082

# nginx fronts the public port: WS path -> Xray, everything else -> plain 200.
cat > /etc/nginx/nginx.conf <<EOF
worker_processes 1;
pid /tmp/nginx.pid;
error_log /dev/stderr warn;
events { worker_connections 256; }
http {
  access_log off;
  client_body_temp_path /tmp/client_body;
  proxy_temp_path /tmp/proxy;
  fastcgi_temp_path /tmp/fastcgi;
  uwsgi_temp_path /tmp/uwsgi;
  scgi_temp_path /tmp/scgi;
  server {
    listen ${PORT};
    location = ${WS_PATH} {
      proxy_pass http://127.0.0.1:${XRAY_PORT};
      proxy_http_version 1.1;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection "upgrade";
      proxy_set_header Host \$host;
      proxy_read_timeout 86400s;
      proxy_send_timeout 86400s;
    }
    location / {
      default_type text/plain;
      return 200 "OK\n";
    }
  }
}
EOF

cat > /etc/xray.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "listen": "127.0.0.1",
      "port": ${XRAY_PORT},
      "protocol": "vless",
      "settings": {
        "clients": [ { "id": "${UUID}" } ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "${WS_PATH}" }
      }
    }
  ],
  "outbounds": [ { "protocol": "freedom" } ]
}
EOF

nginx -c /etc/nginx/nginx.conf -g 'daemon off;' &
NGINX_PID=$!
trap 'kill ${NGINX_PID} 2>/dev/null || true' EXIT INT TERM
exec /usr/local/bin/xray run -c /etc/xray.json
