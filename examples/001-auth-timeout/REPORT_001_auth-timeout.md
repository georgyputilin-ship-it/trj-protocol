# REPORT_001_auth-timeout

## Done
- `src/auth/client.py` — added `DEFAULT_TIMEOUT = 5.0` and single retry on HTTP 502/504.
- `tests/test_auth_client.py` — added `test_retry_on_502` and `test_timeout_raises`.

## Verification
```bash
$ pytest tests/test_auth_client.py
2 passed in 0.14s
```

## Rollback
- `git revert a1b2c3d`

## Open Questions / Risks
- Retry backoff is currently 0.5s fixed; exponential jitter deferred to `DEBT.md` (D1).
