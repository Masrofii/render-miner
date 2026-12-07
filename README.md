# render-miner

XMRig in a Render Docker web service, with a tiny HTTP healthcheck so Render keeps the process alive.

## Wallet format

The container mines RandomX (Monero algorithm) through UnMineable and pays out in the coin named at the front of `WALLET`:

```
WALLET=ETH:0x175062B239EcBCf52bD4B227F6d49950a93876c6
WORKER=render-forge
```

That pays out ETH to the 0x address. `ETH` can be swapped for any UnMineable payout ticker (e.g. `DOGE:`, `LTC:`, `SOL:`).

## Deploy

1. Push this repo to GitHub.
2. Render dashboard -> New -> Web Service -> Docker -> pick the repo.
3. Plan: Free or Starter. Add the env vars from `render.yaml`.
4. Deploy. The service listens on `$PORT` and serves `GET /`.

## Free tier limits

- 0.1 CPU, 512 MB RAM: `RANDOMX_MODE=light`, `THREADS=1`.
- Free web services sleep after ~15 min without inbound traffic. Ping `https://<service>.onrender.com/` every 10 minutes from an external cron (cron-job.org, GitHub Actions) to keep it awake.
- Render does not offer GPU instances; CPU RandomX only.

## Keepalive via GitHub Actions

```yaml
name: keepalive
on:
  schedule:
    - cron: "*/10 * * * *"
jobs:
  ping:
    runs-on: ubuntu-latest
    steps:
      - run: curl -fsS https://YOUR-SERVICE.onrender.com/ > /dev/null
```
