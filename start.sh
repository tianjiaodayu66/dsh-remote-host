#!/bin/bash
mkdir -p /tmp/.dsh
PORT="${PORT:-7860}" python3 -c "
import os
from http.server import HTTPServer,BaseHTTPRequestHandler
class H(BaseHTTPRequestHandler):
 def do_GET(self):
  self.send_response(200);self.end_headers();self.wfile.write(b'DSH Remote Host running')
 def log_message(self,*a): pass
HTTPServer(('0.0.0.0',int(os.environ.get('PORT','7860'))),H).serve_forever()
" &
export DSH_HOME=/tmp/.dsh HOME=/tmp
if [ -n "$DSH_REMOTE_REGISTRATION_TOKEN" ]; then curl -fsSL https://dsh.r2049.cn/app/install.sh -o /tmp/dsh-install.sh && bash /tmp/dsh-install.sh --token "$DSH_REMOTE_REGISTRATION_TOKEN" || true; fi
while true; do
  /opt/dsh-remote/bin/dsh --profile web || true
  echo "dsh exited, restart in 5s"; sleep 5
done
