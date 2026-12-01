## Submission

This is a new release. The package is a client for a public, keyless web API
(<https://jourtempo.fr/api/>).

* Functions that use the web return `NULL` with an informative message when the
  resource is unavailable, as asked by the CRAN policy.
* Examples that call the API are wrapped in `\donttest{}`.
* Tests run offline against small copies of the API files in
  `tests/testthat/fixtures`; the only online test is skipped on CRAN.

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

## Test environments

* GitHub Actions: ubuntu-latest (R release, devel, oldrel-1), windows-latest
  (R release), macos-latest (R release)
