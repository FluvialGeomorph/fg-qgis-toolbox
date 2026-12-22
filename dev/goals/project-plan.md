# Project plan

## Current owner direction — reviewed 2026-12-22

Keep the proposed clipping form on hold. The initial owner-led
[charrette](../../../FG-architecture/dev/features/toolbox-redesign-charrette.md)
and [ADR-0007](../../../FG-architecture/dev/decisions/adr-0007-owner-led-toolbox-redesign.md)
were refined by [ADR-0009](../../../FG-architecture/dev/decisions/adr-0009-stepwise-open-source-workflow-migration.md):
FG Studio now proves owner-approved reusable fluvgeo replacements while this
client retains its own qualified scope. Do not restart the initial charrette,
infer client parity or expose an unapproved replacement merely because backend
implementation exists. Keep production ArcGIS and both manuals aligned.

The first design workflow was **Shiny: start a new project**, with QGIS tool views
designed alongside its minimal-input steps using the shared fluvgeo backend.
See [ADR-0008](../../../FG-architecture/dev/decisions/adr-0008-shiny-led-new-project-design.md).
Design forward to existing FG capabilities; do not assume one QGIS form per Shiny
screen. Production ArcGIS remains intact, with common-backend/manual convergence
deferred. Follow the [current FG Studio plan](../../../fgstudio/dev/goals/project-plan.md)
for its accepted and parked boundaries; neither that plan nor this clarification
authorizes another QGIS implementation slice.

## Outcome

Provide an incremental, open-source QGIS desktop workflow using the same fluvgeo
science as Shiny. Support Study Area configuration and description, terrain
development, forensic reconstruction of archived projects, and eventual FGDB
preparation without replacing production ArcGIS prematurely.

## Foundational workflow requirements

Follow the shared [reporting intent](../../../fluvgeo/dev/goals/reporting-intent.md)
when designing future tools:

- **New project / Define Study Area:** progressively capture customer purpose,
  candidate scope, Streams/Reaches and planned observations. Open choices are
  expected; do not require an archive, FileGDB staging or a completed acquisition.
- **Legacy project / Staging Report:** recover intended hierarchy and actual
  survey evidence from selected artifacts, preserve competing interpretations,
  and qualify the configured FileGDB-to-GPKG migration separately.
- Both work on one shared Study Area configuration and support a neutral
  **Study Area Report**. Terrain Development explains terrain inputs/processing/
  limitations using that same definition. Do not create duplicate schemas,
  mandatory report-per-step paperwork or a second client-side validator.

Retain human scope/segmentation decisions; automate mechanical bookkeeping.
Distinguish planned campaigns from actual Survey Events and open design choices
from missing historical facts. Test both entry cases before claiming general
configuration support. These are future tool requirements: the existing saved-
context reviewer and name/note editor are narrower. The first new-project starter
and report-view selectors are now implemented below; general configuration remains
open.

## Current scope

The owner has committed three future scientific improvements in the
[shared roadmap](../../../FGDB/dev/goals/scientific-traceability-roadmap.md):
vertical reference, survey-source provenance and analysis-variable units.
Expose shared fluvgeo capabilities through thin forms and selective report prompts;
do not implement a parallel QGIS metadata/units engine. This is not a blanket pause
on incremental development. The current Cole Creek feet confirmation and remaining
unknowns are recorded in [the metadata feature](../features/record-terrain-metadata.md#owner-clarification-2026-09-12).

**Resumed by the user, 2026-09-10:** the foundational new-project versus legacy
workflow clarification is recorded. The existing bounded name/note editor's
analyst run is technically verified and the user found its form crystal clear
and familiar from ArcGIS Pro Script tools. That trial is closed. This is a
shared-context building block, not yet a Define Study Area wizard or migration
converter. The accepted
[FileGDB staging -> GPKG desktop -> FGDB path](../../../FG-architecture/dev/decisions/adr-0005-analyst-staged-archive-migration.md)
is grounded in the new `FG-filedata` workspace folder. Complete staging schemas
and conversion qualification remain separate from this small desktop form trial.

Package and AI-assisted foundations are implemented. The first experimental
network-review wrapper now delegates to the fluvgeo Terrain Development report.
The actual QGIS R Provider can invoke fluvgeo and produce a report whose tables
agree with direct R, without changing source data. The observed environment
conflicts have been addressed. This establishes a working connection for one
read-only tool, not complete interoperability. See the
[qualification summary](../features/qgis-provider-qualification.md).

## Next bounded milestone

Current client increment after the shared-backend reference review: the existing
saved Study Area reviewer now exposes the opt-in `terrain_references` argument
as an unchecked checkbox. Its isolated QGIS execution agrees with direct R across
24 Cole Creek report tables, preserving original/copied inputs. See the
[backend contract](../../../fluvgeo/dev/schemas/terrain-reference-review.md#saved-study-area-integration-development-9012).
Do not introduce a second inspector, automatic metadata acceptance or an AI
dependency. Only this reviewer changes; previous analyst profiles and production
runtimes remain unchanged. The shared source-to-derivative persistence design is
the next backend gap, not an additional requirement for this review checkbox.
The bounded review option is developer-qualified; no repeat runtime-discovery or
cancellation trial is needed. The shared backend now implements explicit,
attributed analysis-reference choices in new schema-2 context snapshots, keeping
source declarations and actual transformation evidence separate. The
[Record Study Analysis Reference form](../features/record-analysis-reference.md)
now exposes this backend. The intermittent pre-R parameter-type defect is resolved
for this bounded developer workflow by the isolated 4.1.0-fg-types1 provider
correction: two complete eight-case replays agree with direct R, including one
that corrects real native/Python type disagreements. See the feature record for
evidence and limits. No repeat analyst test or automatic profile upgrade is needed
to close this developer blocker. Old contexts stay schema 1; older installed backends
deliberately reject schema 2. No production/analyst profile has been upgraded.
This is not automatic metadata recovery. The shared-backend source-to-derivative
evidence binding must distinguish a discovered
catalog candidate from a supported source association and an actually performed
preparation step. Do not infer archived lineage, turn a project choice into a
file declaration, or add a QGIS-only provenance model.

The shared backend now implements the first
[terrain source-use evidence binding](../../../fluvgeo/dev/schemas/terrain-source-use.md)
in development 2026.09.13.9016: candidates, attributed use accounts and rejections
pin inventoried terrain fingerprints in schema-3 contexts. This is not complete
source-asset/processing lineage. The thin
[Record Terrain Source Use form](../features/record-terrain-source.md) is now
implemented and developer-qualified in a NEW isolated compatible runtime. All
nine actual QGIS cases and direct-R comparisons pass, including preservation by
ordinary editing and review. Older backends reject schema 3; the existing analyst
profile and qualified schema-2 trial library remain unchanged. The subsequent
shared backend now [retains selected supporting metadata and processing records](../../../fluvgeo/dev/schemas/retained-terrain-evidence.md)
in schema-4 snapshots, checking copy integrity without inferring execution. The
[Retain Terrain Evidence form](../features/retain-terrain-evidence.md) now exposes
this operation in a NEW compatible runtime: eleven actual QGIS cases and direct-R
comparisons pass. Existing 9016 libraries cannot read schema 4 and are not upgraded. Real archive recovery,
source-product/recipe modeling, analyst usability and runtime promotion remain
separate from synthetic testing.

The shared schema-5 [preparation account model](../../../fluvgeo/dev/schemas/terrain-processing-accounts.md)
now records ordered, attributed steps with explicit unknowns. The new
[Document Past Terrain Processing form](../features/record-terrain-preparation.md)
adds CSV transport and a blank template, not a second provenance validator.
It is developer-qualified in a NEW compatible runtime: eleven actual QGIS cases
and direct-R comparisons pass. The returned analyst run preserves inputs and
saves the account correctly. CSV editing and form layout are accepted; purpose
clarity was not. The help and packaged guide now explain optional past-work
recovery, free-text operations and the distinction from a future-work checklist.
No repeat analyst trial is required. Existing profiles remain frozen.

Next prioritize actual user-facing processing with automatic capture of observed
inputs, parameters and outputs in the shared backend, rather than asking analysts
to retype new-tool history. Select and qualify one bounded operation first; its
scientific method is not chosen by this account table. Normalized product linkage
and execution records remain separate from retrospective accounts. Do not invent
an operation vocabulary or claim this clarification implements execution.

The [one-edit analyst return](../features/review-study-area.md#analyst-editor-return-2026-09-10)
passes technical review: the requested name is exact, blank ADD_NOTE preserves
existing notes, other context and inventoried inputs are unchanged, and report
tables agree with direct R. The analyst confirmed clarity and familiarity; no
repeat execution or developer work is assigned to the analyst.

**Implemented next slice:** [Start Study Area](../features/start-study-area.md)
creates a named draft and optional scope notes using the shared context, with a
short Define Study Area report. It requires no archive, terrain or completed
survey. Actual isolated QGIS execution and offscreen form qualification passed
on 2026-09-11. The one-start analyst return is technically verified; the user
explicitly defers report feedback and asks development to proceed. The next slice
is implemented and developer-qualified: explicit report-view selection on
reopening/revision, preserving the existing
Terrain Development default and the frozen analyst library/profile. Do not call
this a general planning wizard. See [the report-view contract](../features/review-study-area.md#report-view-selection-2026-09-11).
The execution history below remains supporting evidence, not extra assigned work.
No repeat analyst run is required now. The completed boundary increment is
[Set Study Area Boundary](../features/set-study-area-boundary.md): explicitly
attach an extent and rationale to the same identity, with a new context and mapped
Define Study Area report. General Stream/Reach editing remains separate.

The user has now confirmed that the stepwise report is clear. The current increment
implements [Define Initial Study Streams](../features/define-study-streams.md), accepting
names-only drafts or deliberately chosen names/areas, preserving Study Area
identity and refusing replacement of existing Stream/hierarchy records. The user
accepted this report increment. [Add Study Reaches](../features/add-study-reaches.md)
now records progressive, explicit parent assignments while preserving existing
identities. [Set Reach Areas](../features/set-reach-areas.md) now assigns explicitly
keyed polygons and revises selected existing areas. Mixed missing/supplied areas
remain outside schema 1. The legacy test uses a documented DEM-extent candidate:
historical Reach polygons were not required. [Record Survey Event](../features/record-survey-event.md)
now captures explicitly evidenced acquisitions under saved Reaches, retaining
unknown date parts. Planned/undated work stays in notes, not invented event rows.
The [Associate Event Terrain](../features/associate-event-terrain.md) increment now
connects local GeoTIFFs to recorded events using shared intake tooling, with new
manifest/context/report outputs and preserved earlier file snapshots.
The [coverage experiment was withdrawn](../features/terrain-coverage-review.md):
intentional NoData masks are not missing data and rectangle occupancy is not a
quality score. [Record Terrain Metadata](../features/record-terrain-metadata.md)
now captures evidenced unknown vertical fields without altering terrain. Next
exercise this with actual source metadata; comparison-specific AOIs and grid
choices require separate scientific review.
Grid availability alone is not comparison readiness. Partial-area persistence, structured plans and general
event editing/reconciliation remain separate gaps. Do not infer complete
segmentation or create Survey Events automatically.

The analyst trial has been returned and reviewed: desktop report generation
works, but Cancel was delayed and a complete report remained after QGIS reported
failure. See the [return findings](../features/qgis-provider-qualification.md#analyst-trial-return-2026-09-09).

An isolated provider candidate now passes eight cancellation/exit regression
cases and the real Cole Creek/direct-R comparison. It checks cancellation without
waiting for R console output and returns no successful results for canceled runs.
See [the measured candidate results](../features/qgis-provider-qualification.md#cancellation-candidate-2026-09-09).

The [candidate desktop check](../features/qgis-provider-qualification.md#desktop-cancellation-confirmation-2026-09-09)
is now complete: the log confirms the candidate, the analyst reports immediate
cancellation, and no requested HTML was left behind. No further repetition of
this analyst test is needed. The
[upstream/maintenance review](../patches/r-provider-cancellation/README.md#maintenance-review-2026-09-09)
is complete, with a local contribution draft and an upstream-first recommendation.
Publishing that draft and adopting a maintained provider remain separate choices;
the candidate does not change the official plugin, existing profile, R scientific
methods or production deployment. The bounded cancellation test is closed;
broader release/dependency qualification remains separate.

The next slice is implemented: [Review Saved Study Area](../features/review-study-area.md)
reopens supplied hierarchy, event inventory, notes and pinned local evidence links
through fluvgeo's new context GeoPackage. It reuses the existing report and
validation, not another scientific implementation. The Cole Creek folder demo
now saves this context and renders from the reopened records.

The saved-context desktop trial is complete: the analyst reports everything ran
as expected with no confusion. Processing history confirms success, all 19 report
tables match direct R apart from validation time, and copied input hashes are
unchanged. See [the closure](../features/review-study-area.md#analyst-return-and-closure-2026-09-10).
No further runtime or cancellation repetition is needed for this bounded slice.

The [first bounded editor](../features/review-study-area.md#bounded-editing-step-2026-09-10)
now changes an existing Study Area display name and/or appends a scope note, saving
a new same-folder context and refreshed report through fluvgeo. It preserves all
other records and linked evidence. Free-text entry exposed a provider escaping
defect; a separate development text correction is part of this qualification, not
an update to the analyst's installed profile. Next qualify this small editing form
with the analyst before expanding into hierarchy/AOI/event configuration. No
automatic identity reconciliation, in-place overwrite or enterprise loading is
implied. Production dependency/provider promotion remains separate.

Success requires direct-R agreement **and** actual provider execution, useful
inline help, explicit failures and unchanged source evidence. Package tests alone
do not authorize promotion. Do not expand into terrain extraction, archive-wide
migration or enterprise loading as part of that first wrapper.

## How this advances the larger workflow

The original tool still accepts only a network bundle. The new context entry point
reopens explicitly saved parent records and terrain links; it does not infer these
from a network. Missing context remains visible.
Use the returned desktop trial's feedback and the
[fluvgeo plan](../../../fluvgeo/dev/goals/project-plan.md) to select the next
study-context capability. Complete folder binding, broader client qualification
and deployment remain separate work. The accepted GeoPackage-vector/GeoTIFF-terrain
folder design is unchanged; runtime maintenance is not an ongoing research goal.
