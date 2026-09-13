# Native parameter-view correction (development only)

## Finding — 2026-09-13

Instrumented full execution reproduced the earlier failure. The supplied values
were correct and QGIS's native `type()` still identified the right definition,
but the Python wrapper class disagreed. The provider's `isinstance()` dispatch
then selected the wrong conversion. This is **verified**, not a DEM, CRS or R
validation defect:

| Field | Native type | Python view | Generated R before correction |
| --- | --- | --- | --- |
| COMPONENT | enum | QgsProcessingParameterString | `COMPONENT <- "2"` |
| VALUE | string | QgsProcessingParameterEnum | `VALUE <- 0` |
| EVIDENCE | string | QgsProcessingParameterEnum | `EVIDENCE <- 0` |

Evidence: ignored `dev/check-output/analysis-transport-v2/traced/import-trace.json`.
The R backend correctly refused these malformed values. Why the binding/runtime
creates these mismatched Python views, and its incidence outside this Windows
configuration, remain **unknown**. This is a bounded provider workaround, not
a claimed fix to QGIS or SIP itself. Short import-only, full-generation and
stubbed-native probes did not reliably reproduce the full-run failure; keep the
full integration test rather than interpreting those probes as proof of safety.

## Correction and ownership

`stage-parameter-types-candidate.py` accepts only the hash-reviewed algorithm from
4.1.0-fg-text1 and copies it to a NEW directory under `dev/check-output` as
**4.1.0-fg-types1**. It adds `fg_parameter_types.py`, calls its guard before input
dispatch, and uses the corrected enum view for option lookup. The source plugin,
existing profiles and R libraries are not modified. The manifest pins every
source/candidate hash; cancellation and string escaping remain byte-identical.

For the standard types used by the FG wrappers (string, enum, file, boolean and
file destination), a mismatched Python view is reconstructed from QGIS's native
`toVariantMap()` into the explicitly named parameter class using `fromVariantMap()`.
The resulting map must be exactly equal. Existing correct views pass through;
unqualified type mismatches and lossy reconstruction fail explicitly. No pointer
casts, value coercion, scientific acceptance or new FG metadata schema is involved.
These are the documented [QGIS 3.44 parameter-definition APIs](https://api.qgis.org/api/3.44/classQgsProcessingParameterDefinition.html).
The copy is used only for serialization, not to replace the saved/native/UI field.

## Verification and repeatable procedure

- `check-provider-parameter-types.py` takes OSGeo4W root, candidate plugin-parent
  and a new JSON output path. It exercises six exact native-definition cases,
  four enum transport variants (single/multiple, numeric/literal), plus explicit
  unsupported/lossy refusals. Fault views mimic the observed discrepancy without
  native pointer casts or memory corruption. It runs no R subprocess.
- `qualify-qgis-provider.py --analysis-reference-context` runs the complete eight-case
  workflow and compares saved context/report tables to direct R. Failure cases
  require the intended error. Supply the candidate explicitly and a new output root.
  Set `FGQGIS_TRACE_IMPORTS=1` only in this developer process to retain input values,
  native/Python types and generated commands at the import boundary.
- `candidate-traced/` passes all eight cases with the correction **while three real
  mismatches still occur** (VALUE, BASIS, REPORT_VIEW). Correct values arrive in R;
  saved context, exact text, reports, gt CSS and scientific assessment agree with
  direct R. Original/copied inputs and earlier snapshots are unchanged.
- A separate uninstrumented replay in `candidate-repeat/` also passes all eight
  cases and direct-R comparisons. Both runs finish successfully; their
  `results.json` verifies original/copied input preservation, and every assertion
  in `direct-evidence.json` passes. Expected refusals are intentional case outcomes,
  not failed qualification runs.

Runtime: QGIS 3.44.14-Solothurn, provider 4.1.0-fg-types1, R 4.6.0,
fgqgis 0.0.0.9015, fluvgeo 2026.09.12.9015, gt 1.3.0, sf 1.1.2 and terra 1.9.46.
The trial uses the prior private R library without updating it.

This is local developer qualification of the bounded workflow, not an official
provider release, cross-platform matrix or production deployment. No upstream
issue/contribution has been published. Broader custom parameter types, normal
desktop usability with this candidate and maintained-provider adoption remain
separate. Do not reopen the already completed human cancellation trial merely
because this independent parameter correction was added.
