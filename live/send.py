#!/usr/bin/env python3
"""Sends orders to the running game through the git branch. This is what Claude runs from the chat.

    python3 live/send.py '{"do":"revive","who":"ghosts"}' '{"do":"say","text":"You owe me."}'

THE REPOSITORY IS PUBLIC: never put a player's name in an order. Use "everyone", "ghosts" or "host".
"""
import json, subprocess, sys, time, uuid
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
QUEUE = REPO / "live/queue.jsonl"


def main():
    actions = [json.loads(a) for a in sys.argv[1:]]
    if not actions or not all(isinstance(a, dict) and "do" in a for a in actions):
        sys.exit(__doc__)
    for a in actions:
        if a.get("who", "everyone") not in ("everyone", "ghosts", "host") or "to" in a:
            sys.exit('No names in a public repository: "who" is everyone, ghosts or host.')
    now = time.time()
    old = [l for l in (QUEUE.read_text().splitlines() if QUEUE.exists() else []) if l and now - json.loads(l)["at"] < 3600]
    QUEUE.write_text("\n".join(old + [json.dumps({"id": uuid.uuid4().hex[:12], "at": round(now), "actions": actions})]) + "\n")
    git = lambda *a: subprocess.run(["git", "-C", str(REPO), *a], check=True)
    git("add", str(QUEUE))
    git("commit", "--quiet", "-m", "Live order: " + ", ".join(a["do"] for a in actions), "--", str(QUEUE))
    git("push", "--quiet", "-u", "origin", "HEAD")
    print("Sent. The game acts on it within about 20 seconds.")


if __name__ == "__main__":
    main()
