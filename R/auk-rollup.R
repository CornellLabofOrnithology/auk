#' Roll up eBird taxonomy to species
#'
#' The eBird Basic Dataset (EBD) includes both true species and every other
#' field-identifiable taxon that could be relevant for birders to report. This
#' includes taxa not identifiable to a species (e.g. hybrids) and taxa reported
#' below the species level (e.g. subspecies). This function produces a list of
#' observations of true species, by removing the former and rolling the latter
#' up to the species level. In the resulting EBD data.frame,
#' `category` will be `"species"` for all records and the subspecies fields will
#' be dropped. By default, [read_ebd()] calls `ebd_rollup()` when importing an
#' eBird data file.
#'
#' @param x data.frame; data frame of eBird data, typically as imported by
#'   [read_ebd()]
#' @param drop_higher logical; whether to remove taxa above species during the
#'   rollup process, e.g. "spuhs" like "duck sp.".
#' @param drop_domestic logical; whether to remove domestic and feral taxa
#'   (category `"domestic"`, e.g. Mallard (Domestic type)) instead of rolling
#'   them up to their parent species. Defaults to `FALSE`, in which case
#'   domestic records are combined with the wild-type species.
#'
#' @details When rolling observations up to species level the observed counts
#'   are summed across any taxa that resolve to the same species. However, if
#'   any of these taxa have a count of "X" (i.e. the observer did not enter a
#'   count), then the rolled up record will get an "X" as well. For example, if
#'   an observer saw 3 Myrtle and 2 Audubon's Warblers, this will roll up to 5
#'   Yellow-rumped Warblers. However, if an "X" was entered for Myrtle, this
#'   would roll up to "X" for Yellow-rumped Warbler.
#'
#'   The eBird taxonomy groups taxa into eight different categories. These
#'   categories, and the way they are treated by [auk_rollup()] are as follows:
#'
#'   - **Species:** e.g., Mallard. Combined with lower level taxa if present on
#'   the same checklist.
#'   - **ISSF or Identifiable Sub-specific Group:** Identifiable subspecies or
#'   group of subspecies, e.g., Mallard (Mexican). Rolled-up to species level.
#'   - **Intergrade:** Hybrid between two ISSF (subspecies or subspecies
#'   groups), e.g., Mallard (Mexican intergrade. Rolled-up to species level.
#'   - **Form:** Miscellaneous other taxa, including recently-described species
#'   yet to be accepted or distinctive forms that are not universally accepted
#'   (Red-tailed Hawk (Northern), Upland Goose (Bar-breasted)). If the checklist
#'   contains multiple taxa corresponding to the same species, the lower level
#'   taxa are rolled up, otherwise these records are left as is.
#'   - **Spuh:**  Genus or identification at broad level -- e.g., duck sp.,
#'   dabbling duck sp.. Dropped by `auk_rollup()`.
#'   - **Slash:** Identification to Species-pair e.g., American Black
#'   Duck/Mallard). Dropped by `auk_rollup()`.
#'   - **Hybrid:** Hybrid between two species, e.g., American Black Duck x
#'   Mallard (hybrid). Dropped by `auk_rollup()`.
#'   - **Domestic:** Distinctly-plumaged domesticated varieties that may be
#'   free-flying (these do not count on personal lists) e.g., Mallard (Domestic
#'   type). Rolled up to the parent species by default, since they share its
#'   scientific name; dropped if `drop_domestic = TRUE`.
#'
#'   The rollup process is based on the eBird taxonomy, which is updated once a
#'   year in August. The `auk` package includes a copy of the eBird taxonomy,
#'   current at the time of release; however, if the EBD and `auk` versions are
#'   not aligned, you may need to explicitly specify which version of the
#'   taxonomy to use, in which case the eBird API will be queried to get the
#'   correct version of the taxonomy.
#'
#' @return A data frame of the eBird data with taxonomic rollup applied.
#' @references Consult the [eBird taxonomy](https://ebird.org/science/use-ebird-data/the-ebird-taxonomy)
#'   page for further details.
#' @export
#' @family pre
#' @examples
#' # get the path to the example data included in the package
#' # in practice, provide path to ebd, e.g. f <- "data/ebd_relFeb-2018.txt
#' f <- system.file("extdata/ebd-rollup-ex.txt", package = "auk")
#' # read in data without rolling up
#' ebd <- read_ebd(f, rollup = FALSE)
#' # rollup
#' ebd_ru <- auk_rollup(ebd)
#' # keep higher taxa
#' ebd_higher <- auk_rollup(ebd, drop_higher = FALSE)
#'
#' # all taxa not identifiable to species are dropped
#' unique(ebd$category)
#' unique(ebd_ru$category)
#' unique(ebd_higher$category)
#'
#' # yellow-rump warbler subspecies rollup
#' library(dplyr)
#' # without rollup, there are multiple observations per checklists
#' ebd |>
#'   filter(common_name == "Yellow-rumped Warbler") |>
#'   select(checklist_id, category, common_name, subspecies_common_name,
#'          observation_count)
#' # with rollup, they have been combined
#' ebd_ru |>
#'   filter(common_name == "Yellow-rumped Warbler") |>
#'   select(checklist_id, category, common_name, observation_count)
auk_rollup <- function(x, drop_higher = TRUE, drop_domestic = FALSE) {
  assertthat::assert_that(
    is.data.frame(x),
    "scientific_name" %in% names(x),
    assertthat::is.flag(drop_domestic)
  )

  # return as is if already run
  if (isTRUE(attr(x, "rollup"))) {
    return(x)
  }

  # dplyr::slice_min() below drops the unique attribute set by auk_unique(),
  # so capture it here and reapply it to every return path
  was_unique <- isTRUE(attr(x, "unique"))

  # has auk_unique been applied?
  if ("checklist_id" %in% names(x)) {
    cid <- "checklist_id"
  } else {
    cid <- "sampling_event_identifier"
  }

  # domestic/feral taxa share the scientific_name of the parent species (eBird
  # stores the domestic-specific name in subspecies_scientific_name), so they
  # roll up to the species unless explicitly removed here
  if (drop_domestic && "category" %in% names(x)) {
    x <- x[is.na(x$category) | x$category != "domestic", ]
  }

  # get the ebird taxonomy version
  tax_full <- auk::ebird_taxonomy

  # remove anything not identifiable to a species
  if (drop_higher) {
    include <- "species"
  } else {
    include <- c("species", "slash", "spuh", "hybrid")
  }
  # include forms that don't roll up to a species
  # these are mostly undescribed species
  undesc <- dplyr::filter(
    tax_full,
    .data$category == "form",
    is.na(.data$report_as)
  )
  tax <- dplyr::filter(tax_full, .data$category %in% include)
  tax <- rbind(tax, undesc)
  tax <- dplyr::select(
    tax,
    "scientific_name",
    taxonomic_order_tax = "taxonomic_order",
    taxon_concept_id_tax = "taxon_concept_id"
  )
  # store taxa before filtering
  species_prefilter <- unique(x$scientific_name)
  x <- dplyr::inner_join(x, tax, by = "scientific_name")

  # identify which taxa were removed
  species_after <- unique(x$scientific_name)
  removed_species <- setdiff(species_prefilter, species_after)
  # exclude taxa that were intentionally removed, e.g. because they can't be
  # identified to species
  tax_dropped <- dplyr::filter(tax_full, !.data$category %in% include)
  removed_species <- setdiff(removed_species, tax_dropped$scientific_name)

  # if taxa were removed, print a warning
  if (length(removed_species) > 0) {
    warning_message <- paste(
      "Removed the following species due to invalid taxonomy:\n",
      paste(removed_species, collapse = ", "),
      "\n\nIf taxonomy was recently updated, try updating the package:",
      "\n- Run this command in R: install.packages('auk')",
      "\n or install the latest version from GitHub: remotes::install_github('CornellLabofOrnithology/auk')"
    )

    warning(warning_message, call. = FALSE)
  }

  if (nrow(x) == 0) {
    # if all species were removed, return an empty table
    if ("subspecies_common_name" %in% names(x)) {
      x$subspecies_common_name <- NULL
    }
    if ("subspecies_scientific_name" %in% names(x)) {
      x$subspecies_scientific_name <- NULL
    }
    attr(x, "rollup") <- TRUE
    attr(x, "unique") <- was_unique
    return(dplyr::as_tibble(x))
  }

  # split off checklist x species groups with only a single record (the vast
  # majority: no subspecies/form duplication to resolve) from groups with
  # multiple records that genuinely need to be rolled up. This avoids
  # running the expensive group_by()/slice_min() machinery below on the
  # full data set when it would be a no-op for almost all of it
  group_key <- paste(x[[cid]], x$scientific_name, sep = "\r")
  is_dup <- duplicated(group_key) | duplicated(group_key, fromLast = TRUE)
  x_single <- x[!is_dup, ]
  x_multi <- x[is_dup, ]

  # for singleton groups, the rollup below would be a no-op except for
  # normalizing a non-numeric count (e.g. "") to "X", so replicate just that
  count_num <- suppressWarnings(as.integer(x_single$observation_count))
  count_chr <- as.character(count_num)
  count_chr[is.na(count_num)] <- "X"
  x_single$observation_count <- count_chr
  x_single$taxonomic_order <- x_single$taxonomic_order_tax
  x_single$taxon_concept_id <- x_single$taxon_concept_id_tax
  x_single$taxonomic_order_tax <- NULL
  x_single$taxon_concept_id_tax <- NULL

  # summarize species for cases where multiple subspecies reported on same list
  sp <- dplyr::select(
    x_multi,
    dplyr::all_of(c(cid, "scientific_name", "observation_count"))
  )
  suppressWarnings({
    sp$count <- as.integer(sp$observation_count)
  })
  sp <- dplyr::group_by(
    sp,
    dplyr::across(dplyr::all_of(c(cid, "scientific_name")))
  )
  sp <- dplyr::summarise(sp, count = sum(.data$count), .groups = "drop")
  sp <- dplyr::mutate(
    sp,
    count = as.character(.data$count),
    count = dplyr::coalesce(.data$count, "X")
  )

  # drop any duplicate species records
  x_multi <- dplyr::group_by(
    x_multi,
    dplyr::across(dplyr::all_of(c(cid, "scientific_name")))
  )
  # give precedence to true species records
  x_multi <- dplyr::slice_min(
    x_multi,
    n = 1,
    order_by = .data$taxonomic_order_tax,
    with_ties = FALSE
  )
  x_multi <- dplyr::ungroup(x_multi)

  # update counts with summary
  x_multi <- dplyr::inner_join(x_multi, sp, by = c(cid, "scientific_name"))
  x_multi <- dplyr::mutate(
    x_multi,
    observation_count = .data$count,
    taxonomic_order = .data$taxonomic_order_tax,
    taxon_concept_id = .data$taxon_concept_id_tax
  )
  x_multi <- dplyr::select(
    x_multi,
    -"count",
    -"taxonomic_order_tax",
    -"taxon_concept_id_tax"
  )

  x <- dplyr::bind_rows(x_single, x_multi)

  # drop subspecies fields, set category to species
  if ("category" %in% names(x)) {
    x$category <- ifelse(x$category %in% include, x$category, "species")
  }
  if ("subspecies_common_name" %in% names(x)) {
    x$subspecies_common_name <- NULL
  }
  if ("subspecies_scientific_name" %in% names(x)) {
    x$subspecies_scientific_name <- NULL
  }

  # attribute flag
  attr(x, "rollup") <- TRUE
  attr(x, "unique") <- was_unique
  return(dplyr::as_tibble(x))
}
