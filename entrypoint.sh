#!/bin/sh
set -e
PORT="${PORT:-8080}"
WS_PATH="${WS_PATH:-/tk-rail}"
if [ -z "$UUID" ]; then echo "UUID env required" >&2; exit 1; fi
mkdir -p /tmp/nginx/client_body /tmp/nginx/proxy /tmp/nginx/fastcgi /tmp/nginx/uwsgi /tmp/nginx/scgi
cat > /tmp/xray.json <<EOF
{"log":{"loglevel":"warning"},"inbounds":[{"listen":"127.0.0.1","port":8082,"protocol":"vless","settings":{"clients":[{"id":"$UUID"}],"decryption":"none"},"streamSettings":{"network":"ws","wsSettings":{"path":"$WS_PATH"}}}],"outbounds":[{"protocol":"freedom"}]}
EOF
cat > /tmp/nginx/nginx.conf <<EOF
pid /tmp/nginx/nginx.pid;
error_log stderr warn;
worker_processes 1;
events { worker_connections 256; }
http {
  access_log off;
  client_body_temp_path /tmp/nginx/client_body;
  proxy_temp_path /tmp/nginx/proxy;
  fastcgi_temp_path /tmp/nginx/fastcgi;
  uwsgi_temp_path /tmp/nginx/uwsgi;
  scgi_temp_path /tmp/nginx/scgi;
  server {
    listen $PORT;
    location = $WS_PATH {
      proxy_pass http://127.0.0.1:8082;
      proxy_http_version 1.1;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection "upgrade";
      proxy_set_header Host \$host;
      proxy_read_timeout 86400s;
      proxy_send_timeout 86400s;
    }
    location / { return 200 "OK\n"; }
  }
}
EOF
/usr/local/bin/xray run -config /tmp/xray.json &
exec nginx -c /tmp/nginx/nginx.conf -p /tmp/nginx -g 'daemon off;'
