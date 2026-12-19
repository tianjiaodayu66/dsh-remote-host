FROM node:24-bookworm-slim
RUN apt-get update && apt-get install -y curl ca-certificates tar gzip python3 && rm -rf /var/lib/apt/lists/*
ENV DSH_REMOTE_AUTOSTART=0 DSH_HOME=/tmp/.dsh HOME=/tmp
RUN mkdir -p /tmp/.dsh && curl -fsSL https://dsh.r2049.cn/app/install.sh -o /tmp/install.sh && bash /tmp/install.sh || true
COPY start.sh /start.sh
RUN chmod +x /start.sh
EXPOSE 7860
CMD ["/start.sh"]
