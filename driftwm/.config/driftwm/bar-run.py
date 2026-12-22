#!/usr/bin/env python3
"""Own a single Waybar per Wayland socket; restart it when theme CSS is replaced."""
import fcntl
import os
from pathlib import Path
import signal
import subprocess
import time


def identity(path):
    try:
        st = path.stat()
        return st.st_dev, st.st_ino, st.st_mtime_ns
    except FileNotFoundError:
        return None


def stop_child(child):
    if child is not None and child.poll() is None:
        child.terminate()
        try:
            child.wait(timeout=3)
        except subprocess.TimeoutExpired:
            child.kill()
            child.wait()


def main():
    base = Path(os.environ["XDG_RUNTIME_DIR"])
    display = os.environ["WAYLAND_DISPLAY"]
    socket = base / display
    session = identity(socket)
    if session is None:
        raise SystemExit("Wayland socket not found")
    runtime = base / ("bellatrix-driftwm-" + display)
    runtime.mkdir(mode=0o700, exist_ok=True)
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "driftwm"
    css = runtime / "bar.css"
    pidfile = runtime / "waybar.pid"
    stopped = False

    def quit_session(*_):
        nonlocal stopped
        stopped = True

    signal.signal(signal.SIGTERM, quit_session)
    signal.signal(signal.SIGINT, quit_session)
    signal.signal(signal.SIGHUP, quit_session)
    with (runtime / "bar-run.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return
        child = None
        last_css = None
        failures = 0
        retry_at = 0.0
        started_at = 0.0
        try:
            with (runtime / "waybar.log").open("w", buffering=1) as log:
                while not stopped and identity(socket) == session:
                    current_css = identity(css)
                    now = time.monotonic()
                    if current_css is not None and current_css != last_css:
                        stop_child(child)
                        child = None
                        last_css = current_css
                        failures = 0
                        retry_at = 0.0
                        print("Theme changed; restarting Waybar", file=log)
                    if child is not None and child.poll() is not None:
                        print(f"Waybar exited with code {child.returncode}", file=log)
                        child = None
                        pidfile.unlink(missing_ok=True)
                        failures = failures + 1 if now - started_at < 10 else 1
                        retry_at = now + 2
                        if failures >= 3:
                            print("Three quick crashes; waiting for next theme rebuild", file=log)
                    if (child is None and last_css is not None and failures < 3
                            and now >= retry_at and not stopped):
                        try:
                            child = subprocess.Popen(
                                ["waybar", "-c", str(config / "bar.json"), "-s", str(css)],
                                stdout=log, stderr=subprocess.STDOUT,
                            )
                            started_at = time.monotonic()
                            pidfile.write_text(f"{child.pid}\n")
                        except OSError as exc:
                            print(f"Cannot start Waybar: {exc}", file=log)
                            failures += 1
                            retry_at = now + 2
                    time.sleep(0.25)
        finally:
            stop_child(child)
            pidfile.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
