# TASK_001_auth-timeout

## Goal
Add a 5s request timeout and 1 retry on 502/504 in `src/auth/client.py` so login does not hang indefinitely.

## Steps
1. Add `timeout=5.0` and retry helper in `src/auth/client.py`.
2. Add unit test for timeout/502 retry in `tests/test_auth_client.py`.

## Acceptance Criteria
- [ ] `pytest tests/test_auth_client.py` passes.
- [ ] No new dependencies added.

## Constraints
- Do not touch `src/auth/tokens.py` or `.env`.
