skip_on_cran()
skip_if_offline()

# check that taxonomy api is accessible
e <- tryCatch(get_ebird_taxonomy(), error = function(e) e)
if (inherits(e, "error")) {
  skip("eBird API inaccessible")
}

test_that("get_ebird_taxonomy works", {
  tax <- get_ebird_taxonomy()
  nm <- c(
    "scientific_name",
    "common_name",
    "species_code",
    "category",
    "taxon_order",
    "order",
    "family",
    "report_as"
  )

  expect_s3_class(tax, "data.frame")
  expect_named(tax, nm)
  expect_type(tax$scientific_name, "character")
  expect_type(tax$species_code, "character")
  expect_true("Canada Jay" %in% tax$common_name)
})

test_that("get_ebird_taxonomy locale works", {
  tax_es <- get_ebird_taxonomy(locale = "es")

  expect_s3_class(tax_es, "data.frame")
  expect_type(tax_es$scientific_name, "character")
  expect_type(tax_es$species_code, "character")
  expect_true("Arrendajo canadiense" %in% tax_es$common_name)
  expect_false("Canada Jay" %in% tax_es$common_name)
})

test_that("get_ebird_taxonomy version works", {
  tax_2016 <- get_ebird_taxonomy(version = 2016)
  tax_2018 <- get_ebird_taxonomy(version = 2018)
  expect_s3_class(tax_2016, "data.frame")
  expect_type(tax_2016$scientific_name, "character")
  expect_type(tax_2016$species_code, "character")
  expect_false("whiant1" %in% tax_2016$species_code)
  expect_true("whiant1" %in% tax_2018$species_code)
})

test_that("get_ebird_taxonomy error handling", {
  expect_error(get_ebird_taxonomy(version = "abcd"))
  expect_error(get_ebird_taxonomy(version = 2010))
  expect_error(get_ebird_taxonomy(locale = 27))
  expect_error(get_ebird_taxonomy(locale = c("es", "en")))
})
