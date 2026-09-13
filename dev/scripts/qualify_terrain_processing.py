"""Qualify preparation account CSV transport against a synthetic backend fixture."""
import csv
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
    fields = ["operation","input_description","output_description","parameters","software","software_version","execution_time"]
    rows = [["Derive DEM",'Collection "A", C:\\new\\Cr\u00e9ek\nselected inputs',"Intermediate","","NA","0001","2006; partial date"],
        ["Convert values","Derived DEM","Reported analysis terrain","DEM / 0.3048; <script>not code</script>","ArcMap","",""]]
    def write_csv(path, header, data):
        with path.open("w",encoding="utf-8-sig",newline="") as stream:
            writer = csv.writer(stream); writer.writerow(header); writer.writerows(data)
    write_csv(folder / "steps Cr\u00e9ek.csv",fields,rows)
    write_csv(folder / "wrong.csv",["operation"],[["Not the supported table"]])
    write_csv(folder / "empty.csv",fields,[])
    params = dict(INPUT=str(folder / a.input.name),PROCESSING_ID="qgis-account",ASSOCIATION_ID="example-source",
        STEPS=str(folder / "steps Cr\u00e9ek.csv"),BASIS=0,EVIDENCE_ID="example-note",
        QUALIFICATIONS='Developer account only: "quoted" C:\\new\\file\nCr\u00e9ek; no execution verified.',
        ANALYST="Developer fixture",REPORT_VIEW=1,CONTEXT=str(folder / "recorded.gpkg"),OUTPUT=str(root / "recorded.html"))
    (root / "parameters.json").write_text(json.dumps(params,indent=2),encoding="utf-8")
    (root / "expected-steps.json").write_text(json.dumps(dict(fields=fields,rows=rows),indent=2),encoding="utf-8")
    for key, options, default in (("BASIS",["Project record","Owner recollection"],0),
            ("REPORT_VIEW",["Terrain Development","Define Study Area","Staging Report"],1)):
        definition = algorithm.parameterDefinition(key)
        assert definition.options() == options and int(definition.defaultValue()) == default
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
            if key in ("INPUT","STEPS","CONTEXT","OUTPUT"):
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
        run("record-documented-account",algorithm,params)
        second = params | dict(INPUT=params["CONTEXT"],PROCESSING_ID="recollection",BASIS=1,EVIDENCE_ID="",
            REPORT_VIEW=2,CONTEXT=str(folder / "recollection.gpkg"),OUTPUT=str(root / "recollection.html"))
        run("record-recollection-without-document",algorithm,second)
        run("overwrite-refused",algorithm,second,False,"Context destination already exists")
        fresh = params | dict(INPUT=second["CONTEXT"],CONTEXT=str(folder / "never.gpkg"),OUTPUT=str(root / "never.html"))
        run("duplicate-id-refused",algorithm,fresh,False,"append-only")
        fresh = fresh | dict(PROCESSING_ID="new-account")
        run("unknown-claim-refused",algorithm,fresh | dict(ASSOCIATION_ID="absent"),False,"existing source-use association")
        run("wrong-document-refused",algorithm,fresh | dict(EVIDENCE_ID="absent"),False,"PROCESSING_RECORD")
        run("wrong-columns-refused",algorithm,fresh | dict(STEPS=str(folder / "wrong.csv")),False,"seven supported fields")
        run("empty-table-refused",algorithm,fresh | dict(STEPS=str(folder / "empty.csv")),False,"nonempty records")
        run("missing-csv-refused",algorithm,fresh | dict(STEPS=str(folder / "absent.csv")),False,"existing local CSV")
        edit = QgsApplication.processingRegistry().algorithmById("r:fgrevisestudyarea")
        review = QgsApplication.processingRegistry().algorithmById("r:fgreviewstudyarea")
        assert edit and review
        run("ordinary-edit-preserves-accounts",edit,dict(INPUT=second["CONTEXT"],NEW_NAME="",
            ADD_NOTE="Synthetic note; preparation accounts unchanged.",REPORT_VIEW=0,
            CONTEXT=str(folder / "note.gpkg"),OUTPUT=str(root / "note.html")))
        run("review-schema5",review,dict(INPUT=str(folder / "note.gpkg"),REPORT_VIEW=1,TERRAIN_REFERENCES=False,
            OUTPUT=str(root / "study review.html")))
        with (root / "direct-evidence.log").open("w",encoding="utf-8") as log:
            subprocess.run([str(a.r_home / "bin/Rscript.exe"),"--vanilla",
                str(Path(__file__).with_name("qgis-terrain-processing-evidence.R")),str(a.r_library.resolve()),str(root)],
                stdout=log,stderr=subprocess.STDOUT,check=True)
        record["direct_comparison_passed"] = True
    record["source_inputs_unchanged"] = all(digest(p) == h for p,h in source.items())
    record["copied_inputs_unchanged"] = all(digest(p) == h for p,h in copied.items())
    assert record["source_inputs_unchanged"] and record["copied_inputs_unchanged"]
    (root / "results.json").write_text(json.dumps(record,indent=2),encoding="utf-8")
