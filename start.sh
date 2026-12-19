#!/bin/bash
mkdir -p /tmp/.dsh
export DSH_HOME=/tmp/.dsh HOME=/tmp DSH_COMMAND=/opt/dsh-remote/bin/dsh DSH_REMOTE_AUTOSTART=0
if [ -n "$REG_TOKEN" ]; then curl -fsSL https://dsh.r2049.cn/app/install.sh -o /tmp/dsh-install.sh && bash /tmp/dsh-install.sh --token "$REG_TOKEN" || true; fi
cat > /tmp/proxy.py <<'PY'
import os,urllib.request
from http.server import BaseHTTPRequestHandler,HTTPServer
class H(BaseHTTPRequestHandler):
 def do_GET(self):
  try:
   r=urllib.request.urlopen('http://127.0.0.1:3080'+self.path,timeout=10)
   d=r.read();self.send_response(r.status)
   for k,v in r.headers.items():
    if k.lower() not in ('transfer-encoding','content-length'):self.send_header(k,v)
   self.send_header('Content-Length',str(len(d)));self.end_headers();self.wfile.write(d)
  except Exception as e:
   self.send_response(200);self.end_headers();self.wfile.write(b'DSH Remote Host running')
 def log_message(self,*a):pass
HTTPServer(('0.0.0.0',int(os.environ.get('PORT','7860'))),H).serve_forever()
PY
python3 /tmp/proxy.py &
while true; do
  /opt/dsh-remote/bin/dsh --profile web --no-open --trusted-host dsh-remote-host.hostless.app || true
  echo "dsh exited, restart in 5s"; sleep 5
done
