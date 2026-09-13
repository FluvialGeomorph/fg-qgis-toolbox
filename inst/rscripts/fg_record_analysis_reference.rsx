##fg_record_analysis_reference=name
##Record Study Analysis Reference (experimental)=display_name
##FluvialGeomorph=group
##dont_load_any_packages
##INPUT=file gpkg
##COMPONENT=enum Horizontal reference;Vertical reference;Elevation unit 0
##VALUE=string long
##BASIS=enum Project record;Owner recollection;Proposed 2
##EVIDENCE=string long
##ANALYST=string
##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1
##CONTEXT=output file gpkg
##OUTPUT=output html

#' ALG_DESC: Record or explicitly revise one project-wide analysis-reference choice with its basis and attribution. No terrain or acquired survey is required. Use Proposed while designing a study, or document the evidence recovered for an archived project. Review the saved report before revising a choice; the form does not prefill existing values.
#' : This records descriptive text, not a validated CRS definition, conversion instruction, source-file declaration, performed transformation or approval. Other choices and terrain metadata remain unchanged. Missing components remain unresolved. Saving a choice does not resolve an unknown DEM datum or prove every event uses the choice.
#' : Save a new context beside the input and retain earlier snapshots. Choices require schema 2 and fluvgeo 2026.09.12.9014 or a compatible newer backend; older readers reject this format. The current developer-qualified runtime uses the 4.1.0-fg-types1 R Provider, fgqgis spatial guard, gt and Pandoc. Nothing is installed and no production profile is changed.
#' : Context/report publication is not a transaction: a rendering failure or cancellation after saving can leave the context. Keep it for inspection and retry with Review Saved Study Area; do not overwrite or interpret a saved file as acceptance.
#' : Contexts containing terrain preparation accounts use schema 5 and require fluvgeo 2026.09.13.9018 or a compatible newer backend. Existing accounts are preserved, not interpreted as verified execution; qualify a new runtime before reopening these contexts in QGIS.
#' ALG_VERSION: 0.0.0.9015
#' INPUT: Existing saved Study Area context, schema 1, 2, 3 or 4. No DEM is required. Source files and linked evidence are preserved. Schema 3 source-use records require fluvgeo 2026.09.13.9016 or a compatible newer reader; they are preserved without promotion or reinterpretation.
#' : Schema-4 retained evidence requires fluvgeo 2026.09.13.9017 or a compatible newer backend. Keep the manifest folder and its terrain-evidence copies together. This tool preserves attachment records without interpreting them.
#' COMPONENT: Choose the single analysis component to record. Repeat using the returned context for another component.
#' VALUE: Required descriptive choice, including realization/epoch or the exact unit standard when known. Do not guess from horizontal units or a source filename.
#' BASIS: Proposed (default) is a candidate, not an established choice. Project record identifies documentary evidence; Owner recollection retains an attributed recollection, not independent verification.
#' EVIDENCE: Required source, rationale and limitations. Describe event-specific exceptions here; the tool does not model or execute them. Revising a saved choice replaces that component only in the new snapshot.
#' ANALYST: Required recorder attribution, not an approver or necessarily the original maker.
#' REPORT_VIEW: Define Study Area (default) for progressive configuration, Staging Report for archive reconstruction, or Terrain Development. Presentation does not change saved facts.
#' CONTEXT: New persistent .gpkg beside INPUT. Use this returned context next; retain prior snapshots and all linked files. Existing destinations are refused.
#' OUTPUT: New HTML report showing saved choices and remaining questions. Existing destinations are refused.

if (!requireNamespace("fgqgis", quietly = TRUE) ||
    !"with_qgis_spatial_environment" %in% getNamespaceExports("fgqgis"))
  stop("A compatible fgqgis installation with the spatial environment guard is required; no packages were installed.", call. = FALSE)
fgqgis::with_qgis_spatial_environment({
  if (!requireNamespace("fluvgeo", quietly = TRUE) ||
      !"record_study_analysis_reference" %in% getNamespaceExports("fluvgeo"))
    stop("A compatible fluvgeo installation with analysis-reference recording is required; no packages were installed.", call. = FALSE)
  enum <- function(x, values, name) {
    if (!is.numeric(x) || length(x) != 1L || is.na(x) || !x %in% (seq_along(values) - 1L))
      stop(paste(name, "must select an available option."), call. = FALSE)
    values[[x + 1L]]
  }
  component <- enum(COMPONENT, c("horizontal", "vertical", "elevation_unit"), "COMPONENT")
  basis <- enum(BASIS, c("PROJECT_RECORD", "OWNER_RECOLLECTION", "PROPOSED"), "BASIS")
  purpose <- enum(REPORT_VIEW, c("terrain", "definition", "staging"), "REPORT_VIEW")
  result <- fluvgeo::record_study_analysis_reference(
    dsn = INPUT, output_file = CONTEXT,
    component = component, value = VALUE, basis = basis,
    evidence = EVIDENCE, analyst = ANALYST, report_file = OUTPUT,
    report_purpose = purpose)
  CONTEXT <- result$context
  OUTPUT <- result$report
})
