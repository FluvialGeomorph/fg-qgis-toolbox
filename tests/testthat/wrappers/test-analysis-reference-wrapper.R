test_that("analysis choices cross the adapter exactly and survive other edits", {
  root <- tempfile(); dir.create(root); withr::defer(unlink(root, recursive=TRUE))
  gdb <- system.file("extdata/y2006_R1.gdb", package="fluvgeodata", mustWork=TRUE)
  hashes <- tools::md5sum(list.files(gdb, recursive=TRUE, full.names=TRUE))
  # Retained geometry exercises preservation, not an assertion about Cole Creek.
  streams <- sf::st_read(gdb, layer="flowline", quiet=TRUE)
  streams$stream_name <- rep("Fixture stream", nrow(streams))
  ctx <- fluvgeo::start_study_context(file.path(root,"draft.gpkg"), "SYNTHETIC reference fixture")$context
  # Use a retained geometry without importing archive identities or CRS choices.
  streams <- sf::st_buffer(streams[1, "stream_name", drop=FALSE], 10)
  ctx <- fluvgeo::define_study_streams(ctx, file.path(root,"streams.gpkg"), streams, add_note="Retained geometry for testing only")$context
  before <- tools::md5sum(list.files(root, full.names=TRUE))
  withr::local_envvar(c(GDAL_DRIVER_PATH=NA, GDAL_DATA=NA, PROJ_LIB=NA, PROJ_DATA=NA))
  script <- system.file("rscripts", "fg_record_analysis_reference.rsx", package="fgqgis", mustWork=TRUE)
  p <- list(INPUT=ctx, COMPONENT=0L, VALUE='SYNTHETIC "choice" C:\\new\\terrain\nCr\u00e9ek',
    BASIS=2L, EVIDENCE='Fixture only <not approval>\nNo executed transform.', ANALYST="Fixture recorder",
    REPORT_VIEW=1L, CONTEXT=file.path(root,"choice.gpkg"), OUTPUT=file.path(root,"choice.html"))
  run_rsx_fixture(script,p)
  direct <- fluvgeo::record_study_analysis_reference(ctx,file.path(root,"direct.gpkg"),"horizontal",
    p$VALUE,"PROPOSED",p$EVIDENCE,p$ANALYST)
  a <- fluvgeo::read_study_context(p$CONTEXT); b <- fluvgeo::read_study_context(direct$context)
  expect_identical(a$analysis_reference$value,p$VALUE)
  a$analysis_reference$recorded_at <- b$analysis_reference$recorded_at <- NULL
  expect_identical(a,b)
  html <- xml2::xml_text(xml2::read_html(p$OUTPUT))
  expect_match(html,"Fixture only <not approval>",fixed=TRUE)
  expect_true(grepl("Not yet recorded",html,fixed=TRUE))
  for (key in c("COMPONENT","BASIS","REPORT_VIEW")) for (bad in list(-1,3,0.5,NA_real_,"0",TRUE,numeric(),c(0,1))) {
    invalid <- p; invalid[[key]] <- bad
    expect_error(run_rsx_fixture(script,invalid),paste(key,"must select"))
  }
  expect_error(run_rsx_fixture(script,p),"Context destination already exists")
  for (key in c("VALUE","EVIDENCE","ANALYST")) {
    invalid <- p; invalid[[key]] <- " "
    invalid$CONTEXT <- file.path(root,"never.gpkg"); invalid$OUTPUT <- file.path(root,"never.html")
    expect_error(run_rsx_fixture(script,invalid))
    expect_false(file.exists(invalid$CONTEXT)); expect_false(file.exists(invalid$OUTPUT))
  }
  p$INPUT <- p$CONTEXT
  p$CONTEXT <- file.path(root,"unit.gpkg"); p$OUTPUT <- file.path(root,"unit.html")
  p$COMPONENT <- 2L; p$BASIS <- 1L; p$VALUE <- "SYNTHETIC recollected unit"; p$REPORT_VIEW <- 2L
  run_rsx_fixture(script,p)
  saved <- fluvgeo::read_study_context(p$CONTEXT)
  expect_identical(saved$analysis_reference$component,c("horizontal","elevation_unit"))
  expect_identical(saved$analysis_reference$basis,c("PROPOSED","OWNER_RECOLLECTION"))
  p$INPUT <- p$CONTEXT
  p$CONTEXT <- file.path(root,"revised.gpkg"); p$OUTPUT <- file.path(root,"revised.html")
  p$VALUE <- "SYNTHETIC documented unit"; p$BASIS <- 0L; p$REPORT_VIEW <- 0L
  run_rsx_fixture(script,p)
  revised <- fluvgeo::read_study_context(p$CONTEXT)
  expect_identical(revised$analysis_reference[1,],saved$analysis_reference[1,])
  expect_identical(revised$analysis_reference$basis,c("PROPOSED","PROJECT_RECORD"))
  other <- fluvgeo::revise_study_context(p$CONTEXT,file.path(root,"note.gpkg"),add_note="Synthetic follow-up")
  expect_identical(fluvgeo::read_study_context(other$context)$analysis_reference,revised$analysis_reference)
  expect_identical(tools::md5sum(names(before)),before)
  expect_identical(tools::md5sum(names(hashes)),hashes)
})
