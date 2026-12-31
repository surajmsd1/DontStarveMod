#!/usr/bin/env python3
"""Plays a whole evening with Claude Live: real live/bridge.py, real git remote, the mod's real files, a pretend game (tests/live_game.lua).
Run from the mod folder:  python3 tests/live_test.py"""
import json, os, shutil, socket, stat, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
tmp = Path(tempfile.mkdtemp(prefix="live-test-"))
sock = socket.socket(); sock.bind(("127.0.0.1", 0)); port = sock.getsockname()[1]; sock.close()

FAKE_CLAUDE = """#!/usr/bin/env python3
import json, sys
text = sys.stdin.read()
assert "Notes that may help" in text and "health 100%" in text, text
print(json.dumps({"structured_output": {"say": "Fake answer.", "actions": [
    {"do": "give", "who": "asker", "prefab": "log", "count": 3}, {"do": "spawn", "who": "asker", "prefab": "deerclops"}, {"do": "lua", "code": "error()"}]}}))
"""


def script(name, body):
    p = tmp / f"{name}.sh"
    p.write_text("#!/bin/bash\nset -e\ncd " + str(tmp / "work") + "\n" + body + "\n")
    p.chmod(p.stat().st_mode | stat.S_IXUSR)


def git(*a, cwd):
    subprocess.run(["git", "-c", "init.defaultBranch=main", *a], cwd=cwd, check=True, capture_output=True)


toy = tmp / "work" / "toy"
(toy / "scripts/toy").mkdir(parents=True)
(toy / "modinfo.lua").write_text('name = "Toy"\nversion = "1"\nlive_id = "toy"\n')
(toy / "modmain.lua").write_text('GLOBAL.rawset(GLOBAL, "TOY", GLOBAL.require("toy/value"))\n')
(toy / "scripts/toy/value.lua").write_text('return "one" -- it\'s "quoted"\\n\n')
shutil.copytree(HERE / "claude-live", tmp / "work/claude-live")
(tmp / "work/live").mkdir()
shutil.copy(HERE / "live/bridge.py", tmp / "work/live"); shutil.copy(HERE / "live/send.py", tmp / "work/live")
(tmp / "mods").mkdir()
shutil.copytree(toy, tmp / "mods/Toy"); shutil.copytree(HERE / "claude-live", tmp / "mods/Live")
(tmp / "mods/Lookout/scripts").mkdir(parents=True)  # the guide's notes, without the rest of that mod
(tmp / "mods/Lookout/modinfo.lua").write_text('name = "Lookout"\nversion = "1"\n')
shutil.copytree(HERE / "scripts/guide", tmp / "mods/Lookout/scripts/guide")

git("init", "--bare", str(tmp / "remote.git"), cwd=tmp)
git("init", cwd=tmp / "work")
for k, v in (("user.name", "Test"), ("user.email", "test@example.com"), ("commit.gpgsign", "false")):
    git("config", k, v, cwd=tmp / "work")
git("remote", "add", "origin", str(tmp / "remote.git"), cwd=tmp / "work")
git("add", "-A", cwd=tmp / "work"); git("commit", "-m", "First", cwd=tmp / "work"); git("push", "-u", "origin", "HEAD", cwd=tmp / "work")
# the host's own copy of the repository: the helper runs from here and never sees the other folder
git("clone", str(tmp / "remote.git"), str(tmp / "hostcopy"), cwd=tmp)

push = "git add -A; git commit -qm '{0}'; git push -q"
script("two", "echo 'return require(\"toy/fresh\")' > toy/scripts/toy/value.lua; echo 'return \"two\"' > toy/scripts/toy/fresh.lua; " + push.format("Toys say two"))
script("syntax", "echo 'return return' > toy/scripts/toy/value.lua; " + push.format("Oops"))
script("crash", "echo 'error(\"boom\")' > toy/scripts/toy/value.lua; " + push.format("Looks fine to me"))
script("one", "git checkout -q HEAD~4 -- toy 2>/dev/null || true; cp ../mods/Toy/scripts/toy/value.lua toy/scripts/toy/value.lua; rm -f toy/scripts/toy/fresh.lua; " + push.format("Back to one"))
script("order", """python3 live/send.py '{"do":"revive","who":"ghosts"}' '{"do":"say","text":"You owe me."}'""")
bin_ = tmp / "bin"; bin_.mkdir(); (bin_ / "claude").write_text(FAKE_CLAUDE); (bin_ / "claude").chmod(0o755)

env = {k: v for k, v in os.environ.items() if not k.startswith("ANTHROPIC")}
env["PATH"] = f"{bin_}:{env['PATH']}"
out = open(tmp / "bridge.log", "w")
helper = subprocess.Popen([sys.executable, "live/bridge.py", "--port", str(port), "--mods", str(tmp / "mods"), "--every", "1"], cwd=tmp / "hostcopy", env=env, stdin=subprocess.PIPE, stdout=out, stderr=out)
script("stop", f"kill {helper.pid}")
try:
    code = subprocess.run(["lua5.1", "tests/live_game.lua", str(tmp), str(port)], cwd=HERE, timeout=280).returncode
finally:
    helper.kill()
if code or "-v" in sys.argv:
    print("--- helper's window ---\n" + (tmp / "bridge.log").read_text())
shutil.rmtree(tmp, ignore_errors=True)
sys.exit(code)
