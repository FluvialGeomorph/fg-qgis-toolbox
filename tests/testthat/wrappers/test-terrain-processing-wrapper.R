test_that("preparation CSV transport preserves values, unknowns, order and retained geometry", {
  root <- tempfile(); dir.create(root); withr::defer(unlink(root,recursive=TRUE))
  gdb <- system.file("extdata/y2006_R1.gdb",package="fluvgeodata",mustWork=TRUE)
  archive <- tools::md5sum(list.files(gdb,recursive=TRUE,full.names=TRUE))
  line <- sf::st_read(gdb,layer="flowline",quiet=TRUE)
  area <- sf::st_buffer(line[1,],10); area$stream_name <- "Geometry preservation only"
  ctx <- fluvgeo::start_study_context(file.path(root,"draft.gpkg"),"SYNTHETIC preparation fixture")$context
  ctx <- fluvgeo::define_study_streams(ctx,file.path(root,"streams.gpkg"),area["stream_name"],
    add_note="Retained geometry only; no archive preparation is inferred")$context
  dem <- terra::rast(nrows=2,ncols=2,xmin=0,xmax=2,ymin=0,ymax=2,crs="EPSG:26914")
  terra::values(dem) <- 1:4; terra::writeRaster(dem,file.path(root,"synthetic.tif"))
  fluvgeo::write_terrain_manifest(root,data.frame(artifact_id="dem",path="synthetic.tif",role="Synthetic"),"Test")
  args <- fluvgeo::read_study_context(ctx); args$folder_manifest <- "terrain-manifest.json"
  ctx <- do.call(fluvgeo::write_study_context,c(list(dsn=file.path(root,"input.gpkg")),args))
  ctx <- fluvgeo::record_study_terrain_source(ctx,file.path(root,"claim.gpkg"),"claim","dem","TEST","record",
    "Synthetic metadata","Synthetic collection","CANDIDATE","PROJECT_RECORD","Test lead only","Tester")$context
  record <- file.path(root,"record.txt"); writeLines("Synthetic only",record)
  ctx <- fluvgeo::retain_study_terrain_evidence(ctx,file.path(root,"evidence.gpkg"),"notes","claim",record,
    "PROCESSING_RECORD","Synthetic note","Test","Not execution evidence","Tester")$context
  steps <- data.frame(operation=c("Derive DEM","Convert values"),
    input_description=c('Collection "A", C:\\new\\Cr\u00e9ek\nselected inputs',"Derived DEM"),
    output_description=c("Intermediate","Reported analysis terrain"),
    parameters=c(NA_character_,"DEM / 0.3048; <script>not code</script>"),
    software=c("NA","ArcMap"),software_version=c("0001",NA_character_),
    execution_time=c("2006; partial date",NA_character_))
  csv <- file.path(root,"steps Créek.csv")
  utils::write.csv(steps,csv,row.names=FALSE,na="",fileEncoding="UTF-8")
  originals <- tools::md5sum(list.files(root,full.names=TRUE,recursive=TRUE))
  withr::local_envvar(c(GDAL_DRIVER_PATH=NA,GDAL_DATA=NA,PROJ_LIB=NA,PROJ_DATA=NA))
  script <- system.file("rscripts","fg_record_terrain_processing.rsx",package="fgqgis",mustWork=TRUE)
  p <- list(INPUT=ctx,PROCESSING_ID="account",ASSOCIATION_ID="claim",STEPS=csv,BASIS=0L,
    EVIDENCE_ID="notes",QUALIFICATIONS='Literal "note" C:\\new\\file\nCr\u00e9ek; not verified execution',
    ANALYST="Test recorder",REPORT_VIEW=1L,CONTEXT=file.path(root,"prepared.gpkg"),OUTPUT=file.path(root,"prepared.html"))
  run_rsx_fixture(script,p)
  direct <- fluvgeo::record_study_terrain_processing(ctx,file.path(root,"direct.gpkg"),p$PROCESSING_ID,
    p$ASSOCIATION_ID,steps,"PROJECT_RECORD",p$QUALIFICATIONS,p$ANALYST,evidence_id="notes")
  a <- fluvgeo::read_study_context(p$CONTEXT); b <- fluvgeo::read_study_context(direct$context)
  expect_identical(a$terrain_processing[names(steps)],steps)
  expect_identical(a$terrain_processing$qualifications,rep(p$QUALIFICATIONS,2))
  expect_identical(a$terrain_processing$step_number,1:2)
  expect_identical(a$terrain_processing$evidence_id,rep("notes",2))
  a$terrain_processing$recorded_at <- b$terrain_processing$recorded_at <- NULL
  expect_identical(a,b)
  expect_identical(a$terrain_sources$status,"CANDIDATE")
  expect_identical(fluvgeo::read_study_context_summary(p$CONTEXT)$assessment,
    fluvgeo::read_study_context_summary(ctx)$assessment)
  for (key in c("BASIS","REPORT_VIEW")) for (bad in list(-1,3,0.5,NA_real_,"0",TRUE,numeric(),c(0,1))) {
    q <- p; q[[key]] <- bad
    expect_error(run_rsx_fixture(script,q),paste(key,"must select"))
  }
  expect_error(run_rsx_fixture(script,p),"already exists")
  q <- p; q$INPUT <- p$CONTEXT; q$CONTEXT <- file.path(root,"never.gpkg"); q$OUTPUT <- file.path(root,"never.html")
  expect_error(run_rsx_fixture(script,q),"append-only")
  q$INPUT <- ctx; q$ASSOCIATION_ID <- "absent"
  expect_error(run_rsx_fixture(script,q),"existing source-use association")
  q$ASSOCIATION_ID <- "claim"; q$EVIDENCE_ID <- "absent"
  expect_error(run_rsx_fixture(script,q),"PROCESSING_RECORD")
  q$EVIDENCE_ID <- 1L; expect_error(run_rsx_fixture(script,q),"optional text")
  q$EVIDENCE_ID <- "notes"; q$STEPS <- file.path(root,"absent.csv")
  expect_error(run_rsx_fixture(script,q),"existing local CSV")
  q$STEPS <- system.file("templates","terrain-preparation-steps.csv",package="fgqgis")
  expect_error(run_rsx_fixture(script,q),"nonempty records")
  q$STEPS <- file.path(root,"bad.csv")
  for (bad_steps in list(steps["operation"],transform(steps,operation=NA_character_),
      steps[c(1,1,3:7)])) {
    utils::write.csv(bad_steps,q$STEPS,row.names=FALSE,na="",fileEncoding="UTF-8")
    expect_error(run_rsx_fixture(script,q))
  }
  writeLines(c(paste(names(steps),collapse=","),'"unterminated'),q$STEPS)
  expect_error(run_rsx_fixture(script,q),"Cannot read preparation steps CSV")
  expect_false(file.exists(q$CONTEXT)); expect_false(file.exists(q$OUTPUT))
  # BOM, null optional evidence and alternate basis traverse the actual adapter.
  bom <- file.path(root,"bom.csv"); writeBin(c(as.raw(c(239,187,191)),readBin(csv,"raw",file.info(csv)$size)),bom)
  q$STEPS <- bom; q["EVIDENCE_ID"] <- list(NULL); q$BASIS <- 1L; q$REPORT_VIEW <- 2L
  run_rsx_fixture(script,q)
  y <- fluvgeo::read_study_context(q$CONTEXT)$terrain_processing
  expect_identical(y[names(steps)],steps)
  expect_true(all(is.na(y$evidence_id)))
  expect_identical(y$basis,rep("OWNER_RECOLLECTION",2))
  expect_identical(tools::md5sum(names(originals)),originals)
  expect_identical(tools::md5sum(names(archive)),archive)
})
