# Record Study Analysis Reference

## Purpose and boundary

Help analysts distinguish a project's intended analysis reference from the
reference declared on a source file and from a transformation actually performed.
The experimental form delegates to `fluvgeo::record_study_analysis_reference()`;
it adds no scientific validator or second storage format.

**Status: implemented and locally developer-qualified with 4.1.0-fg-types1.**
The repeated-run blocker is closed; production deployment and analyst usability
endorsement remain separate. Existing analyst profiles have not been upgraded.

- New study: a proposal can be recorded before terrain or surveys exist.
- Legacy study: documentary evidence and attributed recollection can be recorded
  without implying that the remaining archive ambiguity has been resolved.
- Each run records/revises one component: horizontal reference, vertical reference
  or elevation unit. The default basis is **Proposed**. Values are descriptions,
  not executable CRS or conversion instructions.
- Evidence and recorder are required. The recorder need not be the original maker
  and is not an approver. Read the report first: this thin form does not prefill
  saved values. Select the returned context for the next edit.
- New same-folder snapshots preserve earlier files, other components and linked
  evidence. A later report failure may leave the context; retain it and retry
  reporting through Review Saved Study Area. No automatic acceptance or terrain
  transformation occurs.

The exact [shared storage contract](../../../fluvgeo/dev/schemas/study-context.md#attributed-analysis-choices-development-9014)
owns validation and schema evolution. Attributed choices require schema 2 and
fluvgeo 2026.09.12.9014 or a compatible newer version; older readers deliberately
reject schema 2. Existing schema-1 contexts remain readable. Do not use this tool
with an older analyst runtime or silently upgrade that runtime.

## Developer verification

The explicit testthis wrapper suite uses retained Cole Creek geometry solely to
verify preservation; its analysis choices are synthetic, not recovered metadata.
The actual-provider qualification is separate:
`dev/scripts/qualify-qgis-provider.py --analysis-reference-context` with the usual
explicit runtime/input/output arguments. Use a new isolated output root and a
clearly labelled synthetic context folder. `--inspect-dialog-only` checks the
native Qt form's parameter roundtrip without running R. No responsive-preview
report fixture is created.

Qualification exercises schema-1 to schema-2 saving, adding/revising choices,
existing reviewer/name-note editor compatibility, free-text transport, failure
behavior, input preservation and direct-R agreement. It does not qualify
production deployment, source-to-derivative lineage, CRS transformations or
scientific acceptance. Analyst usability remains distinct from developer tests.

## Local qualification record — 2026-09-12

Evidence lives under ignored `dev/check-output/study-analysis-reference-v1/`.
The native form's labels/defaults and exact parameter roundtrip passed in
`dialog-final/` (Qt offscreen, with a supplied workstation font). This establishes
form transport, not an analyst usability endorsement.

The first actual-provider run (`provider/`) passed eight cases and direct-R
comparison using fgqgis 0.0.0.9015 and fluvgeo 2026.09.12.9014. The cases cover
schema-1 to schema-2 saving, a second component, revising one component, overwrite
refusal, no-change refusal, missing-evidence refusal, ordinary note editing, and
reopening with terrain-reference inspection. Stored text includes quotes,
literal backslashes, Unicode and newlines. Original/copied inputs and prior
snapshots remain unchanged; metadata assertions and scientific assessment do not
change. All choices are labelled synthetic; no Cole Creek analysis reference has
been established by this test.

That run exposed an existing Markdown/gt CSS boundary defect, also present in the
preceding backend demonstration. fluvgeo 2026.09.12.9015 protects the shared table
fragment using knitr raw HTML. The attempted final run in `provider-final/`
successfully produced corrected reports, then failed the repeat-run transport
checks below. Its name is historical, **not a qualification status**. The first
run remains supporting evidence, not sufficient deployment qualification.

The explicit testthis wrapper suite passed 275 assertions (45 for this new
wrapper), with no test failures, warnings or skips. After the presentation fix,
274 focused backend assertions passed, including all three actual report views.
The workstation's testthat-built-under-R-4.6.1 startup notice is distinct from
test warnings. Raw logs and runtime versions are retained beside the evidence.

### Historical blocker — resolved locally on 2026-09-13

- **Verified:** with QGIS 3.44.14, R Provider 4.1.0-fg-text1 and R 4.6.0,
  `provider-final/` generated `COMPONENT <- "2"`, `ANALYST <- 0`,
  `EVIDENCE <- 0`, `REPORT_VIEW <- "0"`, or `NEW_NAME <- 0` in later calls,
  despite the corresponding test inputs being numeric selections or text.
  The backend rejected these malformed values; the ordinary note edit failed.
- **Verified:** retaining Python algorithm/parameter/context objects did not
  resolve it. `provider-retained/` failed the expected **no change** refusal with
  a **REPORT_VIEW type** error instead. Negative cases now assert the intended
  error, not merely any failed execution. Neither replay is a passed qualification.
- **Verified:** 100 temporary and 100 retained serializer-only calls, plus 100
  native run/clone calls with execution replaced by a diagnostic collector, had
  no mismatches. Repeating the native diagnostic with Qt event processing also
  had none. These diagnostic-only replacements never run R or alter plugin files;
  results are in `transport-diagnostic/`, `clone-diagnostic/` and
  `event-loop-diagnostic/`. They do not demonstrate reliable full execution.
- **Inferred:** the defect is somewhere in the repeated QGIS/provider/harness
  boundary before scientific R evaluation; there is no evidence that gt formatting
  changes parameter definitions. **Unknown:** the precise cause, whether normal
  desktop/batch execution is affected, and the necessary maintained correction.

The next investigation captured parameter declarations, native/Python types and
generated assignments during a failing full execution. See the resolution below;
the uncertainty above describes the evidence available on 2026-09-12.

The fgqgis source package check passed (`Status: OK`, 201 ordinary assertions).
The limited fluvgeo 9015 check (no tests/examples/manual/vignettes) completed with
zero errors/warnings and the two existing notes: undeclared `methods` use and
existing globals/imports. It is not a full backend/live-service qualification.
Strict reproducibleai context validation passed in both repositories. A final
hash comparison found no input mismatches in any of the three full-run folders,
including the aborted replays. `runtime-packages-final.json` identifies the
current private library; the earlier inventory records its initial backend.
No production or prior analyst runtime was changed by that investigation.

## Local blocker resolution — 2026-09-13

**Verified:** native QGIS types remained correct while their Python parameter
classes sometimes disagreed; provider dispatch then chose the wrong conversion.
The isolated 4.1.0-fg-types1 candidate reconstructs only mismatched supported
definitions through QGIS's native variant-map API and requires exact preservation.
It does not coerce values or weaken R validation. The underlying binding/runtime
mechanism remains **unknown**. See the maintained
[correction, reproduction and limits](../patches/r-provider-parameter-types/README.md).

Two complete eight-case runs in ignored `dev/check-output/analysis-transport-v2/`
pass, including a traced run that corrects three real mismatches. Direct R agrees
on saved context, all report tables, exact free text and scientific assessment;
gt CSS, other records and original/copied inputs are preserved. The deterministic
regression separately passes six definition cases, four enum transport variants
and two explicit refusals. These runs use fgqgis 0.0.0.9015 and fluvgeo
2026.09.12.9015 in the existing private library, without changing it. The final
source inline-help edit identifies the new provider; executable `.rsx` content
is unchanged from the tested package. The prior package-check counts above are
historical evidence, not claimed reruns of those full checks.

Final fast package tests passed all 201 assertions with no test failures, warnings
or skips. Strict reproducibleai validation passed in fg-qgis-toolbox and fluvgeo.
Source and candidate provider hashes still match their staging manifest; current
source parameter declarations and executable R body match the tested package.
The R startup locale/build-version notices are separate from test results. No full
package rebuild or backend test-suite rerun was needed for this provider-only fix
and inline-help clarification; no fluvgeo source changed in this step.

Next scientific work: bounded source-to-derivative evidence binding in fluvgeo,
distinguishing catalog candidates, evidenced source associations and actual
preparation. Do not invent lineage or create a QGIS-only provenance schema.
No additional user retest is needed to close this developer blocker. Normal
desktop usability of this candidate, wider platform qualification, upstream
maintenance and production promotion remain separate.
