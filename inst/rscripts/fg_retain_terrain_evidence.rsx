##fg_retain_terrain_evidence=name
##Retain Terrain Evidence (experimental)=display_name
##FluvialGeomorph=group
##dont_load_any_packages
##INPUT=file gpkg
##EVIDENCE_ID=string
##ASSOCIATION_ID=string
##SOURCE_FILE=file
##KIND=enum Metadata snapshot;Processing record 0
##DESCRIPTION=string
##SOURCE_REFERENCE=string long
##QUALIFICATIONS=string long
##ANALYST=string
##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1
##CONTEXT=output file gpkg
##OUTPUT=output html

#' ALG_DESC: Retain one selected supporting file for an existing terrain source-use account. The shared backend copies exact bytes into terrain-evidence under the linked terrain manifest's folder and saves an attributed checksum record in a NEW context. Originals and earlier snapshots are not replaced.
#' : This form does not fetch catalogs, open or execute attachments, interpret a processing log, verify execution, or promote a candidate to recorded use. Only select material appropriate for the project's access controls and report audience. No redaction, malware scanning or classification is performed.
#' : Requires fluvgeo 2026.09.13.9017 or a compatible newer backend, the fgqgis spatial guard, gt and Pandoc. The qualified developer workflow uses provider 4.1.0-fg-types1. New evidence uses schema 4; earlier readers refuse it. No packages or analyst profiles are upgraded by running the tool.
#' : Keep the complete project folder together. Publication is not one transaction: a later failure may leave an unreferenced retained copy, which a retry can reuse if unchanged. If the context was saved but reporting failed, keep it and retry with Review Saved Study Area. Do not delete earlier evidence to retry.
#' : Contexts containing terrain preparation accounts use schema 5 and require fluvgeo 2026.09.13.9018 or a compatible newer backend. Existing accounts are preserved, not interpreted as verified execution; qualify a new runtime before reopening these contexts in QGIS.
#' ALG_VERSION: 0.0.0.9017
#' INPUT: Saved Study Area context with a linked terrain manifest and existing source-use account. The manifest folder must allow the backend to create or reuse a terrain-evidence copy. Hierarchy, terrain, source-use states and analysis choices are preserved.
#' EVIDENCE_ID: New local evidence label chosen by you. Evidence records are append-only; IDs cannot be reused. Identical bytes for the same claim and kind are also refused. Corrected file content requires a new ID; retain earlier snapshots.
#' ASSOCIATION_ID: Exact existing source-use claim ID from Source identities, evidence and attribution in the report. This is not a terrain artifact ID or Survey Event UUID.
#' SOURCE_FILE: Explicitly selected existing local metadata file or processing record. Its original bytes remain unchanged. The retained copy is fingerprinted; no source file is opened as a document or executed. This is not bulk lidar retention.
#' KIND: Metadata snapshot (default) or Processing record. A supplied record is evidence to review, not proof of execution or verified lineage.
#' DESCRIPTION: Readable description of this supporting file for the report.
#' SOURCE_REFERENCE: Original location/reference and known edition or date. Unknown facts remain unknown; retention time is not acquisition or execution time. Text is retained, not fetched. Do not include credentials.
#' QUALIFICATIONS: Required relevance, limitations and uncertainties. Explain what this record supports and what it cannot establish.
#' ANALYST: Required recorder attribution, not an approval signature.
#' REPORT_VIEW: Define Study Area (default), Terrain Development, or Staging Report. All show retained records, current integrity and next actions without changing scientific assessment.
#' CONTEXT: New .gpkg beside INPUT. Use the returned context for subsequent work. Existing destinations are refused. Missing or changed retained copies remain visible findings on later review, not automatic repairs.
#' OUTPUT: New self-contained HTML report. Detailed file paths and hashes are collapsed; attachments are not embedded or automatically linked. Matching checksums establish byte retention only.

if (!requireNamespace("fgqgis", quietly = TRUE) ||
    !"with_qgis_spatial_environment" %in% getNamespaceExports("fgqgis"))
  stop("A compatible fgqgis installation with the spatial environment guard is required; no packages were installed.", call. = FALSE)
fgqgis::with_qgis_spatial_environment({
  if (!requireNamespace("fluvgeo", quietly = TRUE) ||
      !"retain_study_terrain_evidence" %in% getNamespaceExports("fluvgeo"))
    stop("A compatible fluvgeo installation with terrain evidence retention is required; no packages were installed.", call. = FALSE)
  enum <- function(x, values, name) {
    if (!is.numeric(x) || length(x) != 1L || is.na(x) || !x %in% (seq_along(values) - 1L))
      stop(paste(name, "must select an available option."), call. = FALSE)
    values[[x + 1L]]
  }
  kind <- enum(KIND, c("METADATA_SNAPSHOT", "PROCESSING_RECORD"), "KIND")
  purpose <- enum(REPORT_VIEW, c("terrain", "definition", "staging"), "REPORT_VIEW")
  result <- fluvgeo::retain_study_terrain_evidence(INPUT, CONTEXT,
    evidence_id = EVIDENCE_ID, association_id = ASSOCIATION_ID, source_file = SOURCE_FILE,
    kind = kind, description = DESCRIPTION, source_reference = SOURCE_REFERENCE,
    qualifications = QUALIFICATIONS, analyst = ANALYST,
    report_file = OUTPUT, report_purpose = purpose)
  CONTEXT <- result$context
  OUTPUT <- result$report
})
