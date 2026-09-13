##fg_record_terrain_processing=name
##Document Past Terrain Processing (experimental)=display_name
##FluvialGeomorph=group
##dont_load_any_packages
##INPUT=file gpkg
##PROCESSING_ID=string
##ASSOCIATION_ID=string
##STEPS=file csv
##BASIS=enum Project record;Owner recollection 0
##EVIDENCE_ID=optional string
##QUALIFICATIONS=string long
##ANALYST=string
##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1
##CONTEXT=output file gpkg
##OUTPUT=output html

#' ALG_DESC: Document past work, not work to perform next. Use this optional recovery tool when project records or an owner's recollection describe how an existing DEM was made. It does not prepare a DEM or tell you which processing operations your study needs. The shared fluvgeo backend saves an attributed account in a NEW context and report; terrain and scientific acceptance are unchanged.
#' : What to enter: one row for each past operation you can support, in the order supported by that evidence. Operation names are free text, not a controlled vocabulary or tool commands. Do not add proposed work or fill gaps by guessing. If no past operations are known, do not use this form; keep the uncertainty in study notes. Missing account details are not a requirement to complete every cell before continuing study configuration.
#' : For new work, use an available tool that actually performs the required operation. This CSV cannot call it. Automatic capture of inputs, parameters and outputs by future FG processing tools is a development requirement, not a capability of this form. The packaged templates/terrain-preparation-guide.md explains each field and separates archive recovery from new processing.
#' : Prepare a UTF-8 comma-separated table with the seven header names in templates/terrain-preparation-steps.csv beside the installed rscripts folder. Each row is one declared step, in order. Only operation is required; leave unknown cells empty. Use standard CSV quoting for commas, quotes and embedded newlines. Values are literal text, never evaluated. The CSV is read, not modified or automatically retained; its parsed step values are saved in the context.
#' : Requires fluvgeo 2026.09.13.9018 or a compatible newer backend, fgqgis, gt and Pandoc in a separately qualified runtime. New accounts use schema 5; earlier readers refuse it. The qualified development provider is 4.1.0-fg-types1. No packages or existing profiles are upgraded by this tool.
#' : Keep the complete project folder together. Earlier contexts, terrain, supporting files, source-use status and scientific findings are preserved. If reporting fails after context publication, keep the new context and retry with Review Saved Study Area. No context or report destination is replaced.
#' ALG_VERSION: 0.0.0.9018
#' INPUT: Saved context containing the exact source-use claim and linked terrain manifest. Use the most recent intended snapshot.
#' PROCESSING_ID: New local account ID. Accounts are append-only; a correction uses a new ID and explains its relationship to the earlier account in QUALIFICATIONS. No automatic supersession is implied.
#' ASSOCIATION_ID: Exact existing source-use claim ID from the report, not an artifact ID or event UUID. The claim pins the inventoried derivative, not the described intermediate products. Recording steps does not promote a candidate or reverse a rejection.
#' STEPS: Past-processing account, not a to-do list. UTF-8 CSV with exactly operation,input_description,output_description,parameters,software,software_version,execution_time columns. operation is required free text (for example, Convert elevation values, only if supported by evidence). Other fields describe the input, output, recorded settings, software, version and when the work occurred; leave unknowns blank. Row order is declared order, not independently verified chronology. Literal NA stays text and reported time retains supplied precision. Descriptions do not define a resolved product graph. No expressions, links or files named in cells are opened or executed.
#' BASIS: Project record (default) or Owner recollection. Neither certifies execution. This form does not record future planned work as completed history.
#' EVIDENCE_ID: Optional exact retained PROCESSING_RECORD ID for this same source-use claim. Leave blank when no retained document supports the account. A metadata snapshot cannot substitute for a processing record. Missing or changed retained bytes remain report findings.
#' QUALIFICATIONS: Required support, limitations, gaps and correction rationale. Explain what can and cannot be established; do not invent source files, transformations, parameters or dates.
#' ANALYST: Required recorder attribution, not an approval signature or necessarily the original maker.
#' REPORT_VIEW: Define Study Area (default), Terrain Development or Staging Report. All show supplied steps, unknowns and next actions using the shared report.
#' CONTEXT: New .gpkg beside INPUT. Use the returned context for subsequent work; retain previous snapshots. Existing destinations are refused.
#' OUTPUT: New self-contained HTML report. Detailed parameters, software and attribution remain expandable. Populated fields and matching document hashes do not prove processing execution or terrain comparability.

if (!requireNamespace("fgqgis", quietly = TRUE) ||
    !"with_qgis_spatial_environment" %in% getNamespaceExports("fgqgis"))
  stop("A compatible fgqgis installation with the spatial environment guard is required; no packages were installed.", call. = FALSE)
fgqgis::with_qgis_spatial_environment({
  if (!requireNamespace("fluvgeo", quietly = TRUE) ||
      !"record_study_terrain_processing" %in% getNamespaceExports("fluvgeo"))
    stop("A compatible fluvgeo installation with terrain preparation recording is required; no packages were installed.", call. = FALSE)
  enum <- function(x, values, name) {
    if (!is.numeric(x) || length(x) != 1L || is.na(x) || !x %in% (seq_along(values) - 1L))
      stop(paste(name, "must select an available option."), call. = FALSE)
    values[[x + 1L]]
  }
  basis <- enum(BASIS, c("PROJECT_RECORD", "OWNER_RECOLLECTION"), "BASIS")
  purpose <- enum(REPORT_VIEW, c("terrain", "definition", "staging"), "REPORT_VIEW")
  evidence <- EVIDENCE_ID
  if (is.null(evidence)) evidence <- NA_character_
  if (!is.character(evidence) || length(evidence) != 1L)
    stop("EVIDENCE_ID must be one optional text value.", call. = FALSE)
  if (!is.na(evidence) && !nzchar(trimws(evidence))) evidence <- NA_character_
  if (!is.character(STEPS) || length(STEPS) != 1L || is.na(STEPS) ||
      !file.exists(STEPS) || dir.exists(STEPS))
    stop("STEPS must select an existing local CSV file.", call. = FALSE)
  steps <- tryCatch(withCallingHandlers(utils::read.csv(STEPS,
    colClasses = "character", na.strings = "", check.names = FALSE,
    row.names = NULL, fill = FALSE, comment.char = "", fileEncoding = "UTF-8-BOM"),
    warning = function(w) stop(conditionMessage(w), call. = FALSE)),
    error = function(e) stop(paste("Cannot read preparation steps CSV:", conditionMessage(e)), call. = FALSE))
  result <- fluvgeo::record_study_terrain_processing(INPUT, CONTEXT,
    processing_id = PROCESSING_ID, association_id = ASSOCIATION_ID, steps = steps,
    basis = basis, qualifications = QUALIFICATIONS, analyst = ANALYST,
    evidence_id = evidence, report_file = OUTPUT, report_purpose = purpose)
  CONTEXT <- result$context
  OUTPUT <- result$report
})
