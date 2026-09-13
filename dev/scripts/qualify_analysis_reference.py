"""Actual provider transport and schema-2 reopen/edit checks; synthetic choices only."""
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
    params = dict(INPUT=str(folder / a.input.name), COMPONENT=0,
        VALUE='SYNTHETIC horizontal "choice" C:\\new\\terrain\nCr\u00e9ek', BASIS=2,
        EVIDENCE='Developer transport fixture <not approval>\nNo transform performed; not Cole Creek metadata.',
        ANALYST="Developer fixture", REPORT_VIEW=1,
        CONTEXT=str(folder / "horizontal.gpkg"), OUTPUT=str(root / "horizontal.html"))
    (root / "parameters.json").write_text(json.dumps(params, indent=2), encoding="utf-8")
    for key, options, default in (
        ("COMPONENT", ["Horizontal reference", "Vertical reference", "Elevation unit"], 0),
        ("BASIS", ["Project record", "Owner recollection", "Proposed"], 2),
        ("REPORT_VIEW", ["Terrain Development", "Define Study Area", "Staging Report"], 1)):
        definition = algorithm.parameterDefinition(key)
        assert definition.options() == options and int(definition.defaultValue()) == default
    assert algorithm.parameterDefinition("VALUE").multiLine()
    assert algorithm.parameterDefinition("EVIDENCE").multiLine()
    record["enum_labels_defaults_verified"] = True
    if a.inspect_dialog_only:
        from qgis.PyQt.QtGui import QFont, QFontDatabase
        from processing.gui.AlgorithmDialog import AlgorithmDialog
        font = QFontDatabase.addApplicationFont(str(Path(os.environ["WINDIR"]) / "Fonts/segoeui.ttf"))
        app.setFont(QFont(QFontDatabase.applicationFontFamilies(font)[0], 10))
        dialog = AlgorithmDialog(algorithm.create()); dialog.setParameters(params)
        dialog.resize(1100, 900); dialog.show(); app.processEvents()
        returned = dialog.createProcessingParameters()
        for key, value in params.items():
            if key in ("INPUT", "CONTEXT", "OUTPUT"):
                assert Path(returned[key]).resolve() == Path(value).resolve()
            else:
                assert returned[key] == value, (key, returned[key], value)
        assert dialog.grab().save(str(root / "parameter-dialog.png"))
        record["dialog_parameters_roundtrip"] = True
        dialog.close()
    else:
        if os.environ.get("FGQGIS_TRACE_IMPORTS") == "1":
            cls = type(algorithm); original_import = cls.build_import_commands
            trace = []
            def traced_import(self, values, context, feedback):
                before = {x.name(): dict(native=x.type(),python=type(x).__name__)
                          for x in self.parameterDefinitions()}
                commands = original_import(self, values, context, feedback)
                trace.append(dict(algorithm=self.name(),parameters=values,types=before,commands=commands))
                (root / "import-trace.json").write_text(json.dumps(trace,indent=2),encoding="utf-8")
                return commands
            cls.build_import_commands = traced_import
        instances = []
        def run(name, alg, p, success, expected_error=None):
            # Every already-published file is immutable, including prior outputs.
            before = {str(f): digest(f) for f in folder.rglob("*") if f.is_file()}
            targets = [Path(p[k]) for k in ("CONTEXT", "OUTPUT") if k in p]
            existing = {str(t): digest(t) for t in targets if t.exists()}
            feedback = Feedback()
            instance = alg.create()
            definitions = instance.parameterDefinitions()
            context = QgsProcessingContext()
            # Retain Python-owned algorithms/parameter wrappers for the complete
            # multi-run trial, rather than dispatching through a temporary object.
            instances.append((instance, definitions, context))
            types = {x.name(): dict(native=x.type(), python=type(x).__name__) for x in definitions}
            (root / (name + "-parameter-types.json")).write_text(json.dumps(types,indent=2),encoding="utf-8")
            result, ok = instance.run(p, context, feedback)
            (root / (name + ".log")).write_text("\n".join(feedback.lines), encoding="utf-8")
            case = dict(case=name, ok=ok, result=result, errors=feedback.errors)
            record["cases"].append(case)
            (root / "results.json").write_text(json.dumps(record, indent=2), encoding="utf-8")
            print(json.dumps(case), flush=True)
            assert bool(ok) == success
            assert all(digest(t) == h for t, h in (before | existing).items())
            if success:
                assert not feedback.errors and all(t.is_file() for t in targets)
            else:
                assert all(not t.exists() for t in targets if str(t) not in existing)
                assert expected_error and any(expected_error in e for e in feedback.errors), feedback.errors

        run("schema1-to-schema2", algorithm, params, True)
        unit = params | dict(INPUT=params["CONTEXT"], COMPONENT=2, BASIS=1,
            VALUE="SYNTHETIC recollected unit", REPORT_VIEW=2,
            CONTEXT=str(folder / "unit.gpkg"), OUTPUT=str(root / "unit.html"))
        run("add-second-choice", algorithm, unit, True)
        revised = unit | dict(INPUT=unit["CONTEXT"], BASIS=0, VALUE="SYNTHETIC documented unit",
            REPORT_VIEW=0, CONTEXT=str(folder / "revised.gpkg"), OUTPUT=str(root / "revised.html"))
        run("revise-one-choice", algorithm, revised, True)
        run("overwrite-refused", algorithm, revised, False, "Context destination already exists")
        fresh = revised | dict(INPUT=revised["CONTEXT"], CONTEXT=str(folder / "never.gpkg"), OUTPUT=str(root / "never.html"))
        run("no-change-refused", algorithm, fresh, False, "No change supplied")
        run("no-evidence-refused", algorithm, fresh | dict(VALUE="Changed", EVIDENCE=" "), False, "`evidence` must contain")
        review = QgsApplication.processingRegistry().algorithmById("r:fgreviewstudyarea")
        edit = QgsApplication.processingRegistry().algorithmById("r:fgrevisestudyarea")
        assert review and edit
        # Verify these are current package assets too, not just the new wrapper.
        for name in ("fg_review_study_area.rsx", "fg_revise_study_area.rsx"):
            assert (a.r_library / "fgqgis/rscripts" / name).read_bytes() == (Path(__file__).resolve().parents[2] / "inst/rscripts" / name).read_bytes()
        run("ordinary-edit-preserves-choices", edit, dict(INPUT=revised["CONTEXT"],
            NEW_NAME="", ADD_NOTE="Synthetic follow-up; analysis choices must remain unchanged.",
            REPORT_VIEW=1, CONTEXT=str(folder / "note.gpkg"), OUTPUT=str(root / "note.html")), True)
        run("review-reopens-schema2", review, dict(INPUT=str(folder / "note.gpkg"), REPORT_VIEW=1,
            TERRAIN_REFERENCES=True, OUTPUT=str(root / "study review.html")), True)
        with (root / "direct-evidence.log").open("w", encoding="utf-8") as log:
            subprocess.run([str(a.r_home / "bin/Rscript.exe"), "--vanilla",
                str(Path(__file__).with_name("qgis-analysis-reference-evidence.R")), str(a.r_library.resolve()), str(root)],
                stdout=log, stderr=subprocess.STDOUT, check=True)
        record["direct_comparison_passed"] = True
    record["source_inputs_unchanged"] = all(digest(p) == h for p, h in source.items())
    record["copied_inputs_unchanged"] = all(digest(p) == h for p, h in copied.items())
    assert record["source_inputs_unchanged"] and record["copied_inputs_unchanged"]
    (root / "results.json").write_text(json.dumps(record, indent=2), encoding="utf-8")
