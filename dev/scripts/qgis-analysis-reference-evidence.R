args <- commandArgs(trailingOnly=TRUE); stopifnot(length(args)==2L)
.libPaths(c(args[1],.libPaths())); Sys.unsetenv(c("GDAL_DRIVER_PATH","GDAL_DATA","PROJ_LIB","PROJ_DATA"))
root <- args[2]; p <- jsonlite::read_json(file.path(root,"parameters.json")); folder <- dirname(p$INPUT)
before <- fluvgeo::read_study_context(p$INPUT)
stopifnot(grepl("SYNTHETIC", before$study_area$study_area_name, fixed=TRUE), is.null(before$analysis_reference))
direct <- fluvgeo::record_study_analysis_reference(p$INPUT,file.path(folder,"direct.gpkg"),
  "horizontal",p$VALUE,"PROPOSED",p$EVIDENCE,p$ANALYST,file.path(root,"direct.html"))
first <- fluvgeo::read_study_context(p$CONTEXT)
normalize <- function(x) { x$analysis_reference$recorded_at <- NULL; x }
stopifnot(identical(normalize(first),normalize(fluvgeo::read_study_context(direct$context))),
  identical(first$analysis_reference$value,p$VALUE), identical(first$analysis_reference$evidence,p$EVIDENCE))
unit <- fluvgeo::read_study_context(file.path(folder,"unit.gpkg"))
revised <- fluvgeo::read_study_context(file.path(folder,"revised.gpkg"))
note <- fluvgeo::read_study_context(file.path(folder,"note.gpkg"))
stopifnot(identical(unit$analysis_reference$basis,c("PROPOSED","OWNER_RECOLLECTION")),
  identical(revised$analysis_reference$basis,c("PROPOSED","PROJECT_RECORD")),
  identical(revised$analysis_reference[1,],first$analysis_reference),
  identical(note$analysis_reference,revised$analysis_reference))
without_choices <- revised; without_choices$analysis_reference <- NULL
stopifnot(identical(before,without_choices))
tables <- function(path, stamps=character()) {
  x <- xml2::xml_text(xml2::xml_find_all(xml2::read_html(path),".//table"))
  for (stamp in stamps) x <- gsub(stamp,"[recorded time]",x,fixed=TRUE)
  x <- gsub("[[:space:]]+"," ",x)
  validation <- grepl("^ *validation_level +result +validated_at",x)
  x[validation] <- gsub("[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}","[validation time]",x[validation])
  x
}
stamps <- c(first$analysis_reference$recorded_at,fluvgeo::read_study_context(direct$context)$analysis_reference$recorded_at)
stopifnot(identical(tables(p$OUTPUT,stamps),tables(direct$report,stamps)))
review <- file.path(root,"direct-review.html")
fluvgeo::study_context_report(file.path(folder,"note.gpkg"),review,purpose="definition",terrain_references=TRUE)
stopifnot(identical(tables(file.path(root,"study review.html")),tables(review)))
# Inspect real rendered tables, not a separate responsive-preview page.
for (path in c(p$OUTPUT, file.path(root,"study review.html"))) {
  styles <- xml2::xml_text(xml2::xml_find_all(xml2::read_html(path),'//style'))
  styles <- styles[grepl('.gt_table {',styles,fixed=TRUE)]
  stopifnot(length(styles)>0L, !any(grepl('<p>',styles,fixed=TRUE)),
    !any(grepl('</p>',styles,fixed=TRUE)))
}
old_summary <- fluvgeo::read_study_context_summary(p$INPUT)
new_summary <- fluvgeo::read_study_context_summary(file.path(folder,"revised.gpkg"))
stopifnot(identical(old_summary$assessment,new_summary$assessment))
jsonlite::write_json(list(direct_context_match=TRUE,direct_tables_match=TRUE,
  review_tables_match=TRUE,gt_css_preserved=TRUE,exact_free_text=TRUE,other_context_and_metadata_unchanged=TRUE,
  other_edit_preserves_choices=TRUE,assessment_unchanged=TRUE,choices_are_synthetic=TRUE,
  runtime=list(R=R.version.string,fluvgeo=as.character(packageVersion("fluvgeo")),
    fgqgis=as.character(packageVersion("fgqgis")),gt=as.character(packageVersion("gt")),
    sf=as.character(packageVersion("sf")),terra=as.character(packageVersion("terra")),
    spatial=sf::sf_extSoftVersion())), file.path(root,"direct-evidence.json"),auto_unbox=TRUE,pretty=TRUE)
