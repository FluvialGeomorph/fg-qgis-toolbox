# Your terrain-preparation trial

**Closed on return, 2026-09-13. No repeat run or table edit is requested.**
The analyst accepts the layout and CSV mechanism; questions about purpose and
vocabulary are addressed in the [new field guide](../../inst/templates/terrain-preparation-guide.md).
The [return review](../features/record-terrain-preparation.md#analyst-return-and-clarification--2026-09-13)
separates verified output from usability findings. Instructions below preserve
the original test, not a current assignment. The trial keeps its old display name.

**One table edit, one QGIS run, then report feedback.** Everything is synthetic;
there is no historical provenance to research or certify in this exercise.

Trial folder:
`dev/check-output/terrain-processing-v1/analyst-trial/`.
The isolated QGIS window is titled **Analyst trial - Record Terrain Preparation**.
Its paths, source claim, evidence ID and report view are already filled in. It
does not run automatically. Leave those settings unchanged for this trial.

1. Open `steps.csv` in that folder with your preferred CSV/text editor. Change
   the first operation, `Derive DEM`, to your preferred wording. Keep the seven
   column headers and two rows. Leave unknown software versions and dates blank.
   Save as UTF-8 CSV in the same location. `steps-original.csv` is the unchanged
   developer baseline; do not edit that file.
2. Return to the prefilled QGIS form. Enter your name in **ANALYST**. In
   **QUALIFICATIONS**, add a short note such as “Synthetic interface trial;
   wording edited by me, not recovered project history.” Run **once**.
3. Open `analyst-report.html` in the trial folder. Find **Recorded terrain
   preparation**. Confirm your wording, step order and qualification appear,
   and that the fields you left blank are shown as unknown.
4. Tell us whether editing the table and using the form felt natural or tedious,
   and whether the report clearly separates the account from verified execution.
   Save the QGIS Processing log as `analyst-log.txt` in the trial folder if practical;
   keep any error text if the run fails.

**That finishes your part.** No Cancel test, second run, package installation or
developer checks. Leave outputs in place. If reporting fails, do not delete the
saved context or run again over the same destinations; tell us what happened.

Outputs are `input/analyst-context.gpkg` and `analyst-report.html`. Your normal
QGIS profile, earlier trials, source archives and installed production R packages
are untouched. No maps or scientific acceptance are expected from this small fixture.

## Developer record — not assigned to the analyst

`prepare-preparation-desktop.py` verifies the completed eleven-case qualification
and direct-R evidence, copies only the synthetic context and its terrain/evidence
dependencies, stages the hash-verified 4.1.0-fg-types1 plugin, and creates a new
desktop-compatible QSettings profile. It reuses the frozen 9018 private R library.
The initial PyQt import needed the same explicit OSGeo DLL directories used by
the existing qualification harness; preparation was rerun before any trial folder
had been created. No installed provider or package was modified.

`trial.json` pins input files, provider/scripts and backend code. Only `steps.csv`
is intentionally editable before launch; its original copy and hash are retained.
`start-preparation-trial.ps1 -TrialDirectory <trial> -CheckOnly` passed before
launch. The launcher checks dependencies, refuses used output destinations or an
existing QGIS process, scopes Pandoc/profile environment settings to the child,
and invokes QGIS's normal launcher. The optional startup hook only opens/prefills
the native form; it never invokes the algorithm. `window-status.json` records
form readiness separately from the analyst's run or usability verdict.

Launch verified on 2026-09-13: the desktop-control accessibility observation
confirmed the named form, its fields and Run button in the QGIS desktop window;
the startup record reports form_ready=true and algorithm_run=false. Screenshot
capture was unavailable on this Windows capture interface, so verification used
accessible window text instead. No algorithm was run by the developer. This is
launch readiness only; the subsequent analyst return is recorded above.

On return, compare the saved processing rows to the edited CSV, verify source
hashes and unchanged prior context, inspect report/logs, and record observations
in the feature record. Do not run the creation tool on the analyst's behalf.
