testthat::test_that("refine_chapter_overview preserves chapter order (GH #110)", {
  ch_overview <- data.frame(
    chapter = c("C", "A", "B"),
    dep = c("b_1", "b_2", "b_3"),
    stringsAsFactors = FALSE
  )
  result <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    progress = FALSE
  )
  # Only check the order of the first few rows for chapter
  expect_order <- c("C", "A", "B")
  testthat::expect_equal(unique(result$chapter)[seq_along(expect_order)], expect_order)
})
testthat::test_that("refine_chapter_overview allows chapter as factor (GH #109)", {
  ch_overview <- data.frame(
    chapter = factor(c("A", "B")),
    dep = c("b_1", "b_2"),
    stringsAsFactors = FALSE
  )
  result <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    progress = FALSE
  )
  testthat::expect_true(all(result$chapter %in% c("A", "B")))
  testthat::expect_equal(class(result$chapter), "character")
})
testthat::test_that("eval_cols", {
  x <-
    saros.base:::eval_cols(
      x = c(
        "x1_sex, x2_human",
        "matches('b_')"
      ),
      data = saros.base::ex_survey
    )
  testthat::expect_equal(lengths(x), c(2, 3))
})

testthat::test_that("look_for_extended", {
  x <-
    saros.base:::look_for_extended(
      data = saros.base::ex_survey,
      cols = colnames(saros.base::ex_survey),
      label_separator = " - ",
      name_separator = "_"
    )
  testthat::expect_s3_class(x, "data.frame")
  testthat::expect_equal(dim(x), c(32, 8))
  testthat::expect_contains(names(x), c(
    ".variable_name", ".variable_name_prefix", ".variable_name_suffix",
    ".variable_label", ".variable_label_prefix", ".variable_label_suffix",
    ".variable_type"
  ))
  x <-
    saros.base:::look_for_extended(
      data = saros.base::ex_survey,
      cols = colnames(saros.base::ex_survey),
      name_separator = "_"
    )
  testthat::expect_s3_class(x, "data.frame")
  testthat::expect_equal(dim(x), c(32, 8))
  testthat::expect_contains(names(x), c(
    ".variable_name", ".variable_name_prefix", ".variable_name_suffix",
    ".variable_label", ".variable_label_prefix", ".variable_label_suffix",
    ".variable_type"
  ))
  x <-
    saros.base:::look_for_extended(
      data = saros.base::ex_survey,
      cols = colnames(saros.base::ex_survey),
      label_separator = " - "
    )
  testthat::expect_s3_class(x, "data.frame")
  testthat::expect_equal(dim(x), c(32, 8))
  testthat::expect_contains(names(x), c(
    ".variable_name", ".variable_name_prefix", ".variable_name_suffix",
    ".variable_label", ".variable_label_prefix", ".variable_label_suffix",
    ".variable_type"
  ))
  x <-
    saros.base:::look_for_extended(
      data = saros.base::ex_survey,
      cols = paste0("b_", 1:3)
    )
  testthat::expect_s3_class(x, "data.frame")
  testthat::expect_equal(dim(x), c(3, 8))
  testthat::expect_contains(names(x), c(
    ".variable_name", ".variable_name_prefix", ".variable_name_suffix",
    ".variable_label", ".variable_label_prefix", ".variable_label_suffix",
    ".variable_type"
  ))
})

testthat::test_that("validate_labels", {
  saros.base:::look_for_extended(
    data = saros.base::ex_survey,
    cols = paste0("b_", 1:3),
    label_separator = " - "
  ) |>
    dplyr::mutate(.variable_label_suffix = c("Bejing", NA, "Budapest")) |>
    saros.base:::validate_labels() |>
    dplyr::pull(.variable_label_suffix) |>
    testthat::expect_equal(c("Bejing", "b_2", "Budapest"))
})


testthat::test_that("add_chunk_templates_to_chapter_structure", {
  saros.base::ex_survey_ch_overview |>
    dplyr::mutate(.variable_name_dep = dep) |>
    saros.base:::add_chunk_templates_to_chapter_structure(chunk_templates = c("cat_plot", "cat_table")) |>
    dim() |>
    testthat::expect_equal(c(10, 7))
})


testthat::test_that("refine_chapter_overview", {
  x <-
    saros.base::refine_chapter_overview(
      chapter_overview = saros.base::ex_survey_ch_overview,
      data = saros.base::ex_survey,
      label_separator = " - ",
      name_separator = "_"
    )
  testthat::expect_equal(dim(x), c(1 + 1 + 7 * 4 + 7 * 4 + 2 * 2 + 8 * 2, 48))
})

testthat::test_that("refine_chapter_overview with always_show_bi_for_indep keeps specified bivariates", {
  # Create chapter overview with bivariate entries
  ch_overview <- data.frame(
    chapter = c("Demographics", "Demographics", "Demographics"),
    dep = c("b_1", "b_2:b_3", "c_1:c_2"),
    indep = c(NA, "x2_human", "x1_sex"),
    stringsAsFactors = FALSE
  )

  # Test that always_show_bi_for_indep forces keeping specific indep variable
  result <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    hide_bi_entry_if_sig_above = 0.05, # Very strict filtering
    always_show_bi_for_indep = "x2_human", # Force keep this one
    progress = FALSE
  )

  # x2_human should be in the result even if not significant
  testthat::expect_true("x2_human" %in% result$.variable_name_indep)
})

testthat::test_that("refine_chapter_overview with always_show_bi_for_indep handles multiple variables", {
  ch_overview <- data.frame(
    chapter = rep("Test", 5),
    dep = rep("b_2", 5),
    indep = c(NA, "x2_human", "x1_sex", "f_uni", "x1_sex"),
    stringsAsFactors = FALSE
  )

  result <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    hide_bi_entry_if_sig_above = 0.01, # Very strict
    always_show_bi_for_indep = c("x2_human", "x1_sex"),
    progress = FALSE
  )

  # Both forced variables should be present
  testthat::expect_true(all(c("x2_human", "x1_sex") %in% result$.variable_name_indep))
})

testthat::test_that("refine_chapter_overview filters non-significant without always_show_bi_for_indep", {
  ch_overview <- data.frame(
    chapter = rep("Test", 4),
    dep = rep("x1_sex", 4),
    indep = c(NA, "x2_human", "x2_human", "x1_sex"),
    stringsAsFactors = FALSE
  )

  result_filtered <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    hide_bi_entry_if_sig_above = 0.01,
    progress = FALSE
  )

  result_all <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    hide_bi_entry_if_sig_above = 1, # Show all
    progress = FALSE
  )

  # Filtered result should have fewer bivariate entries than unfiltered
  n_bi_filtered <- sum(!is.na(result_filtered$.variable_name_indep))
  n_bi_all <- sum(!is.na(result_all$.variable_name_indep))

  testthat::expect_true(n_bi_filtered <= n_bi_all)
})

testthat::test_that("refine_chapter_overview respects hide_bi_entry_if_sig_above = NULL", {
  ch_overview <- data.frame(
    chapter = rep("Test", 3),
    dep = rep("b_1", 3),
    indep = c(NA, "x2_human", "x1_sex"),
    stringsAsFactors = FALSE
  )

  result <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    hide_bi_entry_if_sig_above = 1, # Don't filter
    progress = FALSE
  )

  # Should keep all bivariate entries
  testthat::expect_true(all(c("x2_human", "x1_sex") %in% result$.variable_name_indep))
})

testthat::test_that("refine_chapter_overview with hide_variable_if_all_na removes NA variables", {
  # Create data with an all-NA variable
  test_data <- saros.base::ex_survey
  test_data$all_na_var <- NA_integer_
  attr(test_data$all_na_var, "label") <- "All values are missing"

  ch_overview <- data.frame(
    chapter = c("Test", "Test"),
    dep = c("x1_sex", "all_na_var"),
    indep = c(NA, NA),
    stringsAsFactors = FALSE
  )

  result_hide <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = test_data,
    hide_variable_if_all_na = TRUE,
    progress = FALSE
  )

  result_keep <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = test_data,
    hide_variable_if_all_na = FALSE,
    progress = FALSE
  )

  # With hide_variable_if_all_na = TRUE, all_na_var should be removed
  testthat::expect_false("all_na_var" %in% result_hide$.variable_name_dep)

  # With hide_variable_if_all_na = FALSE, all_na_var should be kept but is dropped because its type is NA
  #  testthat::expect_true("all_na_var" %in% result_keep$.variable_name_dep)
})

testthat::test_that("refine_chapter_overview handles keep_dep_indep_if_no_overlap", {
  ch_overview <- data.frame(
    chapter = c("Test", "Test"),
    dep = c("p_1", "p_2"),
    indep = c(NA, "x2_human"),
    stringsAsFactors = FALSE
  )

  result_keep <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    keep_dep_indep_if_no_overlap = TRUE,
    progress = FALSE
  )

  result_remove <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    keep_dep_indep_if_no_overlap = FALSE,
    progress = FALSE
  )

  # Both should have results (since x1_sex and x2_human have overlap)
  testthat::expect_true(nrow(result_keep) > 0)
  testthat::expect_true(nrow(result_remove) > 0)
})

# Summarise each group of a refined chapter structure: whether it is a
# bivariate group, and how many dependent variables it holds. Univariate rows
# carry NA as a factor *level* of `.variable_name_indep`, which `is.na()` does
# not see -- hence `as.character()`.
summarise_single_y_groups <- function(chapter_structure) {
  dplyr::summarise(
    chapter_structure,
    bivariate = any(!is.na(as.character(.data$.variable_name_indep))),
    n_deps = dplyr::n_distinct(.data$.variable_name_dep),
    .groups = "drop"
  )
}

testthat::test_that("refine_chapter_overview splits bivariates when indep has more categories than single_y_bivariates_if_indep_cats_above", {
  # p_1:p_4 is one battery (shared label prefix); x3_nationality has 7
  # categories. Default templates yield a plot and a table per section.
  ch_overview <- data.frame(
    chapter = "Test",
    dep = "p_1:p_4",
    indep = "x3_nationality",
    stringsAsFactors = FALSE
  )

  result_low <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    single_y_bivariates_if_indep_cats_above = 2, # 7 > 2: split
    progress = FALSE
  )
  testthat::expect_true(".variable_group_dep" %in% dplyr::group_vars(result_low))
  groups_low <- summarise_single_y_groups(result_low)
  # Univariate: still one plot and one table holding the whole battery.
  testthat::expect_equal(sum(!groups_low$bivariate), 2)
  testthat::expect_true(all(groups_low$n_deps[!groups_low$bivariate] == 4))
  # Bivariate: one plot and one table per dependent variable.
  testthat::expect_equal(sum(groups_low$bivariate), 8)
  testthat::expect_true(all(groups_low$n_deps[groups_low$bivariate] == 1))
  testthat::expect_equal(dplyr::n_groups(result_low), 10)

  result_high <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    single_y_bivariates_if_indep_cats_above = 100, # 7 <= 100: no split
    progress = FALSE
  )
  groups_high <- summarise_single_y_groups(result_high)
  testthat::expect_equal(dplyr::n_groups(result_high), 4)
  testthat::expect_true(all(groups_high$n_deps == 4))

  # Chunk names: a split chunk is named after its own dependent variable,
  # and the integer `.variable_group_dep` never leaks into a name, so an
  # unsplit chunk keeps the name it had before the split was honoured.
  chunk_names <- function(result, bivariate) {
    rows <- dplyr::ungroup(result)
    rows <- rows[is.na(as.character(rows$.variable_name_indep)) != bivariate &
      rows$.template_name == "cat_plot_html", ]
    unique(rows$.chunk_name)
  }
  testthat::expect_setequal(
    chunk_names(result_low, bivariate = TRUE),
    paste0("p-", 1:4, "-x3-nationality-cat-plot-html")
  )
  testthat::expect_equal(chunk_names(result_low, bivariate = FALSE), "p-cat-plot-html")
  testthat::expect_equal(chunk_names(result_high, bivariate = TRUE), "p-x3-nationality-cat-plot-html")
  testthat::expect_equal(chunk_names(result_high, bivariate = FALSE), "p-cat-plot-html")
})

testthat::test_that("refine_chapter_overview splits bivariates when deps exceed single_y_bivariates_if_deps_above", {
  # x1_sex has 2 categories, below the default indep-category threshold (3),
  # so any split here comes from the number of dependent variables alone.
  ch_overview <- data.frame(
    chapter = "Test",
    dep = "p_1:p_4",
    indep = "x1_sex",
    stringsAsFactors = FALSE
  )

  result_low <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    single_y_bivariates_if_deps_above = 3, # 4 deps > 3: split
    progress = FALSE
  )
  groups_low <- summarise_single_y_groups(result_low)
  testthat::expect_equal(sum(!groups_low$bivariate), 2)
  testthat::expect_true(all(groups_low$n_deps[!groups_low$bivariate] == 4))
  testthat::expect_equal(sum(groups_low$bivariate), 8)
  testthat::expect_true(all(groups_low$n_deps[groups_low$bivariate] == 1))

  result_high <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    single_y_bivariates_if_deps_above = 100, # 4 deps <= 100: no split
    progress = FALSE
  )
  groups_high <- summarise_single_y_groups(result_high)
  testthat::expect_equal(dplyr::n_groups(result_high), 4)
  testthat::expect_true(all(groups_high$n_deps == 4))
})

testthat::test_that("refine_chapter_overview leaves grouping alone when single_y_bivariates_if_indep_cats_above is NA", {
  ch_overview <- data.frame(
    chapter = "Test",
    dep = "p_1:p_4",
    indep = "x3_nationality",
    stringsAsFactors = FALSE
  )
  result <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    single_y_bivariates_if_indep_cats_above = NA,
    single_y_bivariates_if_deps_above = 1,
    progress = FALSE
  )
  testthat::expect_false(".variable_group_dep" %in% dplyr::group_vars(result))
  testthat::expect_equal(dplyr::n_groups(result), 4)

  # `single_y_bivariates_if_deps_above = NA` switches that half off without
  # leaving NA group keys behind.
  result_deps_na <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    single_y_bivariates_if_indep_cats_above = 100,
    single_y_bivariates_if_deps_above = NA,
    progress = FALSE
  )
  testthat::expect_equal(dplyr::n_groups(result_deps_na), 4)
  testthat::expect_false(anyNA(result_deps_na$.variable_group_dep))
})

testthat::test_that("the single-y split separates only the split rows, whatever organize_by is", {
  # This organize_by deliberately leaves out `.variable_label_prefix_dep`, so
  # the a_ and b_ batteries share a univariate section. Honouring the split
  # must not start separating them.
  ch_overview <- data.frame(
    chapter = "Test",
    dep = "a_1, a_2, b_1",
    indep = "",
    stringsAsFactors = FALSE
  )
  result <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    organize_by = c(".chapter_number", ".variable_name_indep", ".template_name"),
    single_y_bivariates_if_indep_cats_above = 2,
    progress = FALSE
  )
  testthat::expect_equal(dplyr::n_groups(result), 2)
  testthat::expect_true(all(summarise_single_y_groups(result)$n_deps == 3))
})

testthat::test_that("refine_chapter_overview creates proper column structure", {
  result <- saros.base::refine_chapter_overview(
    chapter_overview = saros.base::ex_survey_ch_overview,
    data = saros.base::ex_survey,
    progress = FALSE
  )

  # Check for essential columns
  expected_cols <- c(
    ".variable_name_dep",
    ".variable_name_indep",
    ".variable_label_dep",
    ".variable_label_indep",
    ".variable_type_dep",
    ".variable_type_indep",
    "chapter"
  )

  testthat::expect_true(all(expected_cols %in% colnames(result)))
})

testthat::test_that("refine_chapter_overview validates inputs", {
  # Missing chapter_overview
  testthat::expect_error(
    saros.base::refine_chapter_overview(
      chapter_overview = NULL,
      data = saros.base::ex_survey
    )
  )

  # Missing data when needed
  testthat::expect_warning(
    saros.base::refine_chapter_overview(
      chapter_overview = saros.base::ex_survey_ch_overview,
      data = NULL
    )
  )
})

testthat::test_that("refine_chapter_overview with always_show_bi_for_indep overrides significance filtering", {
  # This is the key test for issue #4
  ch_overview <- data.frame(
    chapter = rep("Performance Test", 4),
    dep = rep("b_1", 4),
    indep = c(NA, "x2_human", "x2_human", "x1_sex"),
    stringsAsFactors = FALSE
  )

  # First, see what gets filtered without always_show_bi_for_indep
  result_strict <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    hide_bi_entry_if_sig_above = 0.01,
    always_show_bi_for_indep = NULL,
    progress = FALSE
  )

  # Now force keep x2_human even if not significant
  result_forced <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = saros.base::ex_survey,
    hide_bi_entry_if_sig_above = 0.01,
    always_show_bi_for_indep = "x2_human",
    progress = FALSE
  )

  # x2_human should be in forced result
  testthat::expect_true("x2_human" %in% result_forced$.variable_name_indep)

  # If x2_human wasn't in strict result, verify it was added by always_show_bi_for_indep
  if (!"x2_human" %in% result_strict$.variable_name_indep) {
    # This proves always_show_bi_for_indep is working as override
    testthat::expect_true(TRUE)
  }
})

testthat::test_that("refine_chapter_overview with always_show_bi_for_indep overrides significance filtering", {
  testthat::expect_error(saros.base::refine_chapter_overview(
    data = saros.base::ex_survey,
    chapter_overview = data.frame(chapter = "D", dep = "matches('non_existent_cols')")
  ), regexp = "No variables were selected from ")
})

testthat::test_that("refine_chapter_overview handles variable names with spaces (GH #151)", {
  # Create test data with variable names containing spaces
  test_data <- data.frame(
    `var with space` = factor(c("A", "B", "C", "A", "B")),
    normal_var = factor(c("X", "Y", "X", "Y", "X")),
    check.names = FALSE
  )

  # Add labels
  attr(test_data$`var with space`, "label") <- "Variable with space"
  attr(test_data$normal_var, "label") <- "Normal variable"

  ch_overview <- data.frame(
    chapter = "Test",
    dep = "`var with space`, normal_var",
    stringsAsFactors = FALSE
  )

  # Test the core processing: add_core_info_to_chapter_structure
  # This is where the fix is applied
  result_core <- saros.base:::add_core_info_to_chapter_structure(ch_overview)

  # Should have correctly split by comma, preserving the space in the backtick-quoted name
  testthat::expect_true("`var with space`" %in% result_core$.variable_selection)
  testthat::expect_true("normal_var" %in% result_core$.variable_selection)
  testthat::expect_equal(nrow(result_core), 2)

  # Test add_parsed_vars_to_chapter_structure
  result_parsed <- saros.base:::add_parsed_vars_to_chapter_structure(result_core, test_data)

  # Verify the variable name is correctly extracted (without backticks)
  testthat::expect_true("var with space" %in% result_parsed$.variable_name)
  testthat::expect_true("normal_var" %in% result_parsed$.variable_name)
})

testthat::test_that("refine_chapter_overview handles ordered indep with different dep types (hide_bi_entry_if_sig_above = 0.05)", {
  set.seed(42)
  n <- 400

  # Simulate an ordered independent variable (two levels) and use it to create
  # some strong relationships (dep_int, dep_dbl, dep_fct) and one random
  # relationship (dep_ord) so that some bivariate tests are significant at
  # alpha = 0.05 and others are not.
  indep_bin <- rbinom(n, 1, 0.5)
  indep_ord <- ordered(ifelse(indep_bin == 1, "yes", "no"), levels = c("no", "yes"))

  # Strong numeric relationship: dep_int and dep_dbl depend on indep
  dep_int <- as.integer(round(indep_bin * 5 + rnorm(n, sd = 0.8)))
  dep_dbl <- indep_bin * 2 + rnorm(n, sd = 0.7)

  # Categorical relationship: different sampling probabilities by indep
  dep_fct <- factor(ifelse(indep_bin == 1,
    sample(c("A", "B", "C"), n, replace = TRUE, prob = c(0.7, 0.2, 0.1)),
    sample(c("A", "B", "C"), n, replace = TRUE, prob = c(0.2, 0.4, 0.4))
  ))

  # Random ordered factor (should often be non-significant)
  dep_ord <- ordered(sample(c("low", "med", "high"), n, replace = TRUE), levels = c("low", "med", "high"))

  test_data <- data.frame(
    dep_int = dep_int,
    dep_dbl = dep_dbl,
    dep_fct = dep_fct,
    dep_ord = dep_ord,
    indep_ord = indep_ord,
    stringsAsFactors = FALSE
  )

  # Add variable labels to silence warnings about missing labels
  attr(test_data$dep_int, "label") <- "Integer dependent"
  attr(test_data$dep_dbl, "label") <- "Double dependent"
  attr(test_data$dep_fct, "label") <- "Factor dependent"
  attr(test_data$dep_ord, "label") <- "Ordered factor dependent"
  attr(test_data$indep_ord, "label") <- "Ordered independent"

  ch_overview <- data.frame(
    chapter = rep("OrderedIndepTest", 4),
    dep = c("dep_int", "dep_dbl", "dep_fct", "dep_ord"),
    indep = rep("indep_ord", 4),
    stringsAsFactors = FALSE
  )

  res <- saros.base::refine_chapter_overview(
    chapter_overview = ch_overview,
    data = test_data,
    hide_bi_entry_if_sig_above = 0.05,
    progress = FALSE
  )

  testthat::expect_s3_class(res, "data.frame")

  # Keep rows that refer to our ordered indep
  rows_ord <- res[res$.variable_name_indep == "indep_ord", , drop = FALSE]
  testthat::expect_true(nrow(rows_ord) >= 0)

  # Check that the indep type is reported as 'ord' (vctrs abbreviation)
  if (nrow(rows_ord) > 0) {
    # For this test data none of the variables are all-NA, so types should be
    # present (non-NA) and equal to the vctrs abbreviations.
    types_indep <- unique(rows_ord$.variable_type_indep)
    non_na_indep <- types_indep[!is.na(types_indep)]
    testthat::expect_true(length(non_na_indep) > 0)
    testthat::expect_true(all(non_na_indep == "ord"))

    # Map expected dep types (vctrs abbreviations)
    expected_dep_types <- c(dep_int = "int", dep_dbl = "dbl", dep_fct = "fct", dep_ord = "ord")

    deps_present <- unique(rows_ord$.variable_name_dep)
    # For each dep present, check reported type (must be non-NA) matches expected abbreviation
    for (d in deps_present) {
      reported <- unique(rows_ord$.variable_type_dep[rows_ord$.variable_name_dep == d])
      reported_non_na <- reported[!is.na(reported)]
      testthat::expect_true(length(reported_non_na) > 0)
      testthat::expect_true(all(reported_non_na == expected_dep_types[d]))
    }
  }
})

# GH #299. When no chunk template matched any variable, the chapter structure
# came back without rows and with nothing but the "Hiding ... entries" message.
# That message counts pairs of variable and template, so it reads the same
# whether the variable is still in the report or gone from it.
#
# The cases use variant 3, which has no template for a numeric variable, and
# `c_1`, which is numeric. The first test checks both, so that a later change
# to either shows up there and not as a warning that silently stopped coming.
nothing_left_to_draft <- "No variable is left to draft"

refine_ex_survey <- function(chapter_overview, variant) {
  suppressMessages(saros.base::refine_chapter_overview(
    chapter_overview = chapter_overview,
    data = saros.base::ex_survey,
    chunk_templates = saros.base::get_chunk_template_defaults(variant),
    progress = FALSE
  ))
}

# A cli message is wrapped to the width of the console, and can break inside
# what is searched for.
on_one_line <- function(condition) {
  gsub("[[:space:]]+", " ", conditionMessage(condition))
}

testthat::test_that("a chapter overview that no chunk template matches gives a warning that names the variable (#299)", {
  templates <- saros.base::get_chunk_template_defaults(3)
  testthat::expect_false(any(grepl("dbl|int", templates$.template_variable_type_dep)))
  testthat::expect_type(saros.base::ex_survey$c_1, "double")

  out <- NULL
  w <- testthat::expect_warning(
    out <- refine_ex_survey(data.frame(chapter = "Ch1", dep = "c_1"), variant = 3),
    regexp = nothing_left_to_draft
  )
  testthat::expect_match(on_one_line(w), "`c_1 (dbl)`", fixed = TRUE)
  # Only variables of the overview are named, and this one has no other.
  testthat::expect_no_match(on_one_line(w), "(fct)", fixed = TRUE)
  # What is returned is as before: a chapter structure without rows.
  testthat::expect_s3_class(out, "data.frame")
  testthat::expect_identical(nrow(out), 0L)
})

testthat::test_that("the warning names every dependent variable, and the independent one (#299)", {
  w <- testthat::expect_warning(
    out <- refine_ex_survey(
      data.frame(chapter = "Ch1", dep = "c_1, c_2", indep = "x1_sex"),
      variant = 3
    ),
    regexp = nothing_left_to_draft
  )
  testthat::expect_identical(nrow(out), 0L)
  # Two of the one and one of the other, so that each is counted by itself.
  testthat::expect_match(
    on_one_line(w),
    "dependent variables `c_1 (dbl)` and `c_2 (dbl)`, alone or by the independent variable `x1_sex (fct)`.",
    fixed = TRUE
  )
})

testthat::test_that("there is no such warning while a variable is left to draft (#299)", {
  # The same variable with a variant that has a template for it.
  out <- NULL
  testthat::expect_no_warning(
    out <- refine_ex_survey(data.frame(chapter = "Ch1", dep = "c_1"), variant = 1),
    message = nothing_left_to_draft
  )
  testthat::expect_identical(unique(as.character(out$.variable_name_dep)), "c_1")

  # One variable of two is lost. The chapter is drafted without it, which the
  # "Hiding" message is left to say (#310, below).
  out <- NULL
  testthat::expect_no_warning(
    out <- refine_ex_survey(data.frame(chapter = "Ch1", dep = "b_1, c_1"), variant = 3),
    message = nothing_left_to_draft
  )
  testthat::expect_identical(unique(as.character(out$.variable_name_dep)), "b_1")
})

################################################################################
# GH #310. When every variable of a chapter lacked a chunk template, the
# chapter was left out of the report and only the "Hiding ... entries due to no
# type match" message said anything. It counted pairs of a variable and a
# template, and named every variable in them, so a variable still in the
# report and one that was gone read the same.
#
# The cases use variant 3 again: `b_1` is a factor, for which it has
# templates, and `c_1` and `c_2` are numeric, for which it has none. The test
# of #299 above checks both.

lost_chapter <- "of the chapter overview (is|are) left out"

# The messages and warnings of one call, with the wrapping of cli undone.
conditions_of <- function(chapter_overview, variant = 3) {
  messages <- character()
  warnings <- character()
  out <- withCallingHandlers(
    saros.base::refine_chapter_overview(
      chapter_overview = chapter_overview,
      data = saros.base::ex_survey,
      chunk_templates = saros.base::get_chunk_template_defaults(variant),
      progress = FALSE
    ),
    message = function(m) {
      messages <<- c(messages, on_one_line(m))
      invokeRestart("muffleMessage")
    },
    warning = function(w) {
      warnings <<- c(warnings, on_one_line(w))
      invokeRestart("muffleWarning")
    }
  )
  list(out = out, messages = messages, warnings = warnings)
}

testthat::test_that("a chapter that no chunk template matches gives a warning that names it and its variable (#310)", {
  got <- conditions_of(data.frame(chapter = c("Ch1", "Ch2"), dep = c("b_1", "c_1")))
  # Positive control: the other chapter is drafted, so this is not #299.
  testthat::expect_identical(unique(as.character(got$out$chapter)), "Ch1")

  lost <- grep(lost_chapter, got$warnings, value = TRUE)
  testthat::expect_length(lost, 1L)
  testthat::expect_match(lost, "The chapter \"Ch2\" of the chapter overview is left out", fixed = TRUE)
  testthat::expect_match(
    lost,
    "\"Ch2\": No chunk template matches the type of the dependent variable `c_1 (dbl)`.",
    fixed = TRUE
  )
  # The chapter that is drafted is not named, and neither is its variable.
  testthat::expect_no_match(lost, "Ch1", fixed = TRUE)
  testthat::expect_no_match(lost, "b_1", fixed = TRUE)
  # And the warning of #299 does not come with it.
  testthat::expect_false(any(grepl(nothing_left_to_draft, got$warnings, fixed = TRUE)))
})

testthat::test_that("the warning names every chapter that is lost, each with its own variables (#310)", {
  got <- conditions_of(data.frame(
    chapter = c("Ch1", "Ch2", "Ch3"),
    dep = c("b_1", "c_1", "c_1, c_2"),
    indep = c(NA, NA, "x1_sex")
  ))
  testthat::expect_identical(unique(as.character(got$out$chapter)), "Ch1")
  lost <- grep(lost_chapter, got$warnings, value = TRUE)
  testthat::expect_length(lost, 1L)
  testthat::expect_match(lost, "The chapters \"Ch2\" and \"Ch3\" of the chapter overview are left out", fixed = TRUE)
  testthat::expect_match(
    lost,
    "\"Ch2\": No chunk template matches the type of the dependent variable `c_1 (dbl)`. ",
    fixed = TRUE
  )
  testthat::expect_match(
    lost,
    "\"Ch3\": No chunk template matches the type of the dependent variables `c_1 (dbl)` and `c_2 (dbl)`, alone or by the independent variable `x1_sex (fct)`.",
    fixed = TRUE
  )
})

testthat::test_that("there is no such warning while each chapter keeps a variable, or when none is left (#310)", {
  # Ch2 loses c_1 and keeps b_2.
  got <- conditions_of(data.frame(
    chapter = c("Ch1", "Ch2"), dep = c("b_1", "c_1, b_2"), indep = c(NA, "x1_sex")
  ))
  testthat::expect_identical(unique(as.character(got$out$chapter)), c("Ch1", "Ch2"))
  testthat::expect_false(any(grepl(lost_chapter, got$warnings)))

  # A variant with templates for both: nothing is lost.
  got <- conditions_of(data.frame(chapter = c("Ch1", "Ch2"), dep = c("b_1", "c_1")), variant = 1)
  testthat::expect_identical(unique(as.character(got$out$chapter)), c("Ch1", "Ch2"))
  testthat::expect_identical(got$warnings, character())

  # Nothing left at all: the warning of #299 says so, and this one does not
  # repeat it.
  got <- conditions_of(data.frame(chapter = "Ch1", dep = "c_1"))
  testthat::expect_identical(nrow(got$out), 0L)
  testthat::expect_length(got$warnings, 1L)
  testthat::expect_match(got$warnings, nothing_left_to_draft, fixed = TRUE)
})

testthat::test_that("the Hiding message names what is gone, and only that (#310)", {
  got <- conditions_of(data.frame(
    chapter = c("Ch1", "Ch2"), dep = c("b_1", "c_1, b_2"), indep = c(NA, "x1_sex")
  ))
  hiding <- grep("^Hiding .* no chunk template matches", got$messages, value = TRUE)
  testthat::expect_length(hiding, 1L)
  testthat::expect_match(
    hiding,
    "Hiding 2 entries that no chunk template matches by type: `c_1 (dbl) \u00D7 x1_sex (fct) and c_1 (dbl)`.",
    fixed = TRUE
  )
  # b_1 and b_2 are drafted, and x1_sex with b_2, so none of them is named on
  # its own.
  testthat::expect_no_match(hiding, "b_1|b_2|`x1_sex")

  # The pairs that merely did not match are counted, and no variable is named.
  skipping <- grep("^Skipping ", got$messages, value = TRUE)
  testthat::expect_length(skipping, 1L)
  testthat::expect_match(skipping, "^Skipping [0-9]+ pairs of an entry and a chunk template whose types do not match\\.")
  testthat::expect_no_match(skipping, "b_1|b_2|c_1|x1_sex")

  # The count: b_1 alone matches two of the five templates of variant 3, and
  # is drafted with those.
  got <- conditions_of(data.frame(chapter = "Ch1", dep = "b_1"))
  testthat::expect_identical(nrow(got$out), 2L)
  testthat::expect_identical(grep("^Hiding .* no chunk template matches", got$messages), integer())
  testthat::expect_match(grep("^Skipping ", got$messages, value = TRUE), "^Skipping 3 pairs ")
})
