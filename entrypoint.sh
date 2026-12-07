#!/usr/bin/env bash
set -euo pipefail

: "${WALLET:?WALLET env var required (e.g. ETH:0x...)}"

POOL="${POOL:-rx.unmineable.com:3333}"
WORKER="${WORKER:-render-$(hostname)}"
THREADS="${THREADS:-1}"
RANDOMX_MODE="${RANDOMX_MODE:-light}"
COIN="${COIN:-monero}"
TLS="${TLS:-0}"

if [[ "$TLS" == "1" ]]; then
    TLS_JSON=true
else
    TLS_JSON=false
fi

cat > /tmp/xmrig.json <<EOF
{
  "api": { "id": null, "worker-id": null },
  "http": { "enabled": false, "host": "127.0.0.1", "port": 0, "access-token": null, "restricted": true },
  "autosave": false,
  "background": false,
  "colors": false,
  "title": false,
  "randomx": { "init": -1, "init-avx2": -1, "mode": "${RANDOMX_MODE}", "1gb-pages": false, "rdmsr": false, "wrmsr": false, "cache_qos": false, "numa": false, "scratchpad_prefetch_mode": 1 },
  "cpu": { "enabled": true, "huge-pages": false, "huge-pages-jit": false, "hw-aes": null, "priority": null, "memory-pool": false, "yield": true, "max-threads-hint": 100, "asm": true, "argon2-impl": null, "cn/0": false, "cn-lite/0": false },
  "opencl": { "enabled": false },
  "cuda": { "enabled": false },
  "pools": [ {
    "algo": null,
    "coin": "${COIN}",
    "url": "${POOL}",
    "user": "${WALLET}.${WORKER}",
    "pass": "x",
    "rig-id": null,
    "nicehash": false,
    "keepalive": true,
    "enabled": true,
    "tls": ${TLS_JSON},
    "tls-fingerprint": null,
    "daemon": false,
    "socks5": null,
    "self-select": null,
    "submit-to-origin": false
  } ],
  "print-time": 30,
  "health-print-time": 60,
  "dmi": false,
  "retries": 5,
  "retry-pause": 5,
  "syslog": false,
  "tls": { "enabled": false },
  "dns": { "ipv6": false, "ttl": 30 },
  "user-agent": null,
  "verbose": 0,
  "watch": false,
  "pause-on-battery": false,
  "pause-on-active": false
}
EOF

python3 /opt/forge/health.py &
HEALTH_PID=$!

xmrig --config /tmp/xmrig.json --threads "${THREADS}" --no-color &
MINER_PID=$!

trap 'kill -TERM "$MINER_PID" "$HEALTH_PID" 2>/dev/null || true' TERM INT

wait -n "$MINER_PID" "$HEALTH_PID"
kill -TERM "$MINER_PID" "$HEALTH_PID" 2>/dev/null || true
wait || true
