# Document Past Terrain Processing

Previously displayed as Record Terrain Preparation. The stable algorithm ID is
unchanged. See the packaged [analyst field guide](../../inst/templates/terrain-preparation-guide.md)
for when to use this optional recovery tool, all seven fields and vocabulary.

## Analyst outcome

The experimental form records one ordered preparation account through
`fluvgeo::record_study_terrain_processing()`. The analyst selects an existing
source-use claim, supplies the steps, and records support, limitations and
attribution. A retained processing document is optional. The report shows the
supplied steps, unknown details and next actions; no processing is executed.

Copy `inst/templates/terrain-preparation-steps.csv`, add one row per supported
step in the declared order, and save it as **UTF-8 CSV**. In an installed package,
the template is in `templates/`, beside `rscripts/`. Its header-only state is
intentional: it supplies column names, not invented preparation history.

The seven columns are operation, input_description, output_description,
parameters, software, software_version and execution_time. Only operation is
required per row. Leave other cells empty when unknown. Standard CSV quoting
preserves commas, quotes and multiline text. Literal `NA`, numeric-looking values
and partial dates remain text; a blank cell becomes a typed unknown. Do not add
an index/row-number column, formulas to execute, or invented values to complete
the table. The whole table describes one account against one source-use claim.

The CSV is read without modification. Parsed values are saved in the new context;
the CSV itself is not automatically retained or copied. If an original processing
document is evidence, retain it explicitly with Retain Terrain Evidence and
supply that evidence ID. The shared backend enforces its role and association.
Descriptions do not resolve exact input products or establish verified execution.

## Ownership and compatibility

The adapter only parses CSV transport, maps strict enum values and optional text,
and calls fluvgeo. It does not duplicate account validation, sequence assignment,
claim/evidence constraints, persistence or reporting. Malformed encodings/CSV fail
visibly; unsupported columns, missing operations and invalid links are refused by
the backend. No new runtime dependency is added.

Requires fgqgis 0.0.0.9018, fluvgeo 2026.09.13.9018 or compatible newer versions,
gt, Pandoc and the separately qualified provider 4.1.0-fg-types1. Accounts use
context schema 5; earlier readers refuse them. Existing profiles and libraries
remain unchanged. Related reviewer/editor help explains the new compatibility
boundary without changing those tools' bodies.

Keep earlier snapshots and the complete project folder. Corrected accounts use
new IDs and an explicit qualification; no automatic supersession is selected.
If a report fails after saving, keep the new context and retry its review. This
does not establish source use, execute a transform or change scientific assessment.
See the [shared contract](../../../fluvgeo/dev/schemas/terrain-processing-accounts.md).

## Verification

Development evidence is under `dev/check-output/terrain-processing-v1/`.
The testthis suite uses retained Cole Creek 2006 geometry only to verify preservation;
terrain/source/preparation accounts are explicitly synthetic. It compares actual
wrapper results with direct R and tests CSV/UTF-8/BOM/text/unknown handling,
refusals, prior-file hashes and backend-equivalent reports.

`qualify-qgis-provider.py --terrain-processing-context` accepts the backend's
synthetic example `retained.gpkg` and a NEW output root. It checks the native form
with `--inspect-dialog-only` or runs both evidence bases, blank/document references,
intended refusals, ordinary editing and all report views against direct R. The
expected steps come from an independent JSON table, not the wrapper's CSV reader.
No archive preparation facts or original source bytes are changed.
Resolve and set `RSTUDIO_PANDOC` in the launching process using the workspace
workstation instructions; setting it in a previous shell call does not configure
this QGIS subprocess. The full run needs report dependencies, unlike form inspection.

On 2026-09-13, fast package tests passed **253 assertions** and the explicit
testthis wrapper suite passed **392**, including **41** for this adapter. Both
finished with zero failures, test warnings or skips. The native QGIS 3.44.14 form
registered `r:fgrecordterrainprocessing`, preserved all eleven parameters and
passed enum/default, optional-text, file and multiline round-trip checks. Its
standard offscreen form was visually inspected; this is not an analyst trial.

The final `provider-qualified/` run passed all **eleven cases**: two recording
paths, seven intended refusals, ordinary editing and schema-5 review. Direct R
verified exact CSV text, unknowns, row order, account/context equality apart from
expected recording timestamps, all three report views, unchanged scientific
assessment and preservation by ordinary editing. Original and copied input hashes
are unchanged. Both packages are development 9018 in the new private library;
the reused provider is 4.1.0-fg-types1. No provider patch was needed.

The first `provider/` run omitted RSTUDIO_PANDOC in its launching process. It saved
the account but correctly reported a rendering failure. Supplying the workstation
Pandoc path enabled read-only recovery (`provider/recovered-report.html`) without
changing the saved context bytes. The full test then used a NEW output root.
This was a developer runtime setup omission, not a CSV or provenance defect;
no backend guard was weakened and no earlier output was deleted or overwritten.

The primary final report is `provider-qualified/study review.html`. Qualification
does not establish analyst usability, real archive lineage, a cross-platform
support matrix or deployment. Existing analyst profiles/libraries are unchanged.

The source package built and `R CMD check --no-manual --no-vignettes` completed
with **Status: OK**, including the normal package tests. The explicit testthis
integration suite ran separately as recorded above; check used
`_R_CHECK_FORCE_SUGGESTS_=false`. Environmental startup, offline-index and Windows
size-utility diagnostics are retained in logs. Strict reproducibleai validation
passed for both repositories with only expected repository-owned scaffold notices.
Installed scripts and the blank template match source; the provider candidate's
hashes were rechecked unchanged. No package R API changed, so no roxygen generation
was required. fluvgeo changes in this increment are documentation only. No commit,
production deployment or existing analyst-runtime upgrade was performed.

## Analyst return and clarification — 2026-09-13

Verified from `analyst-trial/`: the saved account contains the two CSV rows in
order, basis PROJECT_RECORD, claim `example-source`, evidence `example-note`,
recorder attribution and qualification `None.`. CSV bytes equal the original
example; an analyst wording edit is not claimed. The report contains those
operations, qualification and explicit unknowns. Removing only the new account
from the reopened result reproduces the prior context exactly, and fresh
scientific assessments agree. All 63 frozen input/runtime files match trial
hashes. Returned files, including the additional publication-stage GeoPackage,
are preserved; no cleanup or creation-tool rerun was performed.

The analyst accepts CSV editing and the form layout but could not tell what
to enter, which vocabulary to use or whether steps would execute. This is useful
negative evidence about purpose clarity, not an endorsement of the old guidance.
The synthetic example and `None.` qualification do not establish recovered
archive provenance. This bounded trial is closed; no repeat analyst run is needed.

Development help now explicitly says past work, optional recovery, free-text
operations and no execution. The packaged field guide gives examples and explains
the controlled BASIS choices separately. Display name changes only to Document
Past Terrain Processing; stable IDs, parameter declarations, executable code and
schema are unchanged. The installed trial runtime and its original report remain
frozen, so they still show the older label. Fast package tests pass; parsed code
and all non-display metadata match the qualified installed wrapper. This help-only
change does not claim new provider or scientific qualification.

The updated source package also builds and passes `R CMD check --no-manual
--no-vignettes` with **Status: OK**, including its normal tests. Evidence is in
`dev/check-output/terrain-processing-help-v1/`. Check used
`_R_CHECK_FORCE_SUGGESTS_=false`; unavailable fluvgeodata/testthis, offline index
lookups and the Windows size utility emitted environment diagnostics. The
unchanged executable wrapper's integration/provider suites were not repeated for
this help-only increment. No production install or analyst-profile update occurred.
Strict reproducibleai validation passes for both repositories, with only
repository-owned scaffold-change notices.

## Next boundary

For new processing, prioritize a bounded user-facing execution capability in the
shared backend, with automatic capture of actual inputs, parameters, software,
outputs and outcome. Analysts choose methods and review results; manual account
entry must not become required duplicate bookkeeping. The exact first operation
and its scientific contract remain to be selected; no executable recipe registry
or operation vocabulary is adopted here. This requirement is not implemented by
renaming the form. Retrospective accounts must stay distinguishable from observed
execution. Normalized source-product linkage remains shared-backend work.
