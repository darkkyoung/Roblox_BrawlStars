"""Run actual client code with simulated input and Roblox service objects."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess

base = Path(__file__).resolve().parents[1]
source = base / "src"


def read(file):
    return file.read_text(encoding="utf-8")


parts = [read(base.parent / "tests" / "host.luau"), read(base / "Setup.server.luau")]
for name in ["Layout", "Motion", "Ballistics", "Pursuit", "Duel", "Panel", "Proxy"]:
    parts.append(f'loaders[new("ModuleScript","{name}",client)]=function(script)')
    parts.append(read(source / (name + ".luau")))
    parts.append("end")
parts += [read(base / "tests" / "prepare.luau"), read(source / "Play.client.luau"),
          read(base / "tests" / "session.luau")]
with TemporaryDirectory() as tmp:
    runner = Path(tmp) / "test.luau"
    runner.write_text("\n".join(parts), encoding="utf-8")
    for target in ("desktop", "touch"):
        subprocess.run(["luau", str(runner), "-a", target], check=True)
