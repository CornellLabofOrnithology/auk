skip_on_cran()
skip_on_os("windows")

test_that("auk_filter filter an ebd", {
  # set up filters
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  filters <- auk_ebd(f) |>
    auk_species(species = c("Canada Jay", "Blue Jay")) |>
    auk_country(country = c("US", "Canada")) |>
    auk_bbox(bbox = c(-100, 37, -80, 52)) |>
    auk_date(date = c("2012-01-01", "2012-12-31")) |>
    auk_time(start_time = c("06:00", "09:00")) |>
    auk_duration(duration = c(0, 120)) |>
    auk_complete()
  # run filters
  tmp <- withr::local_tempfile()
  ebd <- auk_filter(filters, file = tmp, overwrite = TRUE)

  expect_s3_class(ebd, "auk_ebd")
  expect_equal(ebd$output, normalizePath(tmp, winslash = "/"))
  expect_null(ebd$output_sampling)

  # read in results
  ebd <- read_ebd(ebd)

  expect_s3_class(ebd, "data.frame")
  expect_lt(nrow(ebd), nrow(read_ebd(f)))
  expect_gt(nrow(ebd), 1)
  expect_true(all(ebd$scientific_name %in% filters$filters$species))
  expect_true(all(ebd$country_code %in% filters$filters$country))
  expect_true(all(ebd$all_species_reported))
  expect_true(all(ebd$time_observations_started >= filters$filters$time[1]))
  expect_true(all(
    substr(ebd$time_observations_started, 1, 5) <= filters$filters$time[2]
  ))
  expect_true(all(ebd$longitude >= filters$filters$bbox[1]))
  expect_true(all(ebd$longitude <= filters$filters$bbox[3]))
  expect_true(all(ebd$latitude >= filters$filters$bbox[2]))
  expect_true(all(ebd$latitude <= filters$filters$bbox[4]))

  # filter again
  tmp <- withr::local_tempfile()
  ebd <- auk_ebd(f) |>
    auk_protocol("Traveling") |>
    auk_state("CA-ON") |>
    auk_filter(file = tmp, overwrite = TRUE) |>
    read_ebd()

  expect_true(all(ebd$protocol_name == "Traveling"))
  expect_true(all(ebd$state_code == "CA-ON"))

  # again
  tmp <- withr::local_tempfile()
  ebd <- system.file("extdata/zerofill-ex_ebd.txt", package = "auk") |>
    auk_ebd() |>
    auk_breeding() |>
    auk_filter(file = tmp) |>
    read_ebd()
  expect_true(all(!is.na(ebd$breeding_code)))
})

test_that("auk_filter filter sampling and ebd files", {
  # set up filters
  f <- system.file("extdata/zerofill-ex_ebd.txt", package = "auk")
  f_smp <- system.file("extdata/zerofill-ex_sampling.txt", package = "auk")
  filters <- auk_ebd(f, f_smp) |>
    auk_species(species = "Collared Kingfisher") |>
    auk_time(start_time = c("06:00", "09:00")) |>
    auk_duration(duration = c(0, 60)) |>
    auk_complete()
  # run filters
  tmp <- withr::local_tempfile()
  tmp_smp <- withr::local_tempfile()
  ebd <- auk_filter(filters, file = tmp, file_sampling = tmp_smp)

  expect_s3_class(ebd, "auk_ebd")
  expect_equal(ebd$output, normalizePath(tmp, winslash = "/"))
  expect_equal(ebd$output_sampling, normalizePath(tmp_smp, winslash = "/"))

  # read in results
  ebd_df <- read_ebd(ebd)
  smp_df <- read_sampling(ebd)

  expect_s3_class(ebd_df, "data.frame")
  expect_s3_class(smp_df, "data.frame")
  expect_lt(nrow(ebd_df), nrow(read_ebd(f)))
  expect_true(all(smp_df$all_species_reported))
  expect_true(all(smp_df$duration_minutes >= filters$filters$duration[1]))
  expect_true(all(smp_df$duration_minutes <= filters$filters$duration[2]))
})

test_that("auk_filter turn off filtering of sampling event data", {
  # set up filters
  f <- system.file("extdata/zerofill-ex_ebd.txt", package = "auk")
  f_smp <- system.file("extdata/zerofill-ex_sampling.txt", package = "auk")
  f_tmp <- withr::local_tempfile()
  ebd <- auk_ebd(f, f_smp) |>
    auk_species(species = "Collared Kingfisher") |>
    auk_filter(file = f_tmp, filter_sampling = FALSE)

  expect_equal(ebd$output, normalizePath(f_tmp, winslash = "/"))
  expect_null(ebd$output_sampling)
})

test_that("auk_filter won't overwrite files", {
  # set up filters
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  filters <- auk_ebd(f) |>
    auk_species(species = c("Canada Jay", "Blue Jay"))

  # run first time
  tmp <- withr::local_tempfile()
  out <- auk_filter(filters, file = tmp)

  expect_error(auk_filter(filters, file = tmp))
  expect_s3_class(auk_filter(filters, file = tmp, overwrite = TRUE), "auk_ebd")
})

test_that("auk_filter can save awk file on any system", {
  # set up filters
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  filters <- auk_ebd(f) |>
    auk_species(species = c("Canada Jay", "Blue Jay"))

  # run first time
  tmp <- withr::local_tempfile()
  out <- auk_filter(filters, awk_file = tmp, execute = FALSE)

  expect_true(file.exists(out))
  expect_error(auk_filter(filters, execute = FALSE))
  expect_error(auk_filter(filters, awk_file = tmp))
})

test_that("auk_project generates an exact-match awk condition", {
  # should match exactly, not as a substring (e.g. "EBIRD_MEX" shouldn't
  # match a hypothetical "EBIRD_MEX_ATLAS")
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  filters <- auk_ebd(f) |> auk_project("EBIRD_MEX")

  tmp <- withr::local_tempfile()
  awk_file <- auk_filter(filters, awk_file = tmp, execute = FALSE)
  awk_script <- readLines(awk_file)

  expect_true(any(grepl('== "EBIRD_MEX"', awk_script, fixed = TRUE)))
  expect_false(any(grepl('~ "EBIRD_MEX"', awk_script, fixed = TRUE)))
})

test_that("auk_filter filter an auk_sampling object", {
  # set up filters
  f <- system.file("extdata/zerofill-ex_sampling.txt", package = "auk")
  filters <- auk_sampling(f) |>
    auk_time(start_time = c("06:00", "09:00")) |>
    auk_duration(duration = c(0, 60)) |>
    auk_complete()
  # run filters
  tmp <- withr::local_tempfile()
  sampling <- auk_filter(filters, file = tmp)

  expect_s3_class(sampling, "auk_sampling")
  expect_equal(sampling$output, normalizePath(tmp, winslash = "/"))

  # read in results
  s_df <- read_sampling(sampling)

  expect_s3_class(s_df, "data.frame")
  expect_lt(nrow(s_df), nrow(read_sampling(f)))
  expect_equal(nrow(s_df), 22)
  expect_true(all(s_df$time_observations_started >= filters$filters$time[1]))
  expect_true(all(
    substr(s_df$time_observations_started, 1, 5) <= filters$filters$time[2]
  ))
  expect_true(all(s_df$duration_minutes >= filters$filters$duration[1]))
  expect_true(all(s_df$duration_minutes <= filters$filters$duration[2]))
})

test_that("auk_filter works with wildcard dates", {
  # set up filters
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  tmp <- withr::local_tempfile()
  filters <- auk_ebd(f) |>
    auk_date(date = c("*-05-01", "*-06-30"))
  ebd <- auk_filter(filters, file = tmp) |>
    read_ebd()

  expect_s3_class(ebd, "data.frame")
  expect_lt(nrow(ebd), nrow(read_ebd(f)))
  expect_gt(nrow(ebd), 0)
  month_day <- as.Date(ebd$observation_date) |>
    format("%m-%d")
  md_range <- sub("*-", "", filters$filters$date, fixed = TRUE)
  expect_true(all(month_day >= md_range[1]))
  expect_true(all(month_day <= md_range[2]))
})

test_that("auk_filter() handles large species lists", {
  dir <- withr::local_tempdir()
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  species <- with(ebird_taxonomy, scientific_name[category == "species"])
  script <- file.path(dir, "filter.awk")
  ebd <- auk_ebd(f) |>
    auk_species(setdiff(species, "Cyanocorax yncas")) |>
    auk_filter(file = file.path(dir, "ebd.txt"), awk_file = script)

  # mawk rejects string constants that fill its 8192 byte buffer
  expect_lt(max(nchar(readLines(script), type = "bytes")), 8192)
  expect_setequal(
    unique(read_ebd(ebd)$scientific_name),
    c("Cyanocitta cristata", "Perisoreus canadensis")
  )
})

test_that("auk_filter() matches both observer prefixes in sampling files", {
  dir <- withr::local_tempdir()
  f <- system.file("extdata/zerofill-ex_ebd.txt", package = "auk")
  s <- system.file("extdata/zerofill-ex_sampling.txt", package = "auk")

  # copies of one checklist under each prefix plus a non-matching id
  lines <- readLines(s, n = 2)
  ids <- c("obsr123", "obs123", "obsr1234")
  rows <- vapply(ids, function(id) sub("obsr[0-9]+", id, lines[2]), "")
  sampling <- file.path(dir, "sampling.txt")
  writeLines(c(lines[1], rows), sampling)

  out <- file.path(dir, "out.txt")
  paired <- file.path(dir, "paired.txt")
  auk_sampling(sampling) |>
    auk_observer(123) |>
    auk_filter(file = out)
  auk_ebd(f, sampling) |>
    auk_observer("obsr123") |>
    auk_complete() |>
    auk_filter(file = file.path(dir, "ebd.txt"), file_sampling = paired)

  expected <- c(lines[1], unname(rows[1:2]))
  expect_equal(readLines(out), expected)
  expect_equal(readLines(paired), expected)
})

test_that("auk_time and auk_last_edited include the end of the range", {
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  f_smpl <- system.file("extdata/zerofill-ex_sampling.txt", package = "auk")
  ebd <- read_ebd(f, unique = FALSE, rollup = FALSE)
  sed <- read_sampling(f_smpl, unique = FALSE)
  tmp <- withr::local_tempfile()

  # start times are in HH:MM:SS format
  in_range <- function(x) {
    hhmm <- substr(x$time_observations_started, 1, 5)
    sum(hhmm >= "06:00" & hhmm <= "09:00", na.rm = TRUE)
  }
  ebd_time <- auk_ebd(f) |>
    auk_time(start_time = c("06:00", "09:00")) |>
    auk_filter(file = tmp, overwrite = TRUE) |>
    read_ebd(unique = FALSE, rollup = FALSE)
  expect_true("09:00:00" %in% ebd_time$time_observations_started)
  expect_equal(nrow(ebd_time), in_range(ebd))
  sed_time <- auk_sampling(f_smpl) |>
    auk_time(start_time = c("06:00", "09:00")) |>
    auk_filter(file = tmp, overwrite = TRUE) |>
    read_sampling(unique = FALSE)
  expect_equal(nrow(sed_time), in_range(sed))

  # last edited dates include a time
  day <- max(substr(ebd$last_edited_date, 1, 10))
  ebd_edited <- auk_ebd(f) |>
    auk_last_edited(date = c(day, day)) |>
    auk_filter(file = tmp, overwrite = TRUE) |>
    read_ebd(unique = FALSE, rollup = FALSE)
  expect_equal(
    nrow(ebd_edited),
    sum(substr(ebd$last_edited_date, 1, 10) == day)
  )
})
