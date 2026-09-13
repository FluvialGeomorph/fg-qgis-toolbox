# Checkpoint: Analysis-reference repeated-run transport

- Updated: 2026-09-13
- Status: complete (bounded local developer qualification)

## Objective

Complete developer qualification of Record Study Analysis Reference without
silently changing field types, weakening validation or upgrading analyst profiles.

## Current state

Form/backend integration and repeated-run qualification are complete using the
isolated 4.1.0-fg-types1 candidate. Native QGIS definitions remained correct but
their Python classes sometimes disagreed, producing incorrect provider dispatch.
Exact native-definition reconstruction corrects that boundary without coercing
values. The underlying binding/runtime mechanism remains unknown. See the
[feature evidence and limits](../../features/record-analysis-reference.md#local-blocker-resolution--2026-09-13).

## Completed

- fgqgis 0.0.0.9015 form and inline help; 275 testthis assertions (45 new),
  201 ordinary package assertions and package check OK.
- Schema-2 saved choices preserve prior snapshots and other edits in direct R.
- fluvgeo 2026.09.12.9015 protects gt CSS through Markdown; 274 focused backend
  assertions passed. Scientific logic/storage are unchanged by that formatting fix.
  Its limited package check has zero errors/warnings and two existing notes;
  full backend tests/examples and live services were not rerun.
- Native form parameter roundtrip passed. No user trial or production upgrade.
- Strict reproducibleai validation passed in both repositories. Final copied-input
  hashes match for the successful run and both aborted replays.

## Closure

Two full eight-case workflows pass, one while correcting three real mismatches.
Both agree with direct R and preserve inputs, other records, exact text and gt CSS.
Six deterministic native-definition cases, four enum transport variants and two
explicit refusals also pass. See the
[maintained correction](../../patches/r-provider-parameter-types/README.md).

## Evidence and verification

Ignored root: `dev/check-output/study-analysis-reference-v1/`.
`provider/` passed with backend 9014. `provider-final/` (despite its name) and
`provider-retained/` failed with backend 9015. Both retain commands/logs/outputs.
The current private `r-library/` has fgqgis 9015, fluvgeo 9015 and gt 1.3.0.
The earlier provider input remains unchanged at
`dev/check-output/study-edit-v1/plugin-final/processing_r` (4.1.0-fg-text1).
Runtime: QGIS 3.44.14; registry R 4.6.0; use workspace workstation routing.

Closure evidence: `dev/check-output/analysis-transport-v2/`, including `traced/`
(baseline failure), `candidate-traced/` and `candidate-repeat/` (passed),
`native-view-regression-final.json`, and the hash-pinned `plugin/candidate.json`.

## Next safe action

Return to bounded source-to-derivative evidence binding in the shared fluvgeo
backend. Keep catalog candidates, evidenced source association and actual terrain
preparation separate. This closed checkpoint is not a deployment authorization.

## Blockers or decisions

No additional analyst testing is requested to close this developer defect. All
archival inputs and prior profiles remain unchanged. Wider runtime/desktop
qualification, maintained-provider adoption and production promotion are separate.
