"""Actual provider source-use recording; explicit synthetic claims only."""
import json
import os
from pathlib import Path
import shutil
import subprocess


def qualify(a, root, app, algorithm, record, Feedback, digest):
    from qgis.core import QgsApplication, QgsProcessingContext
    assert not root.is_relative_to(a.input.resolve().parent)
    source = {str(p): digest(p) for p in a.input.parent.rglob("*") if p.is_file()}
    folder = root / "Synthetic Cr\u00e9ek inputs"
    shutil.copytree(a.input.parent, folder)
    copied = {str(p): digest(p) for p in folder.rglob("*") if p.is_file()}
    fixture = json.loads((folder / "fixture.json").read_text(encoding="utf-8"))
    assert fixture["synthetic_claims_only"] is True
    params = dict(INPUT=str(folder / a.input.name), ASSOCIATION_ID="test-claim-A",
        ARTIFACT_ID=fixture["artifact_id"], SOURCE_CATALOG="SYNTHETIC_ARCHIVE", SOURCE_RECORD_ID="record-A",
        SOURCE_SNAPSHOT='Synthetic "record" C:\\new\\archive\nCr\u00e9ek', SOURCE_DESCRIPTION="Synthetic candidate <not a real source>",
        SOURCE_VERSION="", STATUS=0, BASIS=0, EVIDENCE="Developer fixture only\nNo source use or transformation established.",
        ANALYST="Developer fixture", REPORT_VIEW=1, CONTEXT=str(folder / "candidate.gpkg"), OUTPUT=str(root / "candidate.html"))
    (root / "parameters.json").write_text(json.dumps(params,indent=2),encoding="utf-8")
    for key, options, default in (
        ("STATUS", ["Candidate", "Recorded use", "Rejected"], 0),
        ("BASIS", ["Project record", "Owner recollection"], 0),
        ("REPORT_VIEW", ["Terrain Development", "Define Study Area", "Staging Report"], 1)):
        definition = algorithm.parameterDefinition(key)
        assert definition.options() == options and int(definition.defaultValue()) == default
    for key in ("SOURCE_SNAPSHOT", "EVIDENCE"):
        assert algorithm.parameterDefinition(key).multiLine()
    record["enum_labels_defaults_verified"] = True
    if a.inspect_dialog_only:
        from qgis.PyQt.QtGui import QFont, QFontDatabase
        from processing.gui.AlgorithmDialog import AlgorithmDialog
        font = QFontDatabase.addApplicationFont(str(Path(os.environ["WINDIR"]) / "Fonts/segoeui.ttf"))
        app.setFont(QFont(QFontDatabase.applicationFontFamilies(font)[0], 10))
        dialog = AlgorithmDialog(algorithm.create()); dialog.setParameters(params)
        dialog.resize(1100, 1000); dialog.show(); app.processEvents()
        returned = dialog.createProcessingParameters()
        for key, value in params.items():
            if key in ("INPUT", "CONTEXT", "OUTPUT"):
                assert Path(returned[key]).resolve() == Path(value).resolve()
            elif key == "SOURCE_VERSION":
                assert returned.get(key) in (None, "")
            else:
                assert returned[key] == value, (key, returned[key], value)
        assert dialog.grab().save(str(root / "parameter-dialog.png"))
        record["dialog_parameters_roundtrip"] = True
        dialog.close()
    else:
        instances = []
        def run(name, alg, p, success, expected_error=None):
            before = {str(f): digest(f) for f in folder.rglob("*") if f.is_file()}
            targets = [Path(p[k]) for k in ("CONTEXT", "OUTPUT") if k in p]
            existing = {str(t): digest(t) for t in targets if t.exists()}
            feedback = Feedback(); instance = alg.create(); context = QgsProcessingContext()
            instances.append((instance, instance.parameterDefinitions(), context))
            result, ok = instance.run(p, context, feedback)
            (root / (name + ".log")).write_text("\n".join(feedback.lines),encoding="utf-8")
            case = dict(case=name,ok=ok,result=result,errors=feedback.errors)
            record["cases"].append(case)
            (root / "results.json").write_text(json.dumps(record,indent=2),encoding="utf-8")
            print(json.dumps(case),flush=True)
            assert bool(ok) == success
            assert all(digest(t) == h for t,h in (before | existing).items())
            if success:
                assert not feedback.errors and all(t.is_file() for t in targets)
            else:
                assert all(not t.exists() for t in targets if str(t) not in existing)
                assert expected_error and any(expected_error in e for e in feedback.errors), feedback.errors
        run("candidate-schema3",algorithm,params,True)
        second = params | dict(INPUT=params["CONTEXT"],ASSOCIATION_ID="test-claim-B",SOURCE_RECORD_ID="record-B",
            SOURCE_DESCRIPTION="Synthetic recalled source",SOURCE_VERSION="Synthetic edition 1",STATUS=1,BASIS=1,
            EVIDENCE="Synthetic recollection, not actual Cole Creek provenance.",REPORT_VIEW=2,
            CONTEXT=str(folder / "second.gpkg"),OUTPUT=str(root / "second.html"))
        run("add-recorded-use",algorithm,second,True)
        revised = params | dict(INPUT=second["CONTEXT"],STATUS=2,EVIDENCE="Synthetic document rules out candidate A.",REPORT_VIEW=0,
            CONTEXT=str(folder / "rejected.gpkg"),OUTPUT=str(root / "rejected.html"))
        run("reject-first-claim",algorithm,revised,True)
        run("overwrite-refused",algorithm,revised,False,"Context destination already exists")
        fresh = revised | dict(INPUT=revised["CONTEXT"],CONTEXT=str(folder / "never.gpkg"),OUTPUT=str(root / "never.html"))
        run("no-change-refused",algorithm,fresh,False,"No change supplied")
        run("retarget-refused",algorithm,fresh | dict(SOURCE_RECORD_ID="different"),False,"cannot be retargeted")
        run("missing-evidence-refused",algorithm,fresh | dict(EVIDENCE=" "),False,"`evidence` must contain")
        review = QgsApplication.processingRegistry().algorithmById("r:fgreviewstudyarea")
        edit = QgsApplication.processingRegistry().algorithmById("r:fgrevisestudyarea")
        assert review and edit
        for name in ("fg_review_study_area.rsx", "fg_revise_study_area.rsx"):
            assert (a.r_library / "fgqgis/rscripts" / name).read_bytes() == (Path(__file__).resolve().parents[2] / "inst/rscripts" / name).read_bytes()
        run("ordinary-edit-preserves-claims",edit,dict(INPUT=revised["CONTEXT"],NEW_NAME="",
            ADD_NOTE="Synthetic follow-up; source accounts remain unchanged.",REPORT_VIEW=1,
            CONTEXT=str(folder / "note.gpkg"),OUTPUT=str(root / "note.html")),True)
        run("review-reopens-schema3",review,dict(INPUT=str(folder / "note.gpkg"),REPORT_VIEW=1,
            TERRAIN_REFERENCES=True,OUTPUT=str(root / "study review.html")),True)
        with (root / "direct-evidence.log").open("w",encoding="utf-8") as log:
            subprocess.run([str(a.r_home / "bin/Rscript.exe"),"--vanilla",
                str(Path(__file__).with_name("qgis-terrain-source-evidence.R")),str(a.r_library.resolve()),str(root)],
                stdout=log,stderr=subprocess.STDOUT,check=True)
        record["direct_comparison_passed"] = True
    record["source_inputs_unchanged"] = all(digest(p) == h for p,h in source.items())
    record["copied_inputs_unchanged"] = all(digest(p) == h for p,h in copied.items())
    assert record["source_inputs_unchanged"] and record["copied_inputs_unchanged"]
    (root / "results.json").write_text(json.dumps(record,indent=2),encoding="utf-8")
