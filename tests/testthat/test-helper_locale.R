test_that("restore_ctype() sets back a locale whose name is not ASCII, from one that is not UTF-8 (#418)", {
  # "Norwegian Bokmål_Norway.utf8" is what Sys.getlocale() gives on a
  # Norwegian Windows machine. From C or CP1252, Sys.setlocale() alone refuses
  # that name, and the session stays in the other character set.
  old <- Sys.getlocale("LC_CTYPE")
  withr::defer(restore_ctype(old))
  suppressWarnings(Sys.setlocale("LC_CTYPE", "English_United States.utf8"))
  name <- paste0("Norwegian Bokm", intToUtf8(0xE5), "l_Norway.utf8")
  skip_if(
    !nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", name))),
    "No locale with a name outside ASCII could be set."
  )
  saved <- Sys.getlocale("LC_CTYPE")

  refused <- logical()
  for (via in c("C", "English_United States.1252")) {
    if (!nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", via))) ||
      isTRUE(l10n_info()[["UTF-8"]])) {
      next
    }
    # Positive control: Sys.setlocale() alone does not set the name back.
    refused[[via]] <- !nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", saved)))
    suppressWarnings(Sys.setlocale("LC_CTYPE", via))

    restore_ctype(saved)
    expect_identical(Sys.getlocale("LC_CTYPE"), saved, info = via)
    expect_true(l10n_info()[["UTF-8"]], info = via)
  }
  expect_true(any(refused))
})

test_that("restore_ctype() warns when the locale cannot be set back (#418)", {
  old <- Sys.getlocale("LC_CTYPE")
  withr::defer(restore_ctype(old))
  expect_warning(restore_ctype("no_such_locale"), "could not be set back")
})
