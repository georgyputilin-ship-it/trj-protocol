# DEBT

| ID | Item | Why deferred | Trigger / When |
|---|---|---|---|
| D1 | Add exponential backoff + jitter for auth retries | Single 0.5s retry covers current 502 spikes | When auth RPS > 50/s |
