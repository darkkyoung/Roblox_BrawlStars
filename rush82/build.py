"""Build from the Luau course description and package a standalone binary place."""
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import math
from quarry import quarry
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent
OUT = ROOT.parent / "builds" / "ParcelRush-CrystalYard-v0.8.2.rbxl"


def property_node(parent, kind, name, value=None):
    entry = ET.SubElement(parent, kind, name=name)
    if value is not None:
        entry.text = str(value)
    return entry


def item(parent, kind, name, ref):
    obj = ET.SubElement(parent, "Item", {"class": kind, "referent": ref})
    props = ET.SubElement(obj, "Properties")
    property_node(props, "string", "Name", name)
    return obj, props


def course():
    data = subprocess.check_output(["luau", "export.luau"], cwd=ROOT, text=True)
    doc = ET.Element("roblox", version="4")
    main, _ = item(doc, "Model", "TestCourse", "COURSE")
    groups = {}
    for i, line in enumerate(data.splitlines()):
        name, rgb, *params = line.split()
        x, y, z, w, h, d, angle = map(float, params)
        assert min(w, h, d) > 0
        if name not in groups:
            groups[name], _ = item(main, "Model", name, name)
        _, props = item(groups[name], "Part", "Block", f"P{i}")
        for label, state in (("Anchored", "true"), ("CanCollide", "false"),
                             ("CanTouch", "false"), ("CanQuery", "false"),
                             ("CastShadow", "false" if name == "Floor" else "true")):
            property_node(props, "bool", label, state)
        for label, value in (("shape", 1), ("Material", 272),
                             ("TopSurface", 0), ("BottomSurface", 0)):
            property_node(props, "token", label, value)
        property_node(props, "Color3uint8", "Color3uint8", int("FF" + rgb, 16))
        size = property_node(props, "Vector3", "size")
        pose = property_node(props, "CoordinateFrame", "CFrame")
        for k, a, b in zip("XYZ", (w, h, d), (x, y, z)):
            ET.SubElement(size, k).text = str(a)
            ET.SubElement(pose, k).text = str(b)
        s, c = math.sin(angle), math.cos(angle)
        for j, val in enumerate((c, 0, s, 0, 1, 0, -s, 0, c)):
            ET.SubElement(pose, f"R{j//3}{j%3}").text = str(val)
    return ET.tostring(doc, encoding="utf-8")


def build():
    OUT.parent.mkdir(exist_ok=True)
    project = json.loads((ROOT / "default.project.json").read_text(encoding="utf-8"))
    with TemporaryDirectory(dir=ROOT) as tmp:
        folder = Path(tmp)
        (folder / "TestCourse.rbxmx").write_bytes(course())
        (folder / "CrystalYard.rbxmx").write_bytes(quarry(ROOT,item,property_node))
        tree = project["tree"]
        tree["ServerScriptService"]["Setup"]["$path"] = str(ROOT / "Setup.server.luau")
        scripts = tree["StarterPlayer"]["StarterPlayerScripts"]
        scripts["CombatLab"]["$path"] = str(ROOT / "src")
        for node in tree["ServerScriptService"]["Simulation"].values():
            if isinstance(node, dict):
                node["$path"] = str(ROOT / node["$path"])
        path = folder / "default.project.json"
        path.write_text(json.dumps(project), encoding="utf-8")
        subprocess.run(["rojo", "build", str(path), "-o", str(OUT)], check=True)


if __name__ == "__main__":
    build()
