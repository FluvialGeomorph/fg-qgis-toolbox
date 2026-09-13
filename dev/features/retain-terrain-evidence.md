# Retain Terrain Evidence

## Purpose and boundary

The experimental `.rsx` form delegates to
`fluvgeo::retain_study_terrain_evidence()`. An analyst selects a supporting file,
identifies its existing source-use account, and records its reference, relevance,
limitations and attribution. Metadata snapshot is the default; Processing record
does not mean verified execution. The form does not fetch, parse, open or execute
documents, promote claims, or implement another provenance model.

The [shared backend contract](../../../fluvgeo/dev/schemas/retained-terrain-evidence.md)
owns copying, fingerprints, safe paths, append-only records and schema-4 storage.
Help explicitly describes the extra retained copy below the linked manifest's
folder, beside the unchanged terrain inventory. The returned context is a new
same-folder snapshot. Keep the whole folder together. A partial failure may retain
a reusable copy or saved context; retry must not delete earlier evidence.

The operation preserves an analyst-selected record, not a source-product inventory,
processing recipe or scientific acceptance. Source references may be noncataloged
archives. Missing historical facts remain unknown. Select only material suitable
for the project's access controls; no automatic redaction/classification occurs.

## Runtime and verification

Requires fgqgis 0.0.0.9017 and fluvgeo 2026.09.13.9017 or compatible newer versions,
the isolated provider 4.1.0-fg-types1, gt and Pandoc. Existing profile/library copies
are not upgraded. Earlier backends refuse schema 4. Existing reviewer, note editor,
analysis-reference and source-use forms receive help clarification only, not new
scientific or persistence code.

- Fast tests check script discovery, inline help, defaults and dependency errors.
- The explicit testthis suite exercises the actual body against direct R, preserving
  fluvgeodata geometry/archive hashes and exact binary/text values.
- `prepare-terrain-source-fixture.R ... --source-claims` creates a NEW minimal
  fixture from a synthetic-labelled schema-3 context and its pinned dependencies,
  plus clearly synthetic selected metadata/log files. It leaves source folders intact.
- `qualify-qgis-provider.py --terrain-evidence-context` checks the native form with
  `--inspect-dialog-only`, or executes the complete installed workflow in a NEW
  output root. The full mode tests both roles, intended refusals, ordinary editing,
  and fresh matching/changed/missing-copy reports against direct R. Only a separate
  developer-owned relocation copy is modified to exercise integrity findings.

Developer qualification does not establish analyst usability, real archive lineage,
cross-platform support or production deployment. No responsive-preview fixture or
repeat cancellation trial is required for this increment.

## Local evidence

Ignored evidence root: `dev/check-output/terrain-evidence-v1/`. The native
QGIS 3.44.14 dialog registers `r:fgretainterrainevidence`, preserves all twelve
parameters and verifies full enum labels/defaults, generic file selection and
multiline text. Its standard scrollable form and inline help were visually
inspected offscreen; this is not an analyst usability endorsement. Fast package
tests passed 234 assertions with zero failures, test warnings or skips.

The final explicit testthis suite passed 351 assertions, including 31 for the new
adapter, with zero failures, test warnings or skips. The initial new test omitted
the existing fixtures' scoped spatial-environment setup and was correctly refused
by the runtime guard; only that test setup changed. The guard and provider were
not weakened. Startup locale notices during installation and the testthat/R-version
notice are separate from test results. Both installed packages are development
9017 in a new private library; prior libraries are unchanged.

The installed QGIS workflow passed all eleven cases: metadata retention, processing
record retention, five intended refusals, ordinary note editing, schema-4 review,
and changed/missing-copy reviews after relocation. Direct R verified the context
(apart from expected retention timestamps), literal text and file bytes, all three report views, fresh integrity tables and
unchanged scientific assessment/source claims. Original and copied inputs retained
their hashes; only a separate synthetic integrity-test copy was deliberately
changed/removed. The primary report is `provider/study review.html`. No source
claim in this experiment establishes real Cole Creek provenance.

This completes the thin-form developer qualification. The subsequent shared
schema-5 preparation-account increment has a
[separate thin form](record-terrain-preparation.md); it does not turn retained
documents into verified execution. Normalized source-product lineage remains separate. Analyst
usability and production promotion are not inferred from these tests.

The source package built and `R CMD check --no-manual --no-vignettes` completed
with **Status: OK**, including normal package tests. Check used
`_R_CHECK_FORCE_SUGGESTS_=false`; fluvgeodata/testthis were unavailable in that
check library but exercised in the separate explicit suite above. Offline index
and Windows size-utility diagnostics are retained in logs. Strict reproducibleai
validation passed for both repositories, with only expected repository-owned
scaffold notices. Installed wrapper files match source and the reused provider
candidate hashes are unchanged. No package R API changed, so no roxygen generation
was needed. No commit, production deployment or existing analyst-profile upgrade
was performed; the fluvgeo changes in this increment are documentation only.
