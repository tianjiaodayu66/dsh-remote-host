#!/bin/bash
rm -rf /tmp/.dsh/profiles && mkdir -p /tmp/.dsh
PORT="${PORT:-7860}" python3 -c "
import os
from http.server import HTTPServer,BaseHTTPRequestHandler
class H(BaseHTTPRequestHandler):
 def do_GET(self):
  self.send_response(200);self.end_headers();self.wfile.write(b'DSH Remote Host running')
 def log_message(self,*a): pass
HTTPServer(('0.0.0.0',int(os.environ.get('PORT','7860'))),H).serve_forever()
" &
export DSH_HOME=/tmp/.dsh HOME=/tmp DSH_COMMAND=/opt/dsh-remote/bin/dsh DSH_REMOTE_AUTOSTART=0
if [ -n "$REG_TOKEN" ]; then curl -fsSL https://dsh.r2049.cn/app/install.sh -o /tmp/dsh-install.sh && bash /tmp/dsh-install.sh --token "$REG_TOKEN" || true; fi; cat /tmp/.dsh/dsh-remote-install.log 2>/dev/null || true; cat /tmp/.dsh/profiles/web/.plugin-manager/logs/*/pnpm.log 2>/dev/null | tail -50 || true
while true; do
  /opt/dsh-remote/bin/dsh --profile web || true
  echo "dsh exited, restart in 5s"; sleep 5
done
