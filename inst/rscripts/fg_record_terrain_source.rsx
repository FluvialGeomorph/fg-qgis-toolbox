##fg_record_terrain_source=name
##Record Terrain Source Use (experimental)=display_name
##FluvialGeomorph=group
##dont_load_any_packages
##INPUT=file gpkg
##ASSOCIATION_ID=string
##ARTIFACT_ID=string
##SOURCE_CATALOG=string
##SOURCE_RECORD_ID=string
##SOURCE_SNAPSHOT=string long
##SOURCE_DESCRIPTION=string
##SOURCE_VERSION=optional string
##STATUS=enum Candidate;Recorded use;Rejected 0
##BASIS=enum Project record;Owner recollection 0
##EVIDENCE=string long
##ANALYST=string
##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1
##CONTEXT=output file gpkg
##OUTPUT=output html

#' ALG_DESC: Record or explicitly revise one attributed source-use account for an inventoried terrain file. Review the current report first. Candidate (default) keeps a possible match separate from an account of actual use; Recorded use is not independent verification or approval. Rejected retains the reason a source was ruled out.
#' : The form does not search catalogs, infer sources from dates or extents, prefill prior claims, or execute terrain processing. Source references are retained text, not downloaded or fingerprinted source assets. Multiple sources and competing accounts may be recorded separately. Exact source assets, recipes and scientific comparability remain separate questions.
#' : Requires fluvgeo 2026.09.13.9016 or a compatible newer backend, the fgqgis spatial guard, gt and Pandoc. This developer workflow uses the qualified 4.1.0-fg-types1 provider. New records use context schema 3; older readers reject it. No packages are installed or analyst profiles upgraded.
#' : Save a new context beside the input and retain prior snapshots. The outputs are not a transaction: later failure or cancellation may leave the context. Inspect it and retry with Review Saved Study Area; saving is not acceptance.
#' : Contexts containing terrain preparation accounts use schema 5 and require fluvgeo 2026.09.13.9018 or a compatible newer backend. Existing accounts are preserved, not interpreted as verified execution; qualify a new runtime before reopening these contexts in QGIS.
#' ALG_VERSION: 0.0.0.9016
#' INPUT: Saved Study Area context with a linked terrain manifest, schema 1, 2, 3 or 4. The complete folder must remain together. Original files, terrain, event links, analysis choices and scientific findings are preserved.
#' : Schema-4 retained evidence requires fluvgeo 2026.09.13.9017 or a compatible newer backend. Keep the manifest folder and its terrain-evidence copies together. This tool preserves attachment records without interpreting them.
#' ASSOCIATION_ID: Local claim label chosen by you, not a Survey Event UUID. Use a new label for a new source account; use an existing claim ID only to revise its status, description, basis or evidence. Existing IDs are shown in the report's Source identities, evidence and attribution section.
#' ARTIFACT_ID: Exact GeoTIFF artifact ID from the report's terrain inventory or existing source-use details, not its filename, year or Survey Event ID. The backend pins the saved fingerprint. Missing or changed terrain remains a finding; this account cannot transfer to replacement bytes.
#' SOURCE_CATALOG: Source namespace, such as WESM, USIEI, or a documented local archive namespace. Noncataloged archives are supported. Names are case-sensitive; no cross-catalog identity reconciliation occurs.
#' SOURCE_RECORD_ID: Exact record identifier within that namespace. A catalog record does not by itself identify the exact input files or an independent survey.
#' SOURCE_SNAPSHOT: Required reference to the metadata snapshot, archive inventory or project record consulted. Include its version/date/location as known. This text is not fetched or verified. Use references appropriate for the report audience; do not include credentials.
#' SOURCE_DESCRIPTION: Readable source or product description for the report.
#' SOURCE_VERSION: Optional source edition/version. Leave blank if unknown; do not substitute a retrieval date for an acquisition or processing date. Changing this or another source key on an existing claim requires a new claim ID; retain or explicitly reject the earlier claim.
#' STATUS: Candidate (default): possible source, actual use unresolved. Recorded use: attributed account supported by the supplied evidence or recollection, not verified execution. Rejected: retain the reason for ruling out the association. No automatic promotion occurs.
#' BASIS: Project record or Owner recollection. Both require evidence and recorder attribution; recollection is not documentary corroboration.
#' EVIDENCE: Required support, limitations and competing interpretations. Explain why the source is a candidate, reportedly used, or rejected. Spatial overlap alone does not prove use. This is not an executable recipe.
#' ANALYST: Required recorder attribution, not an approver or necessarily the original maker.
#' REPORT_VIEW: Define Study Area (default), Terrain Development, or Staging Report. All show saved claims and next actions; presentation changes no facts.
#' CONTEXT: New persistent .gpkg beside INPUT. Use this returned context for the next edit. Existing destinations and unchanged repeats are refused; prior snapshots retain earlier claims.
#' OUTPUT: New self-contained HTML report. Existing reports are refused; review source-use status and next actions, with detailed evidence collapsed below.

if (!requireNamespace("fgqgis", quietly = TRUE) ||
    !"with_qgis_spatial_environment" %in% getNamespaceExports("fgqgis"))
  stop("A compatible fgqgis installation with the spatial environment guard is required; no packages were installed.", call. = FALSE)
fgqgis::with_qgis_spatial_environment({
  if (!requireNamespace("fluvgeo", quietly = TRUE) ||
      !"record_study_terrain_source" %in% getNamespaceExports("fluvgeo"))
    stop("A compatible fluvgeo installation with terrain source-use recording is required; no packages were installed.", call. = FALSE)
  enum <- function(x, values, name) {
    if (!is.numeric(x) || length(x) != 1L || is.na(x) || !x %in% (seq_along(values) - 1L))
      stop(paste(name, "must select an available option."), call. = FALSE)
    values[[x + 1L]]
  }
  status <- enum(STATUS, c("CANDIDATE", "RECORDED_USE", "REJECTED"), "STATUS")
  basis <- enum(BASIS, c("PROJECT_RECORD", "OWNER_RECOLLECTION"), "BASIS")
  purpose <- enum(REPORT_VIEW, c("terrain", "definition", "staging"), "REPORT_VIEW")
  version <- SOURCE_VERSION
  if (is.null(version)) version <- NA_character_
  if (!is.character(version) || length(version) != 1L)
    stop("SOURCE_VERSION must be one optional text value.", call. = FALSE)
  if (!is.na(version) && !nzchar(trimws(version))) version <- NA_character_
  result <- fluvgeo::record_study_terrain_source(INPUT, CONTEXT,
    association_id = ASSOCIATION_ID, artifact_id = ARTIFACT_ID,
    source_catalog = SOURCE_CATALOG, source_record_id = SOURCE_RECORD_ID,
    source_snapshot = SOURCE_SNAPSHOT, source_description = SOURCE_DESCRIPTION,
    status = status, basis = basis, evidence = EVIDENCE, analyst = ANALYST,
    source_version = version, report_file = OUTPUT, report_purpose = purpose)
  CONTEXT <- result$context
  OUTPUT <- result$report
})
