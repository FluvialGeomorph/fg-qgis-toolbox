"""Qualify retained-file transport and schema-4 reports using synthetic claims."""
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
    assert fixture["synthetic_claims_only"] and fixture["association_id"]
    params = dict(INPUT=str(folder / a.input.name), EVIDENCE_ID="metadata-A",
        ASSOCIATION_ID=fixture["association_id"], SOURCE_FILE=str(folder / "metadata.json"), KIND=0,
        DESCRIPTION="Synthetic <metadata>", SOURCE_REFERENCE='Archive "A" C:\\new\\record\nCr\u00e9ek',
        QUALIFICATIONS="Developer evidence only\nNo execution or actual source use established.",
        ANALYST="Developer fixture", REPORT_VIEW=1, CONTEXT=str(folder / "metadata.gpkg"), OUTPUT=str(root / "metadata.html"))
    (root / "parameters.json").write_text(json.dumps(params,indent=2),encoding="utf-8")
    for key, options, default in (("KIND",["Metadata snapshot","Processing record"],0),
            ("REPORT_VIEW",["Terrain Development","Define Study Area","Staging Report"],1)):
        definition = algorithm.parameterDefinition(key)
        assert definition.options() == options and int(definition.defaultValue()) == default
    assert algorithm.parameterDefinition("SOURCE_REFERENCE").multiLine()
    assert algorithm.parameterDefinition("QUALIFICATIONS").multiLine()
    record["enum_labels_defaults_verified"] = True
    if a.inspect_dialog_only:
        from qgis.PyQt.QtGui import QFont, QFontDatabase
        from processing.gui.AlgorithmDialog import AlgorithmDialog
        font = QFontDatabase.addApplicationFont(str(Path(os.environ["WINDIR"]) / "Fonts/segoeui.ttf"))
        app.setFont(QFont(QFontDatabase.applicationFontFamilies(font)[0],10))
        dialog = AlgorithmDialog(algorithm.create()); dialog.setParameters(params)
        dialog.resize(1100,1000); dialog.show(); app.processEvents()
        returned = dialog.createProcessingParameters()
        for key, value in params.items():
            if key in ("INPUT","SOURCE_FILE","CONTEXT","OUTPUT"):
                assert Path(returned[key]).resolve() == Path(value).resolve()
            else:
                assert returned[key] == value, (key,returned[key],value)
        assert dialog.grab().save(str(root / "parameter-dialog.png"))
        record["dialog_parameters_roundtrip"] = True
        dialog.close()
    else:
        instances = []
        def run(name, alg, p, success=True, error=None):
            before = {str(f): digest(f) for f in folder.rglob("*") if f.is_file()}
            targets = [Path(p[k]) for k in ("CONTEXT","OUTPUT") if k in p]
            existing = {str(t): digest(t) for t in targets if t.exists()}
            feedback = Feedback(); instance = alg.create(); context = QgsProcessingContext()
            instances.append((instance,instance.parameterDefinitions(),context))
            result, ok = instance.run(p,context,feedback)
            (root / (name + ".log")).write_text("\n".join(feedback.lines),encoding="utf-8")
            case = dict(case=name,ok=ok,result=result,errors=feedback.errors)
            record["cases"].append(case)
            (root / "results.json").write_text(json.dumps(record,indent=2),encoding="utf-8")
            print(json.dumps(case),flush=True)
            assert bool(ok) == success
            assert all(digest(f) == h for f,h in (before | existing).items())
            if success:
                assert not feedback.errors and all(t.is_file() for t in targets)
            else:
                assert all(not t.exists() for t in targets if str(t) not in existing)
                assert error and any(error in e for e in feedback.errors),feedback.errors
        run("retain-metadata",algorithm,params)
        second = params | dict(INPUT=params["CONTEXT"],EVIDENCE_ID="processing-A",KIND=1,
            SOURCE_FILE=str(folder / "processing note.txt"),DESCRIPTION="Synthetic processing record",REPORT_VIEW=2,
            CONTEXT=str(folder / "processing.gpkg"),OUTPUT=str(root / "processing.html"))
        run("retain-processing",algorithm,second)
        run("overwrite-refused",algorithm,second,False,"Context destination already exists")
        fresh = params | dict(INPUT=second["CONTEXT"],CONTEXT=str(folder / "never.gpkg"),OUTPUT=str(root / "never.html"))
        run("duplicate-id-refused",algorithm,fresh,False,"append-only")
        run("duplicate-bytes-refused",algorithm,fresh | dict(EVIDENCE_ID="other"),False,"already retained")
        run("unknown-claim-refused",algorithm,fresh | dict(EVIDENCE_ID="other",ASSOCIATION_ID="unknown"),False,"existing source-use account")
        run("missing-source-refused",algorithm,fresh | dict(SOURCE_FILE=str(folder / "absent.txt")),False,"existing local evidence file")
        edit = QgsApplication.processingRegistry().algorithmById("r:fgrevisestudyarea")
        review = QgsApplication.processingRegistry().algorithmById("r:fgreviewstudyarea")
        assert edit and review
        run("ordinary-edit-preserves-evidence",edit,dict(INPUT=second["CONTEXT"],NEW_NAME="",
            ADD_NOTE="Synthetic note; retained evidence unchanged.",REPORT_VIEW=0,
            CONTEXT=str(folder / "note.gpkg"),OUTPUT=str(root / "note.html")))
        reviewed = dict(INPUT=str(folder / "note.gpkg"),REPORT_VIEW=1,TERRAIN_REFERENCES=False,
            OUTPUT=str(root / "study review.html"))
        run("review-schema4",review,reviewed)
        # Mutate only an explicitly separate developer copy to test fresh findings.
        relocated = root / "integrity-scenarios"; shutil.copytree(folder,relocated)
        evidence = sorted((relocated / "terrain-evidence").glob("*"))
        assert len(evidence) == 2
        evidence[0].write_bytes(b"Synthetic changed copy")
        run("review-changed-copy",review,reviewed | dict(INPUT=str(relocated / "note.gpkg"),OUTPUT=str(root / "changed.html")))
        evidence[0].unlink()
        run("review-missing-copy",review,reviewed | dict(INPUT=str(relocated / "note.gpkg"),OUTPUT=str(root / "missing.html")))
        with (root / "direct-evidence.log").open("w",encoding="utf-8") as log:
            subprocess.run([str(a.r_home / "bin/Rscript.exe"),"--vanilla",
                str(Path(__file__).with_name("qgis-retained-evidence.R")),str(a.r_library.resolve()),str(root)],
                stdout=log,stderr=subprocess.STDOUT,check=True)
        record["direct_comparison_passed"] = True
    record["source_inputs_unchanged"] = all(digest(p) == h for p,h in source.items())
    record["copied_inputs_unchanged"] = all(digest(p) == h for p,h in copied.items())
    assert record["source_inputs_unchanged"] and record["copied_inputs_unchanged"]
    (root / "results.json").write_text(json.dumps(record,indent=2),encoding="utf-8")
