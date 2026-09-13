# Record Terrain Source Use

## Purpose and boundary

The experimental `.rsx` form delegates to
`fluvgeo::record_study_terrain_source()`. It records one explicitly identified
candidate, attributed use account or rejection; it does not search catalogs,
interpret free text as a processing recipe, or infer historical lineage.
The [shared backend contract](../../../fluvgeo/dev/schemas/terrain-source-use.md)
owns all scientific meaning, validation, fingerprints and schema-3 persistence.

The form starts with the saved context, local claim ID and exact terrain artifact
ID. The analyst supplies a namespaced source reference, consulted metadata/archive
record, readable description, optional edition, state, evidence basis and
attribution. Candidate is the default; blank edition remains unknown. Reusing a
claim ID explicitly revises only permitted fields in a NEW same-folder snapshot.
No auto-prefill is implemented: consult the current report before revising a claim,
then use the returned context for the next edit. Earlier snapshots remain intact.

Missing/changed terrain remains a separate finding, not a reason to infer another
source. Source references are text, not fetched or fingerprinted source assets.
Noncataloged archives work through a documented local source namespace. All three
report views show the same saved facts and next actions with collapsed evidence.
The form does not establish an exact source edition, processing history,
independent survey, scientific comparability or acceptance.

## Runtime and verification procedure

Requires fgqgis 0.0.0.9016, fluvgeo 2026.09.13.9016 or compatible newer backend,
the isolated 4.1.0-fg-types1 provider, gt and Pandoc. Earlier readers refuse schema
3; do not overwrite the analyst runtime or previous qualified libraries. The
native parameter-view correction is reused unchanged, not re-investigated here.
The source-use increment introduces no package R API or scientific backend changes.

- Fast package tests check discovery, complete inline help, defaults and dependency
  failures; the explicit testthis wrapper suite compares the actual R body with
  direct fluvgeo calls and hashes retained fluvgeodata Cole Creek geometry.
- `prepare-terrain-source-fixture.R` takes an installed private library, existing
  synthetic-labelled context and NEW fixture directory. It copies only that context
  and its linked manifest/network/assets, preserving relative paths and hashes.
  Source-use claims are synthetic, never recovered Cole Creek provenance.
- `qualify-qgis-provider.py --terrain-source-context` uses the identified private
  runtime and a NEW output root. `--inspect-dialog-only` checks native form values,
  including the optional blank edition, without running R. Full execution exercises
  three states/report views, repeated edits, intended refusals, ordinary-editor
  preservation and fresh schema-3 review. Direct-R comparisons verify stored data
  and report tables, not merely that HTML files appeared.

No separate responsive-preview report or production deployment is created.
Developer qualification is not an analyst usability endorsement. Normal desktop
usability and future promotion remain separate from deterministic transport tests.

## Local evidence — 2026-09-13

Ignored evidence root: `dev/check-output/terrain-source-use-v1/`. The new private
library contains installed fgqgis 0.0.0.9016 and fluvgeo 2026.09.13.9016, with the
previously provisioned gt dependency stack copied rather than upgraded in place.
The QGIS 3.44.14 native dialog (`dialog/`) registers `r:fgrecordterrainsource`,
preserves all 15 parameters (including blank edition), and verifies full enum
labels/defaults. Its standard scrollable form and inline help were visually
inspected; this is an offscreen developer check, not a human usability endorsement.

Fast package tests passed 218 assertions. The explicit testthis wrapper suite
passed 320 assertions, including 45 for this editor, with zero failures, test
warnings or skips. The separate startup notice that testthat was built under R
4.6.1 is not a test warning. These tests exercise the wrapper body; actual QGIS
transport is qualified separately below.

The full installed QGIS workflow (`provider/`) passed all nine cases: candidate,
second recorded-use account, explicit rejection, four intended refusals, ordinary
note editing and fresh schema-3 review. Direct R comparisons verified the saved
context, exact multiline/Unicode text, unknown edition, all three report views,
fresh reference-review tables, unchanged other records and scientific assessment.
Original/copied inputs and earlier snapshots retained their hashes. The final
report is `provider/study review.html`; every source claim is labelled synthetic.

The source package built and `R CMD check --no-manual --no-vignettes` completed
with **Status: OK**, including normal package tests. Check used
`_R_CHECK_FORCE_SUGGESTS_=false`; suggested fluvgeodata and testthis were unavailable
in that check library, but were exercised in the separate explicit suite above.
Offline repository-index and Windows `du` diagnostics are retained in the logs.
Strict reproducibleai validation passed for fg-qgis-toolbox and fluvgeo, with only
expected repository-owned scaffold-change notices. Installed wrapper hashes match
source, and the reused provider candidate hashes are unchanged. No commit,
production deployment or analyst-profile update was performed.

This completes the thin-form developer qualification. The remaining provenance
gap is retaining exact consulted source assets/metadata and processing evidence,
not another QGIS-specific data model. Analyst usability, deployment and recovery
of real archive source identities are not established by this test.
