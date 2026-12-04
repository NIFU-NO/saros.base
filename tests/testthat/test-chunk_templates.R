# Regression tests for GH #214.
#
# The templates carried the element '#\newpage' (a single literal backslash).
# Templates are written verbatim into the generated .qmd, so when R later parsed
# that single-quoted string, `\n` was consumed as a newline escape and the
# remainder survived as visible body text -- a stray `ewpage` above every
# tabset, on every page.
#
# Note that a literal backslash in a template is not wrong by itself: the same
# templates legitimately emit `cat(sep = '\n')`, where the generated code is
# meant to re-parse `\n` into a newline. That is precisely why this bug was easy
# to introduce and invisible on inspection. What distinguishes the defect is an
# escape sequence with *more word characters glued to it* -- `\newpage` is
# `\n` + "ewpage", so the author plainly meant a literal `\newpage` directive.

# `chunk_template_variants()` comes from helper-chunk_templates.R, shared with
# test-qmd_snapshots.R.

# A literal backslash, an escape letter, then further alphanumerics.
unintended_escape_pattern <- "\\\\[[:alpha:]][[:alnum:]]"

################################################################################
testthat::test_that("the escape detector recognises the reported defect", {
  # Guards the guard: '#\newpage' must trip it, `sep = '\n'` must not.
  testthat::expect_true(grepl(unintended_escape_pattern, "'#\\newpage',"))
  testthat::expect_false(grepl(unintended_escape_pattern, "cat(sep = '\\n')"))
  testthat::expect_false(grepl(unintended_escape_pattern, "opts.label=\\'fig\\'"))
})

testthat::test_that("no chunk template contains an unintended backslash escape", {
  variants <- chunk_template_variants()
  testthat::expect_gt(length(variants), 0)

  for (variant in variants) {
    templates <- saros.base::get_chunk_template_defaults(variant)

    for (i in seq_len(nrow(templates))) {
      offenders <- regmatches(
        templates$.template[i],
        gregexpr(unintended_escape_pattern, templates$.template[i])
      )[[1]]

      testthat::expect_equal(
        offenders,
        character(0),
        info = paste0(
          "variant ", variant, ", template '", templates$.template_name[i], "'"
        )
      )
    }
  }
})

testthat::test_that("no chunk template still contains newpage", {
  # Narrow guard for the exact reported symptom, across every variant --
  # variants 2 and 4 were both affected.
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    testthat::expect_false(
      any(grepl("newpage", templates$.template, fixed = TRUE)),
      info = paste("variant", variant)
    )
  }
})

################################################################################
# Regression tests for GH #246.
#
# Variant 1's univariate `int_table_html` and variant 5's univariate
# `int_plot_html` each ended with a bare `:::` but never opened a div. Both
# read as a bivariate sibling copied with the opening fence dropped -- the
# caption line survived, only the opener was missing -- so the closing fence
# reached generated .qmd unmatched.
#
# The scan lives here rather than with the snapshots because a snapshot only
# sees the templates a given fixture happens to instantiate, and neither of
# these two is reachable without a numeric `dep`. The store is scanned whole.
#
# `fence_balance()` and the two patterns come from helper-fences.R, shared with
# the emitted-.qmd assertion in test-qmd_snapshots.R.

testthat::test_that("the fence detector distinguishes opening from closing fences", {
  # Guards the guard, as the escape detector above does.
  balanced <- fence_balance(c("::: {#fig-x}", "body", ":::"))
  testthat::expect_equal(balanced$opens, 1)
  testthat::expect_equal(balanced$closes, 1)
  testthat::expect_equal(balanced$min_depth, 0)

  # A bare word class opens a div too, and four colons are still a fence.
  testthat::expect_equal(fence_balance(":::: panel-tabset")$opens, 1)

  # Trailing whitespace is what draft_report() actually emits on both fences.
  testthat::expect_equal(fence_balance("::: ")$closes, 1)
  testthat::expect_equal(fence_balance("::: {#tbl-x} ")$opens, 1)

  # The reported defect: a close with no open.
  reported <- fence_balance(c("```{r}", "x", "```", "", ":::"))
  testthat::expect_equal(reported$opens, 0)
  testthat::expect_equal(reported$closes, 1)
  testthat::expect_lt(reported$min_depth, 0)

  # The dangerous direction: an open with no close.
  testthat::expect_equal(fence_balance(c("::: {#fig-x}", "body"))$final_depth, 1)

  # Balanced counts in the wrong order must still be caught.
  inverted <- fence_balance(c(":::", "body", "::: {#fig-x}"))
  testthat::expect_equal(inverted$opens, inverted$closes)
  testthat::expect_lt(inverted$min_depth, 0)

  # A `:::` inside an R string literal is not a fence: variants 2 and 4 build
  # child documents from quoted vectors of markdown lines.
  testthat::expect_equal(fence_balance("      '::: {{#fig-x}}',")$opens, 0)
})

testthat::test_that("every chunk template has balanced div fences", {
  variants <- chunk_template_variants()
  testthat::expect_gt(length(variants), 0)

  for (variant in variants) {
    templates <- saros.base::get_chunk_template_defaults(variant)

    for (i in seq_len(nrow(templates))) {
      balance <- fence_balance(templates$.template[i])
      label <- paste0(
        "variant ", variant, ", template '", templates$.template_name[i],
        "', indep = ",
        ifelse(
          is.na(templates$.template_variable_type_indep[i]),
          "NA", templates$.template_variable_type_indep[i]
        )
      )

      testthat::expect_equal(balance$opens, balance$closes, info = label)
      # Counts alone would accept a close that precedes its open.
      testthat::expect_true(balance$min_depth >= 0, info = label)
    }
  }
})

################################################################################
# Regression tests for GH #296.
#
# `saros::makeme()` returns the table or plot itself when it is asked for one
# crowd, and a list with one element per crowd when it is asked for several.
# Variant 4's `chr_table` asked for the target group alone and then looped over
# the result as variant 4's `cat_table_html` loops over its two crowds. The
# loop ran over the column names of a data frame and `gt::gt()` was handed a
# character vector, which stops the chapter under Quarto.
#
# The scan runs wherever the suite runs. That the chapter renders is tested in
# test-generated_qmd_renders.R, which needs Quarto and saros.

# Which template an expectation is about, for its failure message.
template_label <- function(templates, i, variant) {
  paste0(
    "variant ", variant, ", template '", templates$.template_name[i],
    "', indep = ",
    ifelse(
      is.na(templates$.template_variable_type_indep[i]),
      "NA", templates$.template_variable_type_indep[i]
    )
  )
}

# The text of a call, from the opening bracket at `open` to its closing one.
call_text <- function(template, open) {
  chars <- strsplit(substring(template, open), "", fixed = TRUE)[[1]]
  close <- which(cumsum((chars == "(") - (chars == ")")) == 0L)[1]
  if (is.na(close)) stop("A makeme() call in a template does not close.")
  paste(chars[seq_len(close)], collapse = "")
}

# One row per `makeme()` call that names a crowd: the object the result is
# assigned to, whether the call can return a list of crowds, and which of the
# two ways the template then uses the object. Calls without `crowd` are those
# of variants 1 and 5, which describe the whole data set.
crowd_calls <- function(template) {
  rows <- list()
  starts <- gregexpr("makeme(", template, fixed = TRUE)[[1]]
  for (start in starts[starts > 0L]) {
    call <- call_text(template, start + nchar("makeme"))
    crowd <- regmatches(call, regexpr("crowd\\s*=\\s*(c\\([^)]*\\)|['\"][^'\"]*['\"])", call))
    if (length(crowd) == 0L) next

    before <- substring(template, 1L, start - 1L)
    object <- regmatches(
      before,
      regexpr("[A-Za-z_.{}]+(?=\\s*<-\\s*(saros::)?$)", before, perl = TRUE)
    )
    if (length(object) == 0L) object <- NA_character_
    uses <- function(...) grepl(paste0(...), template, fixed = TRUE)

    rows[[length(rows) + 1L]] <- data.frame(
      object = object,
      returns_list =
        lengths(regmatches(crowd, gregexpr("['\"][^'\"]+['\"]", crowd))) > 1L ||
          grepl("simplify_output\\s*=\\s*FALSE", call),
      used_as_list =
        uses("names(", object, ")") || uses(object, "[[") ||
          uses("crowd_plots_as_tabset(", object),
      used_as_one =
        uses("gt::gt(", object, ")") || uses("girafe(ggobj = ", object, ")")
    )
  }
  if (length(rows) == 0L) {
    return(data.frame(
      object = character(), returns_list = logical(),
      used_as_list = logical(), used_as_one = logical()
    ))
  }
  do.call(rbind, rows)
}

testthat::test_that("the crowd-call reader sees the reported template", {
  # Guards the guard, with the call and the loop from the issue, the two
  # repairs the issue names, and the forms the other templates use.
  makeme_call <- function(crowd, more = "") {
    paste0(
      "tbls <- \n\tsaros::makeme(data = data_x, \n\tdep = c(y), \n\t",
      "type = 'chr_table_html', \n\tcrowd=", crowd, more,
      ",\n\tmesos_group = params$mesos_group)\n"
    )
  }
  loop <- "lapply(names(tbls), function(.x) {{\n  'gt::gt(tbls[[.x]])',\n}})"
  one_table <- "gt::gt(tbls)"

  reported <- crowd_calls(paste0(makeme_call("c('target')"), loop))
  testthat::expect_identical(nrow(reported), 1L)
  testthat::expect_identical(reported$object, "tbls")
  testthat::expect_false(reported$returns_list)
  testthat::expect_true(reported$used_as_list)
  testthat::expect_false(reported$used_as_one)

  as_one_table <- crowd_calls(paste0(makeme_call("c('target')"), one_table))
  testthat::expect_false(as_one_table$returns_list)
  testthat::expect_false(as_one_table$used_as_list)
  testthat::expect_true(as_one_table$used_as_one)

  kept_as_list <- crowd_calls(paste0(
    makeme_call("c('target')", ",\n\tsimplify_output = FALSE"), loop
  ))
  testthat::expect_true(kept_as_list$returns_list)

  # Variant 3 names its one crowd without `c()`.
  testthat::expect_false(crowd_calls(paste0(makeme_call("'target'"), one_table))$returns_list)
  testthat::expect_true(crowd_calls(paste0(makeme_call("c('target', 'others')"), loop))$returns_list)

  no_crowd <- "x <- \n\tsaros::makeme(data = data_x, \n\tdep = c(y), \n\ttype = 'chr_table_html')\ngt::gt(x)"
  testthat::expect_identical(nrow(crowd_calls(no_crowd)), 0L)
})

testthat::test_that("a template loops over the crowds of a makeme() result exactly when it is a list", {
  lists <- 0L
  single_objects <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      template <- templates$.template[i]
      calls <- crowd_calls(template)
      label <- template_label(templates, i, variant)

      # Anti-vacuity: a `crowd` argument the reader does not turn into a row,
      # or a result it cannot follow, would pass without being looked at.
      testthat::expect_identical(
        nrow(calls), sum(gregexpr("crowd\\s*=", template)[[1]] > 0L),
        info = label
      )
      testthat::expect_false(anyNA(calls$object), info = label)

      for (j in seq_len(nrow(calls))) {
        testthat::expect_true(
          xor(calls$used_as_list[j], calls$used_as_one[j]),
          info = label
        )
        testthat::expect_identical(
          calls$used_as_list[j], calls$returns_list[j],
          info = label
        )
      }
      lists <- lists + sum(calls$returns_list)
      single_objects <- single_objects + sum(!calls$returns_list)
    }
  }
  # Both kinds are in the store, so neither side of the comparison is idle.
  testthat::expect_gt(lists, 0L)
  testthat::expect_gt(single_objects, 0L)
})
