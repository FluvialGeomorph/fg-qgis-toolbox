args <- commandArgs(trailingOnly=TRUE); stopifnot(length(args)==2L)
.libPaths(c(args[1],.libPaths())); Sys.unsetenv(c("GDAL_DRIVER_PATH","GDAL_DATA","PROJ_LIB","PROJ_DATA"))
root <- args[2]; p <- jsonlite::read_json(file.path(root,"parameters.json")); folder <- dirname(p$INPUT)
before <- fluvgeo::read_study_context(p$INPUT)
stopifnot(grepl("DEVELOPMENT EXAMPLE",before$study_area$study_area_name,fixed=TRUE),is.null(before$terrain_processing))
# Construct the expected table independently of the wrapper's CSV parser.
expected <- jsonlite::read_json(file.path(root,"expected-steps.json"),simplifyVector=TRUE)
steps <- as.data.frame(expected$rows,stringsAsFactors=FALSE); names(steps) <- expected$fields
steps[] <- lapply(steps,function(x) { x[x==""] <- NA_character_; x })
direct <- fluvgeo::record_study_terrain_processing(p$INPUT,file.path(folder,"direct.gpkg"),
  p$PROCESSING_ID,p$ASSOCIATION_ID,steps,"PROJECT_RECORD",p$QUALIFICATIONS,p$ANALYST,
  evidence_id=p$EVIDENCE_ID,report_file=file.path(root,"direct.html"))
one <- fluvgeo::read_study_context(p$CONTEXT); other <- fluvgeo::read_study_context(direct$context)
normalize <- function(x) { x$terrain_processing$recorded_at <- NULL; x }
stopifnot(identical(normalize(one),normalize(other)),
  identical(one$terrain_processing[names(steps)],steps),
  identical(one$terrain_processing$qualifications,rep(p$QUALIFICATIONS,2)))
second <- fluvgeo::read_study_context(file.path(folder,"recollection.gpkg"))
note <- fluvgeo::read_study_context(file.path(folder,"note.gpkg"))
stopifnot(identical(second$terrain_processing$basis,rep(c("PROJECT_RECORD","OWNER_RECOLLECTION"),each=2)),
  all(is.na(second$terrain_processing$evidence_id[3:4])),
  identical(note$terrain_processing,second$terrain_processing))
unchanged <- second; unchanged$terrain_processing <- NULL
stopifnot(identical(unchanged,before))
tables <- function(path,stamps=character()) {
  x <- xml2::xml_text(xml2::xml_find_all(xml2::read_html(path),".//table"))
  for (stamp in unique(stamps)) x <- gsub(stamp,"[recording time]",x,fixed=TRUE)
  gsub("[[:space:]]+"," ",x)
}
stamps <- c(one$terrain_processing$recorded_at,other$terrain_processing$recorded_at)
stopifnot(identical(tables(p$OUTPUT,stamps),tables(direct$report,stamps)))
for (entry in list(c("recollection","staging"),c("note","terrain"))) {
  path <- file.path(root,paste0("direct-",entry[1],".html"))
  fluvgeo::study_context_report(file.path(folder,paste0(entry[1],".gpkg")),path,entry[2])
  stopifnot(identical(tables(file.path(root,paste0(entry[1],".html"))),tables(path)))
}
review <- file.path(root,"direct-review.html")
fluvgeo::study_context_report(file.path(folder,"note.gpkg"),review,"definition")
stopifnot(identical(tables(file.path(root,"study review.html")),tables(review)),
  identical(fluvgeo::read_study_context_summary(p$INPUT)$assessment,
    fluvgeo::read_study_context_summary(file.path(folder,"recollection.gpkg"))$assessment))
jsonlite::write_json(list(direct_context_match=TRUE,all_report_views_match=TRUE,review_tables_match=TRUE,
  exact_text_unknowns_order=TRUE,original_context_unchanged=TRUE,assessment_unchanged=TRUE,
  ordinary_edit_preserves_accounts=TRUE,claims_are_synthetic=TRUE,
  runtime=list(R=R.version.string,fluvgeo=as.character(packageVersion("fluvgeo")),fgqgis=as.character(packageVersion("fgqgis")))),
  file.path(root,"direct-evidence.json"),auto_unbox=TRUE,pretty=TRUE)
