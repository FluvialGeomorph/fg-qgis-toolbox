"""Deterministic native-parameter-view regression; no R execution or profile edits.

Arguments: OSGeo4W root, candidate plugin-parent, NEW evidence JSON file.
Fault views intentionally mimic the observed native/Python disagreement without
casting pointers or corrupting real C++ objects.
"""
import json
import os
from pathlib import Path
import sys

osgeo, plugin, output = map(Path, sys.argv[1:])
assert not output.exists()
dll_handles = [os.add_dll_directory(str(osgeo / part)) for part in
               ("bin", "apps/Qt5/bin", "apps/qgis-ltr/bin")]
sys.path.insert(0,str(plugin.resolve()))
sys.path.insert(0,str(osgeo / "apps/qgis-ltr/python/plugins"))
from qgis.core import (QgsProcessingParameterString, QgsProcessingParameterEnum,
    QgsProcessingParameterFile, QgsProcessingParameterBoolean,
    QgsProcessingParameterFileDestination, QgsProcessingException,
    QgsProcessingContext, QgsProcessingFeedback)
from processing_r.processing.fg_parameter_types import native_parameter_view
from processing_r.processing.algorithm import RAlgorithm

class WrongStringView(QgsProcessingParameterString):
    def __init__(self, original):
        super().__init__(original.name()); self.original = original
    def type(self):
        return self.original.type()
    def toVariantMap(self):
        return self.original.toVariantMap()

class WrongEnumView(QgsProcessingParameterEnum):
    def __init__(self, original):
        super().__init__(original.name()); self.original = original
    def type(self):
        return self.original.type()
    def toVariantMap(self):
        return self.original.toVariantMap()

parameters = [
    QgsProcessingParameterString("TEXT",defaultValue='C:\\new\\terrain\nCr\u00e9ek',multiLine=True,optional=True),
    QgsProcessingParameterEnum("SINGLE",options=["Project record","Owner recollection","Proposed"],defaultValue=2),
    QgsProcessingParameterEnum("MULTI",options=["a","b"],allowMultiple=True,defaultValue=[0,1],optional=True),
    QgsProcessingParameterFile("INPUT",extension="gpkg",optional=True),
    QgsProcessingParameterBoolean("REVIEW",defaultValue=False),
    QgsProcessingParameterFileDestination("OUTPUT",fileFilter="GeoPackage (*.gpkg)")]
cases = []
for p in parameters:
    original = p.toVariantMap()
    assert native_parameter_view(p) is p
    fault = WrongEnumView(p) if p.type() == "string" else WrongStringView(p)
    assert type(fault).typeName() != fault.type()
    restored = native_parameter_view(fault)
    assert type(restored) == type(p)
    assert restored.toVariantMap() == original == p.toVariantMap()
    if p.type() == "enum":
        assert restored.options() == p.options() and restored.allowMultiple() == p.allowMultiple()
    cases.append(dict(name=p.name(),native=p.type(),wrong_python=type(fault).__name__,restored=type(restored).__name__))

class UnsupportedView(WrongStringView):
    def type(self):
        return "unqualified-custom-type"

class LossyView(WrongStringView):
    def toVariantMap(self):
        return super().toVariantMap() | {"not_a_supported_key":"must not disappear"}

for view, message in [(UnsupportedView(parameters[1]),"Unqualified parameter type mismatch"),
                      (LossyView(parameters[1]),"Cannot restore exact parameter definition")]:
    try:
        native_parameter_view(view)
        raise AssertionError("Expected an explicit refusal")
    except QgsProcessingException as exc:
        assert message in str(exc)
enum_cases = []
for multiple in (False,True):
    for literal in (False,True):
        alg = RAlgorithm(None,script="##probe=name\n")
        p = QgsProcessingParameterEnum("MODE",options=["First choice","Second choice"],allowMultiple=multiple)
        alg.addParameter(p)
        if literal:
            alg.r_templates._enums_literals = ["MODE"]
        values = {"MODE":[0,1] if multiple else 1}
        context = QgsProcessingContext(); feedback = QgsProcessingFeedback()
        expected = alg.build_import_commands(values,context,feedback)
        fault = WrongStringView(p)
        alg.parameterDefinitions = lambda: [fault]
        assert alg.build_import_commands(values,context,feedback) == expected
        enum_cases.append(dict(multiple=multiple,literal=literal,commands=expected))

output.write_text(json.dumps(dict(cases=cases,enum_transport=enum_cases,unsupported_and_lossy_refused=True,
    source_definitions_unchanged=True,no_pointer_casts=True),indent=2),encoding="utf-8")
print("Passed six exact native-view cases, four enum transport variants and two refusals; no R subprocess.")
