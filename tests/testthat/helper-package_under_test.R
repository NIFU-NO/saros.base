# Quarto renders each page in an R process of its own, and that process loads
# the saros.base installed in the library, not the code under test. A drafted
# chapter calls saros.base::aggregate_metadata_yml(), and one drafted with
# display rules saros.base::read_display_rules(), so with another saros.base
# installed the render tests rendered with that one (#422).
#
# local_package_under_test() installs the code under test into a temporary
# library, once per session, and puts that library first on R_LIBS until the
# calling test ends, for Quarto and every other R process the test starts.
# Under R CMD check the tests run against the installed package, which is the
# code under test, so there it does nothing. Each render gate calls it.
local_package_under_test <- function(envir = parent.frame()) {
  lib <- package_under_test_library()
  if (is.null(lib)) {
    return(invisible(NULL))
  }
  libs <- c(lib, strsplit(Sys.getenv("R_LIBS"), .Platform$path.sep, fixed = TRUE)[[1]])
  withr::local_envvar(
    R_LIBS = paste(unique(libs[nzchar(libs)]), collapse = .Platform$path.sep),
    .local_envir = envir
  )
  invisible(lib)
}

package_under_test <- new.env(parent = emptyenv())

package_under_test_library <- function() {
  if (exists("lib", envir = package_under_test, inherits = FALSE)) {
    return(get("lib", envir = package_under_test))
  }
  root <- testthat::test_path("..", "..")
  # An installed package also has an R/ folder, but without sources.
  if (length(list.files(file.path(root, "R"), pattern = "[.][Rr]$")) == 0) {
    assign("lib", NULL, envir = package_under_test)
    return(NULL)
  }
  lib <- file.path(tempdir(), "saros.base-under-test")
  dir.create(lib, showWarnings = FALSE)
  res <- processx::run(
    file.path(R.home("bin"), "R"),
    c("CMD", "INSTALL", "--no-docs", "--no-multiarch", paste0("--library=", lib), normalizePath(root)),
    error_on_status = FALSE, stderr_to_stdout = TRUE
  )
  if (res$status != 0) {
    stop("Could not install the code under test for the render tests:\n", res$stdout, call. = FALSE)
  }
  assign("lib", normalizePath(lib, winslash = "/"), envir = package_under_test)
  get("lib", envir = package_under_test)
}
