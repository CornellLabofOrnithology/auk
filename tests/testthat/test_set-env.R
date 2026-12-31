test_that("auk_set_ebd_path()", {
  dir <- withr::local_tempdir()
  withr::local_envvar(
    R_ENVIRON_USER = file.path(dir, ".Renviron"),
    EBD_PATH = NA
  )
  returned_path <- suppressMessages(auk_set_ebd_path(dir))
  expect_equal(returned_path, normalizePath(dir, winslash = "/"))
  expect_equal(returned_path, Sys.getenv("EBD_PATH"))
})
