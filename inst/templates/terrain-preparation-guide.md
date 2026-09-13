# Document past terrain processing

This optional tool records **what was done to an existing DEM**, according to
project records or an owner's recollection. It is especially useful when recovering
an archived project. It is not a terrain-processing tool or a checklist of work
required for a new project.

## Should I use this tool?

- **Recovering past work:** use it if you can describe at least one supported
  operation. A partial account is useful; explain gaps in QUALIFICATIONS.
- **No processing history recovered:** skip this form and retain that uncertainty
  in study notes. Do not invent a row to satisfy the form.
- **Planning or performing new work:** use the study's configuration/report to
  review open decisions, then an appropriate processing tool for the operation.
  This CSV neither chooses nor runs that tool. The current report is not a
  complete terrain-production workflow or scientific dependency schedule.

## What goes in the CSV?

Copy the neighboring `terrain-preparation-steps.csv` template. Keep its seven
headers. Add one row per supported past operation, in the order your evidence
supports. Describe actions at the level your records support; do not reconstruct
every mouse click. If sequence or intermediate work is uncertain, say so in
QUALIFICATIONS. Save as UTF-8 comma-separated text, using ordinary CSV quoting
for commas, quotes or embedded newlines.

| Column | What to enter | Illustrative entry, only if supported |
| --- | --- | --- |
| `operation` | Required plain-language description of past work. | Convert elevation values |
| `input_description` | What that operation consumed. | Intermediate DEM, elevations in meters |
| `output_description` | What that operation produced. | Analysis DEM, elevations in international feet |
| `parameters` | Settings or expression as recorded; never executed here. | DEM / 0.3048 |
| `software` | Application or tool that performed the work. | ArcMap Raster Calculator |
| `software_version` | Version, if recovered. | Leave blank when unknown. |
| `execution_time` | When the work occurred, at the precision known. Not today's recording date. | Leave blank when unknown. |

These examples are **not a prescribed workflow or recovered project history**.
Unit conversion does not establish or transform a vertical datum. Leave every
unsupported optional cell empty; literal `NA` is saved as text, not an unknown.
Do not add a row-number column.

## What vocabulary should I use?

There is **no controlled vocabulary for operation names** in this account model.
Use understandable wording from the record, with explanation where needed. Names
and parameter text do not select algorithms, trigger actions or certify methods.

The form's BASIS choices are controlled: **Project record** or **Owner
recollection**. Choose the actual basis, not a future proposal. ASSOCIATION_ID
must be an existing source-use claim ID from the report. PROCESSING_ID is a new
local account ID you choose. Optional EVIDENCE_ID refers to a retained processing
record for that same claim, not an arbitrary filename. QUALIFICATIONS explains
support and limitations; ANALYST identifies who is recording this account.

## What does Run do?

It reads the CSV and saves its text, declared order, links and attribution in a
new Study Area context GeoPackage, then creates a report. Blank details appear as
unknown. It does not modify terrain, execute expressions, fetch references,
promote source-use status or establish scientific comparability. The CSV itself
is not automatically copied as evidence. Continue with the newly saved context;
keep prior snapshots and the linked project folder together.

In existing reports, this account appears under **Recorded terrain preparation**.
Its recovery suggestions concern historical evidence, not processing commands or
a requirement to fill every optional field. Recover details that matter to the
decision at hand; unsupported details stay unknown. A missing fact can still limit
a particular scientific comparison without blocking all study configuration.

## New processing: development direction, not implemented here

FG's execution tools should capture their actual inputs, parameters, software,
outputs and outcome automatically. Analysts should choose methods and review
results, not retype tool-observed history into this CSV. Automatically observed
records must remain distinguishable from these retrospective accounts. This form
does not yet supply that execution capability.
