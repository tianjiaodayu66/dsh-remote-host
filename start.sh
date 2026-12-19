#!/bin/bash
mkdir -p /data/.dsh
PORT="${PORT:-7860}" python3 -c "
import os
from http.server import HTTPServer,BaseHTTPRequestHandler
class H(BaseHTTPRequestHandler):
 def do_GET(self):
  self.send_response(200);self.end_headers();self.wfile.write(b'DSH Remote Host running')
 def log_message(self,*a): pass
HTTPServer(('0.0.0.0',int(os.environ.get('PORT','7860'))),H).serve_forever()
" &
export DSH_HOME=/data/.dsh HOME=/data
while true; do
  /opt/ds-harness-remote/bin/dsh --profile web || true
  echo "dsh exited, restart in 5s"; sleep 5
done
