# Helpers -------------------------------------------------------------------

# Parsed dependency field from the package DESCRIPTION, without version
# constraints. Returns character(0) if the field is absent.
description_deps <- function(field) {
  desc_path <- test_path("..", "..", "DESCRIPTION")
  skip_if_not(file.exists(desc_path), "source tree not available (installed package)")

  desc <- read.dcf(desc_path)
  if (!field %in% colnames(desc) || is.na(desc[, field])) {
    return(character())
  }
  trimws(gsub("\\(.*?\\)", "", strsplit(desc[, field], ",")[[1]]))
}

# Pattern for a call that checks for `pkg` by name: rlang's check_installed()
# or is_installed(), or base requireNamespace(). The name has to be a string
# literal, so that a check for one package cannot vouch for another.
suggests_guard_pattern <- function(pkg) {
  paste0("(check_installed|is_installed|requireNamespace)\\(\\s*[\"']", pkg, "[\"']")
}

# Tests ---------------------------------------------------------------------

test_that("tibble is declared in Imports, because .onLoad() uses it", {
  # Guards GH #215: `.onLoad()` builds the default chunk templates with
  # `tibble::add_row()`. A package whose `.onLoad()` errors cannot be attached
  # at all, so this dependency must be hard, not suggested.
  skip_on_cran()
  expect_true("tibble" %in% description_deps("Imports"))
})

test_that("Suggests-only packages are used conditionally in R/", {
  # R-exts: "Packages in Suggests should be used conditionally."
  #
  # Each Suggests-only package used in a file must be named as a string literal
  # in a check_installed(), is_installed() or requireNamespace() call in that
  # same file (see suggests_guard_pattern()). Associating the guard with
  # the specific package -- rather than accepting any check_installed() anywhere
  # in the file -- stops one guarded package from vouching for an unguarded one.
  skip_on_cran()

  r_dir <- test_path("..", "..", "R")
  # An *installed* package also has an R/ directory, but it holds saros.base.rdb
  # rather than sources -- so presence of the directory is not enough, and
  # scanning it would otherwise pass vacuously.
  skip_if(
    length(list.files(r_dir, pattern = "[.][Rr]$")) == 0,
    "no R/ sources available (running against an installed package)"
  )

  suggests_only <- setdiff(description_deps("Suggests"), description_deps("Imports"))
  skip_if(length(suggests_only) == 0, "no Suggests-only packages declared")

  offenders <- character()
  for (file in list.files(r_dir, pattern = "[.][Rr]$", full.names = TRUE)) {
    src <- readLines(file, warn = FALSE)
    src <- src[!grepl("^\\s*#", src)] # roxygen and ordinary comments
    src <- gsub("\\{\\.[a-z_]+ [^}]*\\}", "", src) # cli inline markup, e.g. {.fun pkg::f}

    used <- unique(unlist(regmatches(
      src,
      gregexpr("[A-Za-z][A-Za-z0-9._]*(?=::)", src, perl = TRUE)
    )))

    for (pkg in intersect(used, suggests_only)) {
      if (!any(grepl(suggests_guard_pattern(pkg), src))) {
        offenders <- c(offenders, paste0(basename(file), ": ", pkg))
      }
    }
  }

  expect_equal(offenders, character(0))
})

test_that("the Suggests guard detector rejects a cross-vouching file", {
  # Guards the guard: a file that guards one package must not thereby be
  # treated as guarding another.
  src <- c(
    'rlang::check_installed("srvyr", reason = "to ungroup survey objects.")',
    "srvyr::ungroup(data)",
    "haven::write_sav(data, path)" # unguarded
  )
  guarded <- function(pkg) {
    any(grepl(suggests_guard_pattern(pkg), src))
  }
  expect_true(guarded("srvyr"))
  expect_false(guarded("haven"))

  # The same holds for a check that only asks whether it is installed.
  src <- c(
    'if (requireNamespace("jsonlite", quietly = TRUE)) jsonlite::read_json(f)',
    "haven::write_sav(data, path)" # unguarded
  )
  expect_true(guarded("jsonlite"))
  expect_false(guarded("haven"))
})
