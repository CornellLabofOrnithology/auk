skip_on_cran()
skip_on_os("windows")

test_that("auk_select works on ebd", {
  # columns
  cols <- c(
    "latitude",
    "LONGITUDE",
    "group_identifier",
    "sampling event identifier",
    "scientific name",
    "observation count"
  )
  f <- system.file("extdata/ebd-sample.txt", package = "auk")
  tmp <- withr::local_tempfile()
  ebd <- auk_ebd(f) |>
    auk_select(select = cols, file = tmp) |>
    read_ebd(unique = FALSE, rollup = FALSE)

  expect_s3_class(ebd, "data.frame")
  expect_equal(ncol(ebd), length(cols))

  # raise an error
  cols <- "wrong column name"
  tmp <- withr::local_tempfile()
  expect_error(auk_ebd(f) |> auk_select(select = cols, file = tmp))
})

test_that("auk_select works on sampling events", {
  # columns
  cols <- c(
    "latitude",
    "LONGITUDE",
    "group_identifier",
    "sampling event identifier"
  )
  f <- system.file("extdata/zerofill-ex_sampling.txt", package = "auk")
  tmp <- withr::local_tempfile()
  sampling <- auk_sampling(f) |>
    auk_select(select = cols, file = tmp) |>
    read_sampling(unique = FALSE)

  expect_s3_class(sampling, "data.frame")
  expect_equal(ncol(sampling), length(cols))

  # raise an error
  cols <- "wrong column name"
  tmp <- withr::local_tempfile()
  expect_error(auk_sampling(f) |> auk_select(select = cols, file = tmp))
})
