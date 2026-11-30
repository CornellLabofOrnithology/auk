# auk 0.10.1

- auk_rollup() gains a `drop_domestic` argument. Version 0.10.0 started
  always dropping "domestic"/feral taxa (e.g. feral pigeons); the default
  (`drop_domestic = FALSE`) now restores the pre-0.10.0 behavior of rolling
  them up into their parent species, and `drop_domestic = TRUE` removes them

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
