"""Bounded compatibility guard for observed mismatched PyQGIS parameter views.

Development provider only. Restore a parameter definition using QGIS's native
variant-map contract, never cast native pointers or coerce user values.
"""
from qgis.core import (
    QgsProcessingException, QgsProcessingParameterString,
    QgsProcessingParameterEnum, QgsProcessingParameterFile,
    QgsProcessingParameterBoolean, QgsProcessingParameterFileDestination,
)


def native_parameter_view(parameter):
    classes = {
        "string": QgsProcessingParameterString,
        "enum": QgsProcessingParameterEnum,
        "file": QgsProcessingParameterFile,
        "boolean": QgsProcessingParameterBoolean,
        "fileDestination": QgsProcessingParameterFileDestination,
    }
    native = parameter.type()
    expected = classes.get(native)
    if expected is None:
        # Do not guess how an unfamiliar/custom type should be reconstructed.
        if type(parameter).typeName() != native:
            raise QgsProcessingException("Unqualified parameter type mismatch: " + parameter.name())
        return parameter
    if isinstance(parameter, expected):
        return parameter
    definition = parameter.toVariantMap()
    restored = expected(parameter.name())
    if not restored.fromVariantMap(definition) or restored.toVariantMap() != definition:
        raise QgsProcessingException("Cannot restore exact parameter definition: " + parameter.name())
    return restored
