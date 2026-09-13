# Explicit installed library, existing context, NEW fixture directory.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args) %in% 3:4,!file.exists(args[3]))
claims <- length(args)==4L
if (claims) stopifnot(args[4]=="--source-claims")
.libPaths(c(args[1],.libPaths()))
input <- normalizePath(args[2],winslash="/",mustWork=TRUE)
original <- fluvgeo::read_study_context(input)
stopifnot(grepl("SYNTHETIC",original$study_area$study_area_name,fixed=TRUE),
  is.null(original$terrain_sources) != claims,!is.null(original$folder_manifest),
  is.null(original$terrain_evidence))
manifest <- jsonlite::read_json(original$folder_manifest)
manifest_root <- dirname(original$folder_manifest)
assets <- unlist(lapply(manifest$artifacts,function(x) {
  paths <- c(x$path,vapply(x$companions,`[[`,character(1),"path"))
  file.path(manifest_root,paths)
}),use.names=FALSE)
source_files <- unique(c(input,original$network,original$folder_manifest,assets))
stopifnot(all(file.exists(source_files)),all(startsWith(source_files,paste0(dirname(input),"/"))))
hashes <- tools::md5sum(source_files)
dir.create(args[3],recursive=TRUE)
root <- normalizePath(args[3],winslash="/",mustWork=TRUE)
stopifnot(!startsWith(root,paste0(dirname(input),"/")))
for (file in source_files) {
  dest <- file.path(root,substring(file,nchar(dirname(input))+2L))
  if (!dir.exists(dirname(dest))) dir.create(dirname(dest),recursive=TRUE)
  stopifnot(file.copy(file,dest,overwrite=FALSE))
}
ctx <- fluvgeo::read_study_context(file.path(root,basename(input)))
manifest <- jsonlite::read_json(ctx$folder_manifest)
ids <- vapply(manifest$artifacts,function(x) if(x$observed$format=="GeoTIFF") x$artifact_id else NA_character_,character(1))
ids <- ids[!is.na(ids)]; stopifnot(length(ids)>=1L)
jsonlite::write_json(list(artifact_id=ids[1],synthetic_claims_only=TRUE,
  association_id=if (claims) ctx$terrain_sources$association_id[1] else NULL),
  file.path(root,"fixture.json"),auto_unbox=TRUE,pretty=TRUE)
if (claims) {
  jsonlite::write_json(list(synthetic=TRUE,note="Developer metadata; no real provenance."),
    file.path(root,"metadata.json"),auto_unbox=TRUE,pretty=TRUE)
  writeLines(c("SYNTHETIC DOCUMENT, NOT AN EXECUTION LOG", "No verified processing is established."),
    file.path(root,"processing note.txt"))
}
stopifnot(identical(tools::md5sum(source_files),hashes))
cat(file.path(root,basename(input)),"\n")
