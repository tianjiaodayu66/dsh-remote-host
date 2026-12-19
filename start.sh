#!/bin/bash
rm -rf /tmp/.dsh/profiles && mkdir -p /tmp/.dsh
export DSH_HOME=/tmp/.dsh HOME=/tmp DSH_COMMAND=/opt/dsh-remote/bin/dsh DSH_REMOTE_AUTOSTART=0
echo "REG_TOKEN set: ${REG_TOKEN:+yes}" >> /tmp/.dsh/dsh-remote-install.log
if [ -n "$REG_TOKEN" ]; then curl -fsSL https://dsh.r2049.cn/app/install.sh -o /tmp/dsh-install.sh && bash /tmp/dsh-install.sh --token "$REG_TOKEN" || true; cat /tmp/.dsh/dsh-remote-install.log 2>/dev/null || true; fi
cat > /tmp/proxy.py <<'PY'
import os,urllib.request
from http.server import BaseHTTPRequestHandler,HTTPServer
class NoRedirect(urllib.request.HTTPRedirectHandler):
 def redirect_request(self,*a,**k):return None
class H(BaseHTTPRequestHandler):
 def do_GET(self):
  if self.path=='/install-log':
   try:
    d=open('/tmp/.dsh/dsh-remote-install.log','rb').read()
   except Exception:
    d=b'no log'
   self.send_response(200);self.send_header('Content-Type','text/plain; charset=utf-8');self.send_header('Content-Length',str(len(d)));self.end_headers();self.wfile.write(d);return
  import urllib.error
  req=urllib.request.Request('http://127.0.0.1:3080'+self.path,headers={'Host':'127.0.0.1:3080','Cookie':self.headers.get('Cookie','')})
  opener=urllib.request.build_opener(NoRedirect)
  try:
   r=opener.open(req,timeout=10)
  except urllib.error.HTTPError as e:
   r=e
  except Exception:
   self.send_response(200);self.end_headers();self.wfile.write(b'DSH Remote Host running');return
  d=r.read();self.send_response(r.status)
  for k,v in r.headers.items():
   if k.lower() not in ('transfer-encoding','content-length'):self.send_header(k,v)
  self.send_header('Content-Length',str(len(d)));self.end_headers();self.wfile.write(d)
 def log_message(self,*a):pass
HTTPServer(('0.0.0.0',int(os.environ.get('PORT','7860'))),H).serve_forever()
PY
python3 /tmp/proxy.py &
while true; do
  /opt/dsh-remote/bin/dsh --profile web --no-open --trusted-host dsh-remote-host.orkestr.run || true
  echo "dsh exited, restart in 5s"; sleep 5
done
