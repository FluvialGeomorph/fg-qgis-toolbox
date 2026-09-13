args <- commandArgs(trailingOnly=TRUE); stopifnot(length(args)==2L)
.libPaths(c(args[1],.libPaths())); Sys.unsetenv(c("GDAL_DRIVER_PATH","GDAL_DATA","PROJ_LIB","PROJ_DATA"))
root <- args[2]; p <- jsonlite::read_json(file.path(root,"parameters.json")); folder <- dirname(p$INPUT)
before <- fluvgeo::read_study_context(p$INPUT)
stopifnot(grepl("SYNTHETIC",before$study_area$study_area_name,fixed=TRUE),is.null(before$terrain_sources))
direct <- fluvgeo::record_study_terrain_source(p$INPUT,file.path(folder,"direct.gpkg"),
  p$ASSOCIATION_ID,p$ARTIFACT_ID,p$SOURCE_CATALOG,p$SOURCE_RECORD_ID,p$SOURCE_SNAPSHOT,
  p$SOURCE_DESCRIPTION,"CANDIDATE","PROJECT_RECORD",p$EVIDENCE,p$ANALYST,
  report_file=file.path(root,"direct.html"))
first <- fluvgeo::read_study_context(p$CONTEXT); other <- fluvgeo::read_study_context(direct$context)
normalize <- function(x) { x$terrain_sources$recorded_at <- NULL; x }
stopifnot(identical(normalize(first),normalize(other)),is.na(first$terrain_sources$source_version),
  identical(first$terrain_sources$source_snapshot,p$SOURCE_SNAPSHOT),identical(first$terrain_sources$evidence,p$EVIDENCE))
second <- fluvgeo::read_study_context(file.path(folder,"second.gpkg"))
rejected <- fluvgeo::read_study_context(file.path(folder,"rejected.gpkg"))
note <- fluvgeo::read_study_context(file.path(folder,"note.gpkg"))
stopifnot(identical(second$terrain_sources$status,c("CANDIDATE","RECORDED_USE")),
  identical(second$terrain_sources$source_version,c(NA_character_,"Synthetic edition 1")),
  identical(rejected$terrain_sources$status,c("REJECTED","RECORDED_USE")),
  identical(rejected$terrain_sources[2,],second$terrain_sources[2,]),
  identical(note$terrain_sources,rejected$terrain_sources))
unchanged <- rejected; unchanged$terrain_sources <- NULL
stopifnot(identical(before,unchanged))
tables <- function(path,stamps=character()) {
  x <- xml2::xml_text(xml2::xml_find_all(xml2::read_html(path),".//table"))
  for (stamp in stamps) x <- gsub(stamp,"[recorded time]",x,fixed=TRUE)
  x <- gsub("[[:space:]]+"," ",x)
  validation <- grepl("^ *validation_level +result +validated_at",x)
  x[validation] <- gsub("[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}","[validation time]",x[validation])
  x
}
stopifnot(identical(tables(p$OUTPUT,c(first$terrain_sources$recorded_at,other$terrain_sources$recorded_at)),
  tables(direct$report,c(first$terrain_sources$recorded_at,other$terrain_sources$recorded_at))))
for (entry in list(c("second","staging"),c("rejected","terrain"),c("note","definition"))) {
  path <- file.path(root,paste0("direct-",entry[1],".html"))
  fluvgeo::study_context_report(file.path(folder,paste0(entry[1],".gpkg")),path,entry[2])
  stopifnot(identical(tables(file.path(root,paste0(entry[1],".html"))),tables(path)))
}
review <- file.path(root,"direct-review.html")
fluvgeo::study_context_report(file.path(folder,"note.gpkg"),review,"definition",terrain_references=TRUE)
stopifnot(identical(tables(file.path(root,"study review.html")),tables(review)),
  identical(fluvgeo::read_study_context_summary(p$INPUT)$assessment,
            fluvgeo::read_study_context_summary(file.path(folder,"rejected.gpkg"))$assessment))
jsonlite::write_json(list(direct_context_match=TRUE,all_report_views_match=TRUE,review_tables_match=TRUE,
  exact_text_and_optional_version=TRUE,other_records_unchanged=TRUE,assessment_unchanged=TRUE,
  ordinary_edit_preserves_claims=TRUE,claims_are_synthetic=TRUE,
  runtime=list(R=R.version.string,fluvgeo=as.character(packageVersion("fluvgeo")),fgqgis=as.character(packageVersion("fgqgis")))),
  file.path(root,"direct-evidence.json"),auto_unbox=TRUE,pretty=TRUE)
