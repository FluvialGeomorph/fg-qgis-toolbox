args <- commandArgs(trailingOnly=TRUE); stopifnot(length(args)==2L)
.libPaths(c(args[1],.libPaths())); Sys.unsetenv(c("GDAL_DRIVER_PATH","GDAL_DATA","PROJ_LIB","PROJ_DATA"))
root <- args[2]; p <- jsonlite::read_json(file.path(root,"parameters.json")); folder <- dirname(p$INPUT)
before <- fluvgeo::read_study_context(p$INPUT)
stopifnot(grepl("SYNTHETIC",before$study_area$study_area_name,fixed=TRUE),is.null(before$terrain_evidence))
direct <- fluvgeo::retain_study_terrain_evidence(p$INPUT,file.path(folder,"direct.gpkg"),
  p$EVIDENCE_ID,p$ASSOCIATION_ID,p$SOURCE_FILE,"METADATA_SNAPSHOT",p$DESCRIPTION,p$SOURCE_REFERENCE,
  p$QUALIFICATIONS,p$ANALYST,report_file=file.path(root,"direct.html"))
one <- fluvgeo::read_study_context(p$CONTEXT); other <- fluvgeo::read_study_context(direct$context)
normalize <- function(x) { x$terrain_evidence$retained_at <- NULL; x }
stopifnot(identical(normalize(one),normalize(other)),
  identical(one$terrain_evidence$source_reference,p$SOURCE_REFERENCE),
  identical(one$terrain_evidence$qualifications,p$QUALIFICATIONS))
second <- fluvgeo::read_study_context(file.path(folder,"processing.gpkg"))
note <- fluvgeo::read_study_context(file.path(folder,"note.gpkg"))
stopifnot(identical(second$terrain_evidence$kind,c("METADATA_SNAPSHOT","PROCESSING_RECORD")),
  identical(note$terrain_evidence,second$terrain_evidence),identical(note$terrain_sources,before$terrain_sources))
unchanged <- second; unchanged$terrain_evidence <- NULL
stopifnot(identical(unchanged,before))
for (i in seq_len(nrow(second$terrain_evidence))) {
  copy <- file.path(dirname(second$folder_manifest),second$terrain_evidence$path[i])
  original <- file.path(folder,c("metadata.json","processing note.txt")[i])
  stopifnot(identical(unname(tools::md5sum(copy)),unname(tools::md5sum(original))))
}
tables <- function(path,stamps=character()) {
  x <- xml2::xml_text(xml2::xml_find_all(xml2::read_html(path),".//table"))
  for (stamp in stamps) x <- gsub(stamp,"[retention time]",x,fixed=TRUE)
  x <- gsub("[[:space:]]+"," ",x)
  validation <- grepl("^ *validation_level +result +validated_at",x)
  x[validation] <- gsub("[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}","[validation time]",x[validation])
  x
}
stamps <- c(one$terrain_evidence$retained_at,other$terrain_evidence$retained_at)
stopifnot(identical(tables(p$OUTPUT,stamps),tables(direct$report,stamps)))
for (entry in list(c("processing","staging"),c("note","terrain"))) {
  path <- file.path(root,paste0("direct-",entry[1],".html"))
  fluvgeo::study_context_report(file.path(folder,paste0(entry[1],".gpkg")),path,entry[2])
  stopifnot(identical(tables(file.path(root,paste0(entry[1],".html"))),tables(path)))
}
review <- file.path(root,"direct-review.html")
fluvgeo::study_context_report(file.path(folder,"note.gpkg"),review,"definition")
stopifnot(identical(tables(file.path(root,"study review.html")),tables(review)),
  identical(fluvgeo::read_study_context_summary(p$INPUT)$assessment,
    fluvgeo::read_study_context_summary(file.path(folder,"processing.gpkg"))$assessment))
relocated <- file.path(root,"integrity-scenarios"); moved <- file.path(relocated,"note.gpkg")
observed <- fluvgeo::read_study_context_summary(moved)$retained_evidence
stopifnot(sum(observed$integrity=="MISSING")==1L)
target <- file.path(relocated,observed$path[observed$integrity=="MISSING"])
stopifnot(startsWith(normalizePath(dirname(target),winslash="/"),paste0(normalizePath(relocated,winslash="/"),"/")))
writeBin(charToRaw("Synthetic changed copy"),target)
stopifnot(sum(fluvgeo::read_study_context_summary(moved)$retained_evidence$integrity=="CHANGED")==1L)
fluvgeo::study_context_report(moved,file.path(root,"direct-changed.html"),"definition")
stopifnot(identical(tables(file.path(root,"changed.html")),tables(file.path(root,"direct-changed.html"))))
unlink(target)
fluvgeo::study_context_report(moved,file.path(root,"direct-missing.html"),"definition")
stopifnot(identical(tables(file.path(root,"missing.html")),tables(file.path(root,"direct-missing.html"))))
jsonlite::write_json(list(direct_context_match=TRUE,all_report_views_match=TRUE,review_tables_match=TRUE,
  exact_text_and_file_bytes=TRUE,original_context_unchanged=TRUE,assessment_unchanged=TRUE,
  ordinary_edit_preserves_evidence=TRUE,relocated_changed_missing_reports_match=TRUE,claims_are_synthetic=TRUE,
  runtime=list(R=R.version.string,fluvgeo=as.character(packageVersion("fluvgeo")),fgqgis=as.character(packageVersion("fgqgis")))),
  file.path(root,"direct-evidence.json"),auto_unbox=TRUE,pretty=TRUE)
