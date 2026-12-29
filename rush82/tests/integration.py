"""Run actual client code with simulated input and Roblox service objects."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess

base = Path(__file__).resolve().parents[1]
source = base / "src"


def read(file):
    return file.read_text(encoding="utf-8")


parts = [read(base.parent / "tests" / "host.luau").replace("table.insert(self.handlers, fn)", "table.insert(self.handlers, fn)\n local h=self.handlers return {Disconnect=function() table.remove(h,table.find(h,fn)) end}")]
for name in ["Yard","Gems","Squad","Roles","SquadView","Layout", "Motion", "Tuning", "Pursuit", "Duel", "Panel", "Proxy"]:
    if name not in ("Panel","Proxy","SquadView"):
        parts.append(f'loaders[new("ModuleScript","{name}",server)]=function(script)')
        parts.append(read(source / (name + ".luau")))
        parts.append("end")
    parts.append(f'loaders[new("ModuleScript","{name}",client)]=function(script)')
    parts.append(read(source / (name + ".luau")))
    parts.append("end")
parts += ['server.Simulation=server local script={Parent=server}',read(base / "Setup.server.luau"),read(base / "tests" / "prepare.luau"), read(base/"tests"/"mesh.luau"), 'local artFolder=new("Folder","Art",client)']
for path in sorted((source/"Art").glob("*.luau")):
    parts.extend([f'loaders[new("ModuleScript","{path.stem}",artFolder)]=function(script)',read(path),"end"])
parts += ["do",read(source/"Surface.client.luau"),"end", read(base/"tests"/"meshcheck.luau"),read(source / "Play.client.luau"),
          read(base / "tests" / "session.luau")]
with TemporaryDirectory() as tmp:
    runner = Path(tmp) / "test.luau"
    runner.write_text("\n".join(parts), encoding="utf-8")
    for target in ("desktop", "touch"):
        subprocess.run(["luau", str(runner), "-a", target], check=True)
