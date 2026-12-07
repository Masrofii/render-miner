FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ARG XMRIG_VER=6.22.0

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl ca-certificates python3 tini bash \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL -o /tmp/xmrig.tar.gz \
        "https://github.com/xmrig/xmrig/releases/download/v${XMRIG_VER}/xmrig-${XMRIG_VER}-linux-static-x64.tar.gz" \
    && tar -xzf /tmp/xmrig.tar.gz -C /usr/local/bin --strip-components=1 \
    && chmod +x /usr/local/bin/xmrig \
    && rm /tmp/xmrig.tar.gz

COPY entrypoint.sh /opt/forge/entrypoint.sh
COPY health.py /opt/forge/health.py
RUN chmod +x /opt/forge/entrypoint.sh

EXPOSE 10000
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/forge/entrypoint.sh"]
