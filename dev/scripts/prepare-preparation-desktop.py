"""Stage one analyst trial from the qualified 9018 synthetic preparation workflow."""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import shutil
import sqlite3

p = argparse.ArgumentParser(description=__doc__)
for name in ("qualified", "plugin", "r-library", "r-home", "osgeo", "output"):
    p.add_argument("--" + name, required=True, type=Path)
a = p.parse_args()
_dlls = [os.add_dll_directory(str(a.osgeo / part)) for part in ("bin","apps/Qt5/bin","apps/qgis-ltr/bin")]
from qgis.PyQt.QtCore import QSettings
qualified = a.qualified.resolve()
result = json.loads((qualified / "results.json").read_text())
direct = json.loads((qualified / "direct-evidence.json").read_text())
assert result["algorithm"] == "r:fgrecordterrainprocessing" and len(result["cases"]) == 11
assert all(result[k] for k in ("direct_comparison_passed", "source_inputs_unchanged", "copied_inputs_unchanged"))
assert all(v is True for k, v in direct.items() if k != "runtime")
assert direct["runtime"]["fgqgis"] == "0.0.0.9018" and direct["runtime"]["fluvgeo"] == "2026.9.13.9018"
root = a.output.resolve(); root.mkdir(parents=True, exist_ok=False)
digest = lambda path: hashlib.sha256(Path(path).read_bytes()).hexdigest()
plugin = a.plugin.resolve()
candidate = json.loads((plugin / "candidate.json").read_text())
assert candidate["candidate"] == "4.1.0-fg-types1"
assert all(digest(plugin / "processing_r" / k) == v for k,v in candidate["candidate_hashes"].items())
profile = root / "profile/profiles/default"
destination = profile / "python/plugins/processing_r"
shutil.copytree(plugin / "processing_r", destination, ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
library = a.r_library.resolve()
repo = Path(__file__).resolve().parents[2]
for script in (repo / "inst/rscripts").glob("*.rsx"):
    assert digest(script) == digest(library / "fgqgis/rscripts" / script.name)
settings = QSettings(str(profile / "QGIS/QGIS3.ini"), QSettings.IniFormat)
for key,value in {"PythonPlugins/processing": True, "PythonPlugins/processing_r": True,
    "Processing/Configuration/R_FOLDER": str(a.r_home.resolve()),
    "Processing/Configuration/R_LIBS_USER": str(library),
    "Processing/Configuration/R_SCRIPTS_FOLDER": str(library / "fgqgis/rscripts"),
    "Processing/Configuration/R_USE64": True, "Processing/Configuration/R_USE_USER_LIB": True}.items():
    settings.setValue(key,value)
settings.sync(); assert settings.status() == QSettings.NoError
old = Path(json.loads((qualified / "parameters.json").read_text())["INPUT"])
inputs = root / "input"; inputs.mkdir()
with sqlite3.connect(old.as_uri() + "?mode=ro", uri=True) as db:
    name = db.execute("select study_area_name from study_area").fetchone()[0]
    assert "DEVELOPMENT EXAMPLE" in name
    manifest_name = db.execute("select folder_manifest from fluvgeo_study_context").fetchone()[0]
    attachments = [r[0] for r in db.execute("select path from terrain_evidence")]
shutil.copyfile(old,inputs / "study.gpkg")
manifest = json.loads((old.parent / manifest_name).read_text())
paths = [manifest_name] + [str(Path(manifest_name).parent / r["path"]) for r in manifest["artifacts"]]
paths += [str(Path(manifest_name).parent / r) for r in attachments]
for rel in paths:
    source = (old.parent / rel).resolve(); target = (inputs / rel).resolve()
    assert source.is_relative_to(old.parent) and target.is_relative_to(inputs)
    target.parent.mkdir(parents=True, exist_ok=True); shutil.copyfile(source,target)
with (root / "steps.csv").open("w",encoding="utf-8",newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["operation","input_description","output_description","parameters","software","software_version","execution_time"])
    writer.writerow(["Derive DEM","Example collection","Intermediate DEM","","","",""])
    writer.writerow(["Convert elevation values","Intermediate DEM","Analysis DEM","DEM / 0.3048","ArcMap","",""])
shutil.copyfile(root / "steps.csv",root / "steps-original.csv")
params = dict(INPUT=str(inputs / "study.gpkg"), PROCESSING_ID="analyst-trial", ASSOCIATION_ID="example-source",
    STEPS=str(root / "steps.csv"), BASIS=0, EVIDENCE_ID="example-note", QUALIFICATIONS="", ANALYST="",
    REPORT_VIEW=1, CONTEXT=str(inputs / "analyst-context.gpkg"), OUTPUT=str(root / "analyst-report.html"))
(root / "parameters.json").write_text(json.dumps(params,indent=2),encoding="utf-8")
shutil.copyfile(Path(__file__).with_name("show-preparation-trial.py"),root / "show-trial.py")
frozen = [*inputs.rglob("*"),root / "parameters.json",root / "show-trial.py",root / "steps-original.csv",
    *destination.rglob("*"),*list((library / "fgqgis/rscripts").glob("*.rsx")),
    a.osgeo / "share/proj/proj.db"]
for package in ("fgqgis","fluvgeo"):
    frozen += [library / package / "DESCRIPTION", *list((library / package / "R").glob("*"))]
trial = dict(schema="FGQGIS_PREPARATION_TRIAL_1",root=str(root),status="prepared-not-analyst-qualified",
    qualified=str(qualified),r_library=str(library),r_home=str(a.r_home.resolve()),osgeo=str(a.osgeo.resolve()),
    frozen_files={str(f.resolve()):digest(f) for f in frozen if f.is_file()},
    editable_steps=str(root / "steps.csv"),original_steps_sha256=digest(root / "steps.csv"))
(root / "trial.json").write_text(json.dumps(trial,indent=2),encoding="utf-8")
print(root)
