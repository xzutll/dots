#!/usr/bin/env python3
"""Hyprland-style window behaviour for sway (stdlib only, no i3ipc needed).

- decoration.active_opacity 0.9 / inactive_opacity 0.7
- fullscreen windows and the "opaque-media" rule (mpv|gimp*) stay at 1.0
- dwindle-like layout: the focused tiled window is split along its longer
  side, so the next window opens to its right (wide) or below it (tall)
"""
import json
import os
import re
import socket
import struct
import subprocess

ACTIVE_OPACITY = 0.9
INACTIVE_OPACITY = 0.7
OPAQUE = re.compile(r"^(mpv|gimp.*)$")

MAGIC = b"i3-ipc"
HEADER = struct.Struct("=6sII")
RUN_COMMAND, SUBSCRIBE, GET_TREE = 0, 2, 4


class IPC:
    def __init__(self, path):
        self.sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.sock.connect(path)

    def _read(self, n):
        buf = b""
        while len(buf) < n:
            chunk = self.sock.recv(n - len(buf))
            if not chunk:
                raise ConnectionError("sway IPC socket closed")
            buf += chunk
        return buf

    def recv(self):
        _, length, _ = HEADER.unpack(self._read(HEADER.size))
        return json.loads(self._read(length))

    def send(self, msg_type, payload=""):
        data = payload.encode()
        self.sock.sendall(HEADER.pack(MAGIC, len(data), msg_type) + data)
        return self.recv()


def socket_path():
    path = os.environ.get("SWAYSOCK")
    if path:
        return path
    return subprocess.check_output(["sway", "--get-socketpath"], text=True).strip()


def walk(node, parent=None):
    """Yield (view, parent) for every window in the tree."""
    children = node.get("nodes", []) + node.get("floating_nodes", [])
    if node.get("type") in ("con", "floating_con") and not children and "pid" in node:
        yield node, parent
    for child in children:
        yield from walk(child, node)


def app_name(view):
    return view.get("app_id") or (view.get("window_properties") or {}).get("class") or ""


class WindowRules:
    def __init__(self, cmd):
        self.cmd = cmd
        self.applied = {}  # con_id -> opacity we last set

    def refresh(self, split=False):
        tree = self.cmd.send(GET_TREE)
        commands, seen = [], set()
        for view, parent in walk(tree):
            con_id = view["id"]
            seen.add(con_id)

            if view.get("fullscreen_mode") or OPAQUE.match(app_name(view)):
                opacity = 1.0
            elif view.get("focused"):
                opacity = ACTIVE_OPACITY
            else:
                opacity = INACTIVE_OPACITY
            if self.applied.get(con_id) != opacity:
                commands.append(f"[con_id={con_id}] opacity {opacity}")
                self.applied[con_id] = opacity

            if split and view.get("focused"):
                commands.extend(self.dwindle(view, parent))

        for gone in set(self.applied) - seen:
            del self.applied[gone]
        if commands:
            results = self.cmd.send(RUN_COMMAND, "; ".join(commands))
            if not all(r.get("success") for r in results):
                self.applied.clear()  # a window vanished mid-update; resync next time

    @staticmethod
    def dwindle(view, parent):
        if (view["type"] == "floating_con" or view.get("fullscreen_mode")
                or parent is None or parent.get("layout") in ("stacked", "tabbed")):
            return []
        rect = view["rect"]
        layout = "splith" if rect["width"] > rect["height"] else "splitv"
        if parent.get("layout") == layout:
            return []
        return [f"[con_id={view['id']}] {layout}"]


def main():
    path = socket_path()
    cmd, events = IPC(path), IPC(path)
    rules = WindowRules(cmd)

    events.send(SUBSCRIBE, json.dumps(["window", "workspace"]))
    rules.refresh(split=True)
    while True:
        event = events.recv()
        change = event.get("change")
        if "container" in event:  # window event
            if change in ("focus", "new", "close", "fullscreen_mode", "floating", "move"):
                rules.refresh(split=(change == "focus"))
        elif change in ("focus", "init", "empty", "move"):  # workspace event
            rules.refresh()


if __name__ == "__main__":
    try:
        main()
    except (ConnectionError, KeyboardInterrupt):
        pass
