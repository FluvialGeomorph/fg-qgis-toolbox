test_that("script discovery has no deployment side effects", {
  scripts <- qgis_scripts()
  expect_type(scripts, "character")
  expect_true(all(file.exists(scripts)))
  expect_false(any(grepl("fixtures", scripts, fixed = TRUE)))
  expect_setequal(basename(scripts), c("fg_review_stream_network.rsx", "fg_review_study_area.rsx", "fg_revise_study_area.rsx", "fg_start_study_area.rsx", "fg_set_study_boundary.rsx", "fg_define_study_streams.rsx", "fg_add_study_reaches.rsx", "fg_set_reach_areas.rsx", "fg_record_survey_event.rsx", "fg_associate_event_terrain.rsx", "fg_record_terrain_metadata.rsx", "fg_record_analysis_reference.rsx", "fg_record_terrain_source.rsx", "fg_retain_terrain_evidence.rsx", "fg_record_terrain_processing.rsx"))
})

test_that("the thin-wrapper fixture meets the authoring contract", {
  expect_rsx_contract(test_path("fixtures", "check-flowline.rsx"))
})

test_that("all shipped scripts meet the same authoring contract", {
  expect_type(qgis_scripts(), "character")
  for (script in qgis_scripts()) expect_rsx_contract(script)
})

test_that("report choices declare an explicit default after their multiword labels", {
  for (name in c("fg_review_study_area.rsx", "fg_revise_study_area.rsx")) {
    lines <- readLines(system.file("rscripts", name, package = "fgqgis", mustWork = TRUE))
    expect_true("##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 0" %in% lines)
  }
})

test_that("the review wrapper explains a missing or incompatible backend", {
  for (script in qgis_scripts()) for (available in c(FALSE, TRUE)) {
    expect_error(run_rsx_fixture(script, list(
      requireNamespace = function(package, ...) package == "fgqgis" || available,
      getNamespaceExports = function(package) if (package == "fgqgis")
        "with_qgis_spatial_environment" else "an_old_api")),
      "compatible fluvgeo installation")
  }
})

test_that("terrain reference review is an explicitly optional boolean", {
  lines <- readLines(system.file("rscripts", "fg_review_study_area.rsx", package = "fgqgis"))
  expect_true("##TERRAIN_REFERENCES=boolean False" %in% lines)
  expect_true(any(grepl("^#' TERRAIN_REFERENCES:", lines)))
})

test_that("analysis choice transport defaults to a proposal and definition view", {
  lines <- readLines(system.file("rscripts", "fg_record_analysis_reference.rsx", package = "fgqgis", mustWork = TRUE))
  expect_true("##COMPONENT=enum Horizontal reference;Vertical reference;Elevation unit 0" %in% lines)
  expect_true("##BASIS=enum Project record;Owner recollection;Proposed 2" %in% lines)
  expect_true("##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1" %in% lines)
})

test_that("the wrapper requires the packaged environment guard", {
  for (script in qgis_scripts()) expect_error(run_rsx_fixture(script, list(
    requireNamespace = function(...) FALSE)), "compatible fgqgis installation")
})

test_that("source-use transport defaults to an unconfirmed candidate", {
  lines <- readLines(system.file("rscripts", "fg_record_terrain_source.rsx", package="fgqgis", mustWork=TRUE))
  expect_true("##STATUS=enum Candidate;Recorded use;Rejected 0" %in% lines)
  expect_true("##BASIS=enum Project record;Owner recollection 0" %in% lines)
  expect_true("##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1" %in% lines)
  expect_true("##SOURCE_VERSION=optional string" %in% lines)
})

test_that("retention declares a generic file and explicit role and report defaults", {
  lines <- readLines(system.file("rscripts","fg_retain_terrain_evidence.rsx",package="fgqgis",mustWork=TRUE))
  expect_true("##SOURCE_FILE=file" %in% lines)
  expect_true("##KIND=enum Metadata snapshot;Processing record 0" %in% lines)
  expect_true("##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1" %in% lines)
})

test_that("preparation uses an explicit CSV boundary and a blank packaged template", {
  lines <- readLines(system.file("rscripts","fg_record_terrain_processing.rsx",package="fgqgis",mustWork=TRUE))
  expect_true("##STEPS=file csv" %in% lines)
  expect_true("##EVIDENCE_ID=optional string" %in% lines)
  expect_true("##BASIS=enum Project record;Owner recollection 0" %in% lines)
  expect_true("##REPORT_VIEW=enum Terrain Development;Define Study Area;Staging Report 1" %in% lines)
  template <- utils::read.csv(system.file("templates","terrain-preparation-steps.csv",package="fgqgis",mustWork=TRUE))
  expect_identical(nrow(template),0L)
  expect_identical(names(template),c("operation","input_description","output_description","parameters","software","software_version","execution_time"))
})

test_that("past-processing help distinguishes recovery from execution", {
  lines <- readLines(system.file("rscripts", "fg_record_terrain_processing.rsx",
    package = "fgqgis", mustWork = TRUE))
  expect_true("##fg_record_terrain_processing=name" %in% lines)
  expect_true("##Document Past Terrain Processing (experimental)=display_name" %in% lines)
  help <- paste(grep("^#'", lines, value = TRUE), collapse = "\n")
  expect_match(help, "Operation names are free text", fixed = TRUE)
  expect_match(help, "not a to-do list", fixed = TRUE)
  expect_match(help, "do not use this form", fixed = TRUE)
  guide <- system.file("templates", "terrain-preparation-guide.md",
    package = "fgqgis", mustWork = TRUE)
  text <- paste(readLines(guide), collapse = "\n")
  columns <- names(utils::read.csv(system.file("templates",
    "terrain-preparation-steps.csv", package = "fgqgis", mustWork = TRUE)))
  for (column in columns) expect_match(text, paste0("`", column, "`"), fixed = TRUE)
  expect_match(text, "development direction, not implemented here", fixed = TRUE)
})
