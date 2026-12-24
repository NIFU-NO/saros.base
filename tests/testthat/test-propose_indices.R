# Indices: the average of the items of an instrument in one figure.
# propose_indices() finds the sets, refine_chapter_overview(indices = ) and
# the templates of variant 6 and 7 make the figures.

likert <- c("Disagree", "Neither", "Agree")
# An instrument with one item in the opposite direction, and sets that cannot
# be averaged
index_data <- function(n = 200) {
  withr::local_seed(1)
  trait <- stats::rnorm(n)
  item <- function(sign = 1) {
    cut(sign * trait + stats::rnorm(n, sd = .6), c(-Inf, -.5, .5, Inf), likert)
  }
  data <- data.frame(
    se_1 = item(), se_2 = item(), se_3 = item(-1), se_4 = item(),
    ok_1 = item(), ok_2 = item(),
    yn_1 = factor(rep(c("No", "Yes"), n / 2)), yn_2 = factor(rep(c("No", "Yes"), each = n / 2)),
    mx_1 = item(), mx_2 = factor(rep(letters[1:4], n / 4)),
    one = item(), txt_1 = "a", txt_2 = "b",
    num_1 = as.numeric(seq_len(n)), num_2 = seq_len(n) * 2,
    region = factor(rep(LETTERS[1:5], n / 5))
  )
  labels <- c(
    paste("Self-efficacy items -", 1:4), paste("Okay items -", 1:2),
    paste("Do you have -", 1:2), paste("Mixed -", 1:2), "Single",
    paste("Text -", 1:2), paste("Hours -", 1:2), "Region"
  )
  for (i in seq_along(data)) attr(data[[i]], "label") <- labels[i]
  # As read from SPSS, Stata or Excel
  tibble::as_tibble(data)
}
refine <- function(dep, indep = NA_character_, variant = 6, data = index_data(), ...) {
  suppressMessages(saros.base::refine_chapter_overview(
    chapter_overview = data.frame(chapter = "Ch1", dep = dep, indep = indep),
    data = data,
    chunk_templates = saros.base::get_chunk_template_defaults(variant),
    progress = FALSE,
    ...
  ))
}
items_of <- function(structure) {
  structure <- dplyr::ungroup(structure)
  as.character(structure$.variable_name_dep)[!is.na(structure$.template)]
}

testthat::test_that("propose_indices() says which sets can be averaged, and why not", {
  out <- saros.base::propose_indices(index_data())
  testthat::expect_identical(out$variable, names(index_data()))
  reason <- stats::setNames(out$reason, out$variable)
  testthat::expect_identical(reason[["se_1"]], NA_character_)
  testthat::expect_identical(reason[["num_1"]], NA_character_)
  testthat::expect_identical(reason[["yn_1"]], "fewer than three categories")
  testthat::expect_identical(reason[["mx_1"]], "different scales")
  testthat::expect_identical(reason[["one"]], "a single question")
  testthat::expect_identical(reason[["txt_1"]], "neither factors nor numbers")
  testthat::expect_identical(out$use, is.na(out$reason))
  testthat::expect_false(any(out$reverse))
  testthat::expect_identical(out$index[1:4], rep("Self-efficacy items", 4))
})

testthat::test_that("item_rest and alpha show an item in the opposite direction", {
  data <- index_data()
  out <- saros.base::propose_indices(data)
  testthat::expect_lt(out$item_rest[out$variable == "se_3"], -0.2)
  testthat::expect_true(all(out$item_rest[out$variable %in% c("se_1", "se_2", "se_4", "ok_1", "ok_2")] > 0))

  # Turned around, the set is consistent. The alpha is that of its definition.
  data$se_3 <- factor(data$se_3, rev(likert), likert)
  attr(data$se_3, "label") <- "Self-efficacy items - 3"
  out <- saros.base::propose_indices(data)
  x <- vapply(data[1:4], as.numeric, numeric(nrow(data)))
  covariances <- stats::cov(x)
  testthat::expect_equal(
    out$alpha[1],
    round(4 / 3 * (1 - sum(diag(covariances)) / sum(covariances)), 2)
  )
  testthat::expect_gt(out$alpha[1], 0.7)
  testthat::expect_true(all(out$item_rest[1:4] > 0))
})

testthat::test_that("categories that are no answers do not count as a category", {
  data <- index_data()[c("yn_1", "yn_2")]
  data[] <- lapply(data, function(x) {
    out <- factor(x, c("No", "Yes", "Don't know"))
    attr(out, "label") <- attr(x, "label")
    out
  })
  testthat::expect_true(all(saros.base::propose_indices(data)$use))
  testthat::expect_false(any(
    saros.base::propose_indices(data, categories_treated_as_na = "Don't know")$use
  ))
  # The setting of saros
  withr::local_options(saros = list(makeme_defaults = list(categories_treated_as_na = "Don't know")))
  testthat::expect_false(any(saros.base::propose_indices(data)$use))
})

testthat::test_that("without a table, each set that can be averaged gets one index", {
  testthat::expect_warning(
    out <- refine("se_1:region", "region"),
    "1 question goes against.*se_3"
  )
  testthat::expect_setequal(
    items_of(out),
    c(paste0("se_", 1:4), paste0("ok_", 1:2), paste0("num_", 1:2))
  )
  # One figure for each set, alone and by region: with five regions and a
  # limit of three, the other templates give a figure for each question
  testthat::expect_identical(dplyr::n_groups(out), 6L)
  drafted <- withr::local_tempdir()
  suppressMessages(saros.base::draft_report(chapter_structure = out, data = index_data(), path = drafted))
  chapter <- readLines(fs::path(drafted, "1_Ch1.qmd"))
  testthat::expect_identical(sum(grepl("saros::add_index(", chapter, fixed = TRUE)), 6L)
  testthat::expect_identical(sum(grepl("dep = c(se_1,se_2,se_3,se_4)", chapter, fixed = TRUE)), 2L)
  testthat::expect_no_warning(refine("ok_1:ok_2"))
})

testthat::test_that("an index keeps its questions when single results are not significant", {
  out <- refine("ok_1:ok_2", "region", hide_bi_entry_if_sig_above = 0.0001)
  testthat::expect_setequal(
    paste(out$.variable_name_dep, out$.variable_name_indep),
    c("ok_1 NA", "ok_2 NA", "ok_1 region", "ok_2 region")
  )
})

testthat::test_that("the other templates are as before beside an index", {
  templates <- function(variants) {
    do.call(rbind, lapply(variants, saros.base::get_chunk_template_defaults))
  }
  make <- function(variants) {
    suppressMessages(saros.base::refine_chapter_overview(
      data.frame(chapter = "Ch1", dep = "ok_1:one", indep = "region"),
      data = index_data(), chunk_templates = templates(variants), progress = FALSE,
      hide_bi_entry_if_sig_above = 0.5
    )) |>
      dplyr::ungroup() |>
      dplyr::filter(.data$.template_name != "index_plot_html") |>
      dplyr::select(".variable_name_dep", ".variable_name_indep", ".template_name", ".chunk_name", ".n_dep") |>
      dplyr::mutate(dplyr::across(tidyselect::everything(), as.character))
  }
  both <- make(c(6, 5))
  testthat::expect_gt(nrow(both), 0)
  sorted <- function(x) dplyr::arrange(as.data.frame(x), dplyr::pick(tidyselect::everything()))
  testthat::expect_identical(sorted(both), sorted(make(5)))
})

testthat::test_that("the table names the index, reverses questions and chooses the sets", {
  indices <- saros.base::propose_indices(index_data())
  indices$index[1:4] <- "Self-efficacy"
  indices$reverse[3] <- TRUE
  indices$use[indices$variable %in% c("se_4", "ok_1", "ok_2")] <- FALSE
  # Two categories are left out by the rules, but the table decides
  indices$use[indices$variable %in% c("yn_1", "yn_2")] <- TRUE
  # Reversed on purpose or not, a table is not warned about
  testthat::expect_no_warning(out <- refine("se_1:yn_2", indices = indices))
  testthat::expect_setequal(items_of(out), c("se_1", "se_2", "se_3", "yn_1", "yn_2"))

  # As stored in a spreadsheet and read back
  path <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(indices, path, row.names = FALSE, na = "")
  testthat::expect_identical(refine("se_1:yn_2", indices = utils::read.csv(path)), out)

  drafted <- withr::local_tempdir()
  suppressMessages(saros.base::draft_report(chapter_structure = out, data = index_data(), path = drafted))
  chapter <- paste(readLines(fs::path(drafted, "1_Ch1.qmd")), collapse = "\n")
  testthat::expect_match(chapter, "dep = c(se_1,se_2,se_3)", fixed = TRUE)
  testthat::expect_match(chapter, "reverse = c(se_3)", fixed = TRUE)
  testthat::expect_match(chapter, "[Self-efficacy]", fixed = TRUE)
  testthat::expect_match(chapter, "_Self-efficacy_. `{r} saros::index_note(index)`", fixed = TRUE)
  # None to reverse in the other set
  testthat::expect_match(chapter, "reverse = c()", fixed = TRUE)
  testthat::expect_match(chapter, "Check of saros for 1_Ch1", fixed = TRUE)
  testthat::expect_match(chapter, '!"add_index" %in% getNamespaceExports("saros")', fixed = TRUE)
})

testthat::test_that("a table that makes no sense stops with what is wrong", {
  table_of <- function(variable, index = "I", ...) data.frame(index = index, variable = variable, ...)
  bad <- function(indices, message, dep = "se_1:num_2") {
    testthat::expect_error(refine(dep, indices = indices), message)
  }
  bad(data.frame(variable = "se_1"), "columns.*index.*variable")
  bad(table_of(c("se_1", "zzz")), "not in.*zzz")
  bad(table_of(c("se_1", "se_1")), "more than one row.*se_1")
  bad(table_of(c("se_1", "se_2"), c("A", "B")), "2 indices")
  bad(table_of(c("se_1", "se_2", "ok_1", "ok_2")), "more than one section")
  bad(table_of(c("mx_1", "mx_2")), "cannot be averaged: different scales")
  bad(table_of(c("num_1", "num_2"), reverse = TRUE), "Numbers cannot be reversed")
  bad(table_of(c("se_1", "se_2"), use = "maybe"), "TRUE.*FALSE")
  testthat::expect_warning(
    refine("ok_1:ok_2", variant = 5, indices = table_of(c("ok_1", "ok_2"))),
    "not used"
  )
})

testthat::test_that("a report without any set to average says so", {
  testthat::expect_warning(out <- refine("yn_1:one"), "nothing|No chapter has anything")
  testthat::expect_identical(nrow(out), 0L)
})

testthat::test_that("the log says which indices were made, and which sets were left out", {
  log <- withr::local_tempfile(fileext = ".txt")
  suppressWarnings(refine("se_1:yn_2", log_file = log))
  lines <- readLines(log)
  testthat::expect_true(all(c("Indices made:", "Self-efficacy items", "Okay items", "se_3") %in% lines))
  testthat::expect_true("Do you have (fewer than three categories)" %in% lines)
})
