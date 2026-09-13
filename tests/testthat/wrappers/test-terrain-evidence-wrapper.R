test_that("retention wrapper preserves exact files, attribution and retained geometry", {
  root <- tempfile(); dir.create(root); withr::defer(unlink(root,recursive=TRUE))
  gdb <- system.file("extdata/y2006_R1.gdb",package="fluvgeodata",mustWork=TRUE)
  archive <- tools::md5sum(list.files(gdb,recursive=TRUE,full.names=TRUE))
  line <- sf::st_read(gdb,layer="flowline",quiet=TRUE)
  area <- sf::st_buffer(line[1,],10); area$stream_name <- "Preservation test"
  ctx <- fluvgeo::start_study_context(file.path(root,"draft.gpkg"),"SYNTHETIC retention fixture")$context
  ctx <- fluvgeo::define_study_streams(ctx,file.path(root,"streams.gpkg"),area["stream_name"],
    add_note="Retained geometry tests only; no archive source use inferred")$context
  dem <- terra::rast(nrows=2,ncols=2,xmin=0,xmax=2,ymin=0,ymax=2,crs="EPSG:26914")
  terra::values(dem) <- 1:4; terra::writeRaster(dem,file.path(root,"synthetic.tif"))
  fluvgeo::write_terrain_manifest(root,data.frame(artifact_id="dem",path="synthetic.tif",role="Synthetic"),"Test")
  args <- fluvgeo::read_study_context(ctx); args$folder_manifest <- "terrain-manifest.json"
  ctx <- do.call(fluvgeo::write_study_context,c(list(dsn=file.path(root,"input.gpkg")),args))
  ctx <- fluvgeo::record_study_terrain_source(ctx,file.path(root,"claim.gpkg"),"claim","dem","TEST","record",
    "Synthetic metadata","Synthetic collection","CANDIDATE","PROJECT_RECORD","Test lead only","Tester")$context
  file <- file.path(root,"original Créek.txt"); writeBin(as.raw(c(0,10,255,1)),file)
  originals <- tools::md5sum(list.files(root,full.names=TRUE))
  withr::local_envvar(c(GDAL_DRIVER_PATH=NA,GDAL_DATA=NA,PROJ_LIB=NA,PROJ_DATA=NA))
  script <- system.file("rscripts","fg_retain_terrain_evidence.rsx",package="fgqgis",mustWork=TRUE)
  p <- list(INPUT=ctx,EVIDENCE_ID="test-metadata",ASSOCIATION_ID="claim",SOURCE_FILE=file,KIND=0L,
    DESCRIPTION="Synthetic <record>",SOURCE_REFERENCE='Archive "A" C:\\new\\file\nCr\u00e9ek',
    QUALIFICATIONS="No actual execution\n<script>not code</script>",ANALYST="Test recorder",REPORT_VIEW=1L,
    CONTEXT=file.path(root,"retained.gpkg"),OUTPUT=file.path(root,"retained.html"))
  run_rsx_fixture(script,p)
  direct <- fluvgeo::retain_study_terrain_evidence(ctx,file.path(root,"direct.gpkg"),p$EVIDENCE_ID,
    p$ASSOCIATION_ID,file,"METADATA_SNAPSHOT",p$DESCRIPTION,p$SOURCE_REFERENCE,p$QUALIFICATIONS,p$ANALYST)
  a <- fluvgeo::read_study_context(p$CONTEXT); b <- fluvgeo::read_study_context(direct$context)
  expect_identical(a$terrain_evidence$source_reference,p$SOURCE_REFERENCE)
  expect_identical(a$terrain_evidence$qualifications,p$QUALIFICATIONS)
  a$terrain_evidence$retained_at <- b$terrain_evidence$retained_at <- NULL
  expect_identical(a,b)
  copy <- file.path(root,a$terrain_evidence$path)
  expect_identical(readBin(copy,"raw",10),readBin(file,"raw",10))
  expect_identical(a$terrain_sources$status,"CANDIDATE")
  for (key in c("KIND","REPORT_VIEW")) for (bad in list(-1,3,0.5,NA_real_,"0",TRUE,numeric(),c(0,1))) {
    q <- p; q[[key]] <- bad
    expect_error(run_rsx_fixture(script,q),paste(key,"must select"))
  }
  expect_error(run_rsx_fixture(script,p),"already exists")
  q <- p; q$INPUT <- p$CONTEXT; q$CONTEXT <- file.path(root,"never.gpkg"); q$OUTPUT <- file.path(root,"never.html")
  expect_error(run_rsx_fixture(script,q),"append-only")
  q$EVIDENCE_ID <- "different"; expect_error(run_rsx_fixture(script,q),"already retained")
  q$ASSOCIATION_ID <- "unknown"; expect_error(run_rsx_fixture(script,q),"existing source-use")
  q$ASSOCIATION_ID <- "claim"; q$SOURCE_FILE <- paste0(file,"absent")
  expect_error(run_rsx_fixture(script,q),"existing local evidence")
  expect_false(file.exists(q$CONTEXT)); expect_false(file.exists(q$OUTPUT))
  q$SOURCE_FILE <- file; q$EVIDENCE_ID <- "processing"; q$KIND <- 1L; q$REPORT_VIEW <- 2L
  q$CONTEXT <- file.path(root,"processing.gpkg"); q$OUTPUT <- file.path(root,"processing.html")
  run_rsx_fixture(script,q)
  expect_identical(fluvgeo::read_study_context(q$CONTEXT)$terrain_evidence$kind,c("METADATA_SNAPSHOT","PROCESSING_RECORD"))
  expect_identical(tools::md5sum(names(originals)),originals)
  expect_identical(tools::md5sum(names(archive)),archive)
})
