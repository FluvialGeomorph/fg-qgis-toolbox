test_that("source-use adapter preserves accounts, optional values and retained geometry", {
  root <- tempfile(); dir.create(root); withr::defer(unlink(root,recursive=TRUE))
  gdb <- system.file("extdata/y2006_R1.gdb",package="fluvgeodata",mustWork=TRUE)
  archive_hashes <- tools::md5sum(list.files(gdb,recursive=TRUE,full.names=TRUE))
  line <- sf::st_read(gdb,layer="flowline",quiet=TRUE)
  area <- sf::st_buffer(line[1,],10); area$stream_name <- "Test stream"
  ctx <- fluvgeo::start_study_context(file.path(root,"draft.gpkg"),"SYNTHETIC source-use fixture")$context
  ctx <- fluvgeo::define_study_streams(ctx,file.path(root,"streams.gpkg"),area["stream_name"],
    add_note="Retained geometry for preservation testing only")$context
  dem <- terra::rast(nrows=2,ncols=2,xmin=0,xmax=2,ymin=0,ymax=2,crs="EPSG:26914")
  terra::values(dem) <- 1:4; terra::writeRaster(dem,file.path(root,"synthetic.tif"))
  fluvgeo::write_terrain_manifest(root,data.frame(artifact_id="test-dem",path="synthetic.tif",role="Synthetic"),"Test")
  args <- fluvgeo::read_study_context(ctx); args$folder_manifest <- "terrain-manifest.json"
  ctx <- do.call(fluvgeo::write_study_context,c(list(dsn=file.path(root,"input.gpkg")),args))
  hashes <- tools::md5sum(list.files(root,full.names=TRUE))
  withr::local_envvar(c(GDAL_DRIVER_PATH=NA,GDAL_DATA=NA,PROJ_LIB=NA,PROJ_DATA=NA))
  script <- system.file("rscripts","fg_record_terrain_source.rsx",package="fgqgis",mustWork=TRUE)
  p <- list(INPUT=ctx,ASSOCIATION_ID="test-claim",ARTIFACT_ID="test-dem",SOURCE_CATALOG="TEST_ARCHIVE",
    SOURCE_RECORD_ID="source-1",SOURCE_SNAPSHOT='Synthetic "record" C:\\new\\archive\nCr\u00e9ek',
    SOURCE_DESCRIPTION="Synthetic <source>",SOURCE_VERSION="",STATUS=0L,BASIS=0L,
    EVIDENCE="Test only <not approval>",ANALYST="Test recorder",REPORT_VIEW=1L,
    CONTEXT=file.path(root,"claim.gpkg"),OUTPUT=file.path(root,"claim.html"))
  run_rsx_fixture(script,p)
  direct <- fluvgeo::record_study_terrain_source(ctx,file.path(root,"direct.gpkg"),
    p$ASSOCIATION_ID,p$ARTIFACT_ID,p$SOURCE_CATALOG,p$SOURCE_RECORD_ID,p$SOURCE_SNAPSHOT,
    p$SOURCE_DESCRIPTION,"CANDIDATE","PROJECT_RECORD",p$EVIDENCE,p$ANALYST)
  a <- fluvgeo::read_study_context(p$CONTEXT); b <- fluvgeo::read_study_context(direct$context)
  expect_true(is.na(a$terrain_sources$source_version))
  expect_identical(a$terrain_sources$source_snapshot,p$SOURCE_SNAPSHOT)
  a$terrain_sources$recorded_at <- b$terrain_sources$recorded_at <- NULL
  expect_identical(a,b)
  for (key in c("STATUS","BASIS","REPORT_VIEW")) for (bad in list(-1,3,0.5,NA_real_,"0",TRUE,numeric(),c(0,1))) {
    q <- p; q[[key]] <- bad
    expect_error(run_rsx_fixture(script,q),paste(key,"must select"))
  }
  for (bad in list(1,NA_real_,TRUE,character(),c("a","b"))) {
    q <- p; q$SOURCE_VERSION <- bad
    expect_error(run_rsx_fixture(script,q),"SOURCE_VERSION must")
  }
  for (value in list(NULL,NA_character_," ")) {
    q <- p; q["SOURCE_VERSION"] <- list(value)
    q$CONTEXT <- tempfile(tmpdir=root,fileext=".gpkg"); q$OUTPUT <- tempfile(tmpdir=root,fileext=".html")
    run_rsx_fixture(script,q)
    expect_true(is.na(fluvgeo::read_study_context(q$CONTEXT)$terrain_sources$source_version))
  }
  expect_error(run_rsx_fixture(script,p),"Context destination already exists")
  q <- p; q$INPUT <- p$CONTEXT; q$CONTEXT <- file.path(root,"never.gpkg"); q$OUTPUT <- file.path(root,"never.html")
  expect_error(run_rsx_fixture(script,q),"No change supplied")
  q$SOURCE_RECORD_ID <- "different"
  expect_error(run_rsx_fixture(script,q),"cannot be retargeted")
  q$SOURCE_RECORD_ID <- p$SOURCE_RECORD_ID; q$EVIDENCE <- " "
  expect_error(run_rsx_fixture(script,q),"evidence")
  expect_false(file.exists(q$CONTEXT)); expect_false(file.exists(q$OUTPUT))
  q$EVIDENCE <- "Synthetic recollection only"; q$STATUS <- 1L; q$BASIS <- 1L; q$REPORT_VIEW <- 2L
  q$CONTEXT <- file.path(root,"recorded.gpkg"); q$OUTPUT <- file.path(root,"recorded.html")
  run_rsx_fixture(script,q)
  expect_identical(fluvgeo::read_study_context(q$CONTEXT)$terrain_sources$status,"RECORDED_USE")
  q$INPUT <- q$CONTEXT; q$STATUS <- 2L; q$REPORT_VIEW <- 0L
  q$CONTEXT <- file.path(root,"rejected.gpkg"); q$OUTPUT <- file.path(root,"rejected.html")
  run_rsx_fixture(script,q)
  expect_identical(fluvgeo::read_study_context(q$CONTEXT)$terrain_sources$status,"REJECTED")
  expect_identical(tools::md5sum(names(hashes)),hashes)
  expect_identical(tools::md5sum(names(archive_hashes)),archive_hashes)
})
