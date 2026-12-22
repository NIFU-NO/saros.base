# Skips a test that needs a saros with thresholds named by variable
# (saros#662), such as c(follow_up_1 = 20, 5). Used by the tests of #394 and
# #335. saros is not in DESCRIPTION, so it is fetched by name: R CMD check
# warns about a `saros::` call in the tests.
skip_unless_saros_thresholds_by_variable <- function() {
  testthat::skip_if_not_installed("saros")
  makeme <- getExportedValue("saros", "makeme")
  # Two values, a name and a default: saros 1.6.3 takes a single named
  # number, and on two warns that it uses its default, then stops. A warning
  # alone also means the values were not taken.
  takes_them <- tryCatch(
    {
      makeme(
        data = saros.base::ex_survey, dep = "a_1", type = "cat_table_html",
        hide_for_crowd_if_valid_n_below = c(a_1 = 1, 0)
      )
      TRUE
    },
    warning = function(w) FALSE,
    error = function(e) FALSE
  )
  if (!takes_them) {
    testthat::skip("The installed saros cannot take thresholds named by variable (saros#662).")
  }
}
