# auk 0.10.1

- auk_rollup() gains a `drop_domestic` argument. Version 0.10.0 started
  always dropping "domestic"/feral taxa (e.g. feral pigeons); the default
  (`drop_domestic = FALSE`) now restores the pre-0.10.0 behavior of rolling
  them up into their parent species, and `drop_domestic = TRUE` removes them
- fix auk_filter() and auk_split() failing with large species lists, e.g.
  with mawk or on Linux (issue #33, PR #100)
- fix auk_observer() filters returning no checklists from current sampling
  event files, which use the obsr observer ID prefix (PR #100)
- fix auk_time() excluding checklists started exactly at the end of the time
  range, e.g. 09:00 with `start_time = c("06:00", "09:00")` (PR #101)
- fix auk_last_edited() excluding records edited on the last day of the date
  range (PR #101)
- fix filter_repeat_visits() making the first closure period one day shorter
  than `n_days` (PR #101)
- fix auk_unique() not checking protocol when flagging effort_disagreement in
  current EBD files, which name the column "PROTOCOL NAME" (PR #101)
- remove auk_clean(), which has been deprecated since 0.3.0

# Test environments

- local OS X install, R 4.6
- OS X (github actions), R 4.6
- Windows (github actions), R 4.6
- ubuntu 14.04 (github actions), R 4.6
- win-builder (devel and release)

# R CMD check results

0 ERRORs | 0 WARNINGs | 0 NOTEs

## revdepcheck results

We checked 1 reverse dependencies, comparing R CMD check results across CRAN and dev versions of this package.

 * We saw 0 new problems
 * We failed to check 0 packages
