# crane-xray

Personal Xray (VLESS + WebSocket) container image for Crane Cloud deployment.
nginx fronts the public port: the WS path proxies to Xray, other paths return 200 OK.
Set env `UUID` (required), `PORT` (default 8080), `WS_PATH` (default /tk-rail).
