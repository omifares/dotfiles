#!/usr/bin/env python3
"""Waybar modules for DriftWM 0.19+; share a short-lived per-display IPC cache."""
import fcntl
import json
import os
from pathlib import Path
import subprocess
import sys
import time

def ipc(*args):
    reply = json.loads(subprocess.check_output(
        ["driftwm", "msg", "--json", *args], timeout=2, stderr=subprocess.DEVNULL
    ))
    return reply.get("Ok", {})

def get_state():
    runtime = Path(os.environ["XDG_RUNTIME_DIR"]) / (
        "bellatrix-driftwm-" + os.environ["WAYLAND_DISPLAY"]
    )
    runtime.mkdir(mode=0o700, exist_ok=True)
    cache = runtime / "bar-status.json"
    with (runtime / "bar-status.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if cache.exists():
            try:
                cached = json.loads(cache.read_text())
                if 0 <= time.monotonic() - cached["timestamp"] < 0.8:
                    return cached["state"]
            except (OSError, ValueError, KeyError):
                pass
        state = ipc("state").get("State", {})
        # Canvas windows report is_focused directly. Fullscreen and pinned
        # windows live in separate IPC arrays; resolve their focused ID.
        if not any(w.get("is_focused") for w in state.get("windows", [])):
            try:
                state["_focused"] = ipc("focus").get("Focused")
            except (OSError, ValueError, subprocess.SubprocessError):
                pass
        fd = os.open(cache, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
        with os.fdopen(fd, "w") as out:
            json.dump({"timestamp":time.monotonic(),"state":state}, out)
        return state

def describe(state, mode, name=""):
    if mode == "bookmark":
        active = str(state.get("active_bookmark")) == name
        return {"text":name,"class":"active" if active else "inactive",
                "tooltip":f"Bookmark {name}" + (" (active)" if active else "")}
    if mode == "layout":
        return {"text":str(state.get("layout_short") or "?").upper(),
                "tooltip":str(state.get("layout") or "Keyboard layout")}
    windows = state.get("windows", [])
    focused = next((w for w in windows if w.get("is_focused")), None)
    if not focused and state.get("_focused"):
        selection = state["_focused"]
        candidates = windows + state.get("fullscreen", []) + state.get("pinned", [])
        focused = next((w for w in candidates if w.get("id") == selection.get("id")), selection)
    if focused:
        app = focused.get("app_id") or "Application"
        title = focused.get("title") or app
        return {"text":title,"tooltip":f"{app}\n{title}","class":"focused"}
    return {"text":"Canvas","tooltip":"No focused window","class":"empty"}

if __name__ == "__main__":
    mode = sys.argv[1]
    name = sys.argv[2] if len(sys.argv) > 2 else ""
    try:
        state = get_state()
    except (OSError, ValueError, KeyError, subprocess.SubprocessError):
        state = {}
    print(json.dumps(describe(state, mode, name), ensure_ascii=False))
