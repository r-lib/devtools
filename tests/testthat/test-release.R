test_that("release() is deprecated", {
  expect_snapshot(. <- release(), error = TRUE)
})

test_that("req_perform_cran() reports an unavailable submission form", {
  skip_if_not_installed("httr2")

  httr2::local_mocked_responses(list(
    httr2::response(503, url = cran_submission_url)
  ))

  expect_snapshot(
    req_perform_cran(httr2::request(cran_submission_url)),
    error = TRUE
  )
})

test_that("flag_release() keeps the SHA on its line in a narrow console", {
  skip_if_not(nzchar(Sys.which("git")))
  pkg <- local_package_create()
  withr::local_envvar(
    GIT_AUTHOR_NAME = "a",
    GIT_AUTHOR_EMAIL = "a@example.com",
    GIT_COMMITTER_NAME = "a",
    GIT_COMMITTER_EMAIL = "a@example.com"
  )
  git <- function(...) system2("git", c("-C", pkg, ...), stdout = TRUE)
  git("init", "-q")
  git("add", ".")
  git("commit", "-q", "-m", "init")
  sha <- git("rev-parse", "HEAD")

  withr::local_options(width = 40)
  usethis::ui_silence(suppressMessages(
    usethis::with_project(pkg, flag_release(pkg))
  ))

  lines <- readLines(path(pkg, "CRAN-SUBMISSION"))
  expect_equal(lines[startsWith(lines, "SHA:")], paste("SHA:", sha))
})
