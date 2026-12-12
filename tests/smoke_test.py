#!/usr/bin/env python3
"""End-to-end smoke test for trj-protocol init.sh and SessionStart/Stop hooks."""

import json
import os
import subprocess
import tempfile

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def run(cmd, cwd, env=None, input_text=None):
    return subprocess.run(
        cmd,
        cwd=cwd,
        env=env,
        input=input_text,
        capture_output=True,
        text=True,
    )


def main():
    with tempfile.TemporaryDirectory() as tmp:
        assert run(["git", "init"], tmp).returncode == 0
        run(["git", "config", "user.email", "test@example.com"], tmp)
        run(["git", "config", "user.name", "Test"], tmp)
        with open(os.path.join(tmp, "app.py"), "w") as f:
            f.write("print('v1')\n")
        run(["git", "add", "."], tmp)
        assert run(["git", "commit", "-m", "init"], tmp).returncode == 0

        # 1. init.sh --hooks
        res = run(["bash", os.path.join(REPO_ROOT, "init.sh"), "--hooks"], tmp)
        assert res.returncode == 0, res.stderr
        assert os.path.exists(os.path.join(tmp, "_TRJ", "JOURNAL.md"))
        with open(os.path.join(tmp, ".claude", "settings.local.json")) as f:
            cfg = json.load(f)
        assert "SessionStart" in cfg["hooks"] and "Stop" in cfg["hooks"]

        # 2. SessionStart
        env = os.environ.copy()
        env["CLAUDE_PROJECT_DIR"] = tmp
        sid = f"smoke_{os.getpid()}"
        s_res = run(
            ["bash", os.path.join(REPO_ROOT, "hooks", "session_start.sh")],
            tmp,
            env=env,
            input_text=json.dumps({"session_id": sid}),
        )
        assert s_res.returncode == 0, s_res.stderr
        assert "[trj] Recent journal entries" in s_res.stdout

        # 3. Modify repo without updating JOURNAL.md -> Stop hook must exit 2
        with open(os.path.join(tmp, "app.py"), "w") as f:
            f.write("print('v2')\n")
        st1 = run(
            ["bash", os.path.join(REPO_ROOT, "hooks", "stop_check.sh")],
            tmp,
            env=env,
            input_text=json.dumps({"session_id": sid, "stop_hook_active": False}),
        )
        assert st1.returncode == 2, f"Expected exit 2, got {st1.returncode}: {st1.stderr}"

        # 4. Update JOURNAL.md -> Stop hook must exit 0
        with open(os.path.join(tmp, "_TRJ", "JOURNAL.md"), "a") as f:
            f.write("\n## 2026-12-13 02:00 · 001 · Update app\nUpdated app.py.\n")
        st2 = run(
            ["bash", os.path.join(REPO_ROOT, "hooks", "stop_check.sh")],
            tmp,
            env=env,
            input_text=json.dumps({"session_id": sid, "stop_hook_active": False}),
        )
        assert st2.returncode == 0, f"Expected exit 0, got {st2.returncode}: {st2.stderr}"

    print("ALL_SMOKE_TESTS_PASSED")


if __name__ == "__main__":
    main()
