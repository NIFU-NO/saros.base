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
# Regression tests for GH #281.
#
# Variant 1's and variant 5's univariate `cat_table_html` built `nrange` as
# `stri_c('N = ', saros::n_range(...))` and then wrote a literal `N=` in front
# of the inline expression that prints it, so each such caption read
# "N=N = 50". Their bivariate siblings, and every other template that carries
# the label in code, write the inline expression bare.
#
# A scan of the store, as for #214 and #246 above. What a caption finally says
# is known only once `saros` has run, and `saros` is not a dependency of this
# package, so nothing here can evaluate the chunk. The scan asks the narrower
# question that settles it: is the N label written in *both* places a caption
# can get it from -- the code that builds the value, and the text in front of
# it? Either place alone is a legitimate design; only the pair is the defect.

# A literal N label directly in front of an inline R expression, in the three
# spellings an inline expression takes in the store: `r x` inside child text,
# `{{r}} x` in a template body, and `{r} x` once glue has rendered that.
literal_n_label_pattern <- "N\\s*=\\s*`(?:r|[{][{]r[}][}]|[{]r[}])\\s"
# The label assembled in code instead: 'N = ' as a string constant, with or
# without the backslashes its quotes carry inside knit_child() text.
coded_n_label_pattern <- "\\\\?'N\\s*=\\s*\\\\?'"

n_label_is_doubled <- function(template) {
  grepl(literal_n_label_pattern, template, perl = TRUE) &&
    grepl(coded_n_label_pattern, template, perl = TRUE)
}

testthat::test_that("the N-label detectors recognise the reported defect", {
  # Guards the guard. The first string is the reported caption line.
  testthat::expect_true(grepl(literal_n_label_pattern, "_Gender_. N=`{{r}} x`.", perl = TRUE))
  testthat::expect_true(grepl(literal_n_label_pattern, "_Gender_. N=`{r} x`.", perl = TRUE))
  testthat::expect_true(grepl(literal_n_label_pattern, "'N = `r x`',", perl = TRUE))
  # The repaired line, and a caption with no inline expression at all.
  testthat::expect_false(grepl(literal_n_label_pattern, "_Gender_. `{{r}} x`.", perl = TRUE))
  testthat::expect_false(grepl(literal_n_label_pattern, "_Gender_. N=50.", perl = TRUE))

  # Both spellings of the coded label: in a template body, and escaped inside
  # the quoted child text of variants 2 and 4.
  testthat::expect_true(grepl(
    coded_n_label_pattern,
    "nrange <- stringi::stri_c('N = ', saros::n_range2(plot))",
    perl = TRUE
  ))
  testthat::expect_true(grepl(
    coded_n_label_pattern,
    "'nrange <- stringi::stri_c(\\'N = \\', saros::n_range2(plots[[.x]]))',",
    perl = TRUE
  ))
  # Variant 3 left the label out of two of its templates altogether (#305,
  # tested further down).
  testthat::expect_false(grepl(
    coded_n_label_pattern,
    "nrange <- saros::n_range(data = data_x, dep = c(a_1))",
    perl = TRUE
  ))

  # The pair is the defect; each half alone is not.
  reported <- "nrange <- stringi::stri_c('N = ', 50)\n_Gender_. N=`{{r}} x`."
  testthat::expect_true(n_label_is_doubled(reported))
  testthat::expect_false(n_label_is_doubled("nrange <- stringi::stri_c('N = ', 50)\n_Gender_. `{{r}} x`."))
  testthat::expect_false(n_label_is_doubled("nrange <- 50\n_Gender_. N=`{{r}} x`."))
})

testthat::test_that("no chunk template labels N twice in one caption", {
  variants <- chunk_template_variants()
  testthat::expect_gt(length(variants), 0)

  for (variant in variants) {
    templates <- saros.base::get_chunk_template_defaults(variant)

    for (i in seq_len(nrow(templates))) {
      testthat::expect_false(
        n_label_is_doubled(templates$.template[i]),
        info = paste0(
          "variant ", variant, ", template '", templates$.template_name[i],
          "', indep = ",
          ifelse(
            is.na(templates$.template_variable_type_indep[i]),
            "NA", templates$.template_variable_type_indep[i]
          )
        )
      )
    }
  }
})

testthat::test_that("the N-label scan has coded labels to look at", {
  # Anti-vacuity. Once the defect is fixed no template has a literal label in
  # front of an inline expression, so the scan above would pass just the same
  # if the *coded* detector had stopped matching anything. It must keep finding
  # the templates that build the label in code: the two that were broken, and
  # enough others that a pattern narrowed to one spelling would fall short.
  coded <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    coded <- coded + sum(grepl(coded_n_label_pattern, templates$.template, perl = TRUE))
  }
  testthat::expect_gt(coded, 10L)

  for (variant in c(1L, 5L)) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    was_broken <- templates$.template[
      templates$.template_name == "cat_table_html" &
        is.na(templates$.template_variable_type_indep)
    ]
    testthat::expect_length(was_broken, 1L)
    testthat::expect_true(
      grepl(coded_n_label_pattern, was_broken, perl = TRUE),
      info = paste("variant", variant)
    )
  }
})

################################################################################
# Regression tests for GH #291.
#
# A template with an independent variable ends its caption with "by" and the
# label of that variable. Two `cat_table_html` templates did not. Variant 3
# repeated the dependent variable, "X by X". Variant 2 left the independent one
# out, so the table by gender had the caption of the table without it. Both
# read as a sibling with one placeholder mistyped or dropped: variant 4's table
# is variant 2's with the placeholder in place.
#
# The store is scanned whole, as above, because only a fixture with an
# independent variable reaches these templates at all.

# The caption of a template: the line of emphasised text that opens with the
# label of the dependent variable, or the name of the index made of several.
caption_lines <- function(template) {
  lines <- strsplit(template, "\n", fixed = TRUE)[[1]]
  grep("^_[{][.](variable_label_prefix_dep|index_label)[}]_", lines, value = TRUE)
}

# "by _<independent label>_", whatever the placeholder does to the label.
names_indep_pattern <- " by _[{][^}]*[.]variable_label_prefix_indep[^}]*[}]_"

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

testthat::test_that("the caption reader sees the two reported captions", {
  # Guards the guard, with the two lines from the issue and their repair.
  repeated_dep <- "_{.variable_label_prefix_dep}_ by _{.variable_label_prefix_dep}_."
  no_indep <- "_{.variable_label_prefix_dep}_."
  repaired <- "_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_."

  testthat::expect_identical(caption_lines(paste0("```\ncode\n```\n\n", repaired, "\n")), repaired)
  testthat::expect_false(grepl(names_indep_pattern, repeated_dep))
  testthat::expect_false(grepl(names_indep_pattern, no_indep))
  testthat::expect_true(grepl(names_indep_pattern, repaired))
})

testthat::test_that("every chunk template has exactly one caption", {
  # Anti-vacuity for the two tests below: a template whose caption the reader
  # does not find would pass them without being looked at.
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      # `expect_length()` takes no `info`, so the count is compared instead and
      # a failure says which template it was.
      testthat::expect_identical(
        length(caption_lines(templates$.template[i])), 1L,
        info = template_label(templates, i, variant)
      )
    }
  }
})

testthat::test_that("a caption names the independent variable when there is one, and only then", {
  bivariate <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      caption <- caption_lines(templates$.template[i])
      has_indep <- !is.na(templates$.template_variable_type_indep[i])
      bivariate <- bivariate + has_indep

      testthat::expect_identical(
        any(grepl(names_indep_pattern, caption)), has_indep,
        info = template_label(templates, i, variant)
      )
      # The placeholder of the dependent variable once: "X by X" has it twice.
      testthat::expect_identical(
        lengths(regmatches(caption, gregexpr("[.](variable_label_prefix_dep|index_label)", caption))),
        1L,
        info = template_label(templates, i, variant)
      )
    }
  }
  # Both kinds are present, so neither branch of the first expectation is idle.
  testthat::expect_gt(bivariate, 10L)
})

testthat::test_that("every caption ends its sentence", {
  # Variant 3's `cat_table_html` without an independent variable was the one
  # caption with no full stop.
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      testthat::expect_match(
        # The sentence of `saros::index_note()` has its own full stop
        caption_lines(templates$.template[i]), "([.]|index_note\\(index\\)`)\\s*$",
        info = template_label(templates, i, variant)
      )
    }
  }
})

################################################################################
# Regression tests for GH #296 and GH #295.
#
# `saros::makeme()` returns the table or plot itself when it is asked for one
# crowd, and a list with one element per crowd when it is asked for several.
# Variant 4's `chr_table` asked for the target group alone and then looped over
# the result as variant 4's `cat_table_html` loops over its two crowds. The
# loop ran over the column names of a data frame and `gt::gt()` was handed a
# character vector, which stops the chapter under Quarto (#296).
#
# A call for several crowds does not always return a list either. `makeme()`
# leaves out a crowd that its `hide_for_crowd_if_*` rules hide, and when one
# crowd is left it returns that crowd's table or plot itself. Only
# `simplify_output = FALSE` makes the list certain. The templates of variants
# 2 and 4 asked for both crowds without it, so a group whose report hid one
# crowd met the same loop over column names, a stop in
# `saros::crowd_plots_as_tabset()`, or a figure that was silently left out
# (#295).
#
# The scan runs wherever the suite runs. That the chapter renders is tested in
# test-generated_qmd_renders.R, which needs Quarto and saros.

# The text of a call, from the opening bracket at `open` to its closing one.
call_text <- function(template, open) {
  chars <- strsplit(substring(template, open), "", fixed = TRUE)[[1]]
  close <- which(cumsum((chars == "(") - (chars == ")")) == 0L)[1]
  if (is.na(close)) stop("A makeme() call in a template does not close.")
  paste(chars[seq_len(close)], collapse = "")
}

# How many `n_range()` calls in `template` name a crowd. They do since #280,
# and are tested further down. `n_range2(` does not contain `n_range(`.
crowd_args_to_n_range <- function(template) {
  starts <- gregexpr("n_range(", template, fixed = TRUE)[[1]]
  sum(vapply(
    starts[starts > 0L],
    function(start) grepl("crowd\\s*=", call_text(template, start + nchar("n_range"))),
    logical(1)
  ))
}

# One row per `makeme()` call that names a crowd: the object the result is
# assigned to, whether the call asks for several crowds, whether it keeps the
# result a list whatever the data hold, and which of the two ways the template
# then uses the object. Calls without `crowd` are those of variants 1 and 5,
# which describe the whole data set.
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
      several_crowds =
        lengths(regmatches(crowd, gregexpr("['\"][^'\"]+['\"]", crowd))) > 1L,
      kept_as_list = grepl("simplify_output\\s*=\\s*FALSE", call),
      used_as_list =
        uses("names(", object, ")") || uses(object, "[[") ||
          uses("crowd_plots_as_tabset(", object),
      used_as_one =
        uses("gt::gt(", object, ")") || uses("girafe(ggobj = ", object, ")")
    )
  }
  if (length(rows) == 0L) {
    return(data.frame(
      object = character(), several_crowds = logical(),
      kept_as_list = logical(),
      used_as_list = logical(), used_as_one = logical()
    ))
  }
  do.call(rbind, rows)
}

testthat::test_that("the crowd-call reader sees the reported templates", {
  # Guards the guard, with the call and the loop from #296, the two repairs
  # that issue names, the forms the other templates use, and the call for
  # both crowds from #295 with and without its repair.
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
  testthat::expect_false(reported$several_crowds)
  testthat::expect_false(reported$kept_as_list)
  testthat::expect_true(reported$used_as_list)
  testthat::expect_false(reported$used_as_one)

  as_one_table <- crowd_calls(paste0(makeme_call("c('target')"), one_table))
  testthat::expect_false(as_one_table$several_crowds)
  testthat::expect_false(as_one_table$kept_as_list)
  testthat::expect_false(as_one_table$used_as_list)
  testthat::expect_true(as_one_table$used_as_one)

  kept_as_list <- crowd_calls(paste0(
    makeme_call("c('target')", ",\n\tsimplify_output = FALSE"), loop
  ))
  testthat::expect_false(kept_as_list$several_crowds)
  testthat::expect_true(kept_as_list$kept_as_list)

  # Variant 3 names its one crowd without `c()`.
  testthat::expect_false(crowd_calls(paste0(makeme_call("'target'"), one_table))$several_crowds)

  # #295: both crowds, looped over, and nothing that keeps the result a list.
  both <- crowd_calls(paste0(makeme_call("c('target', 'others')"), loop))
  testthat::expect_true(both$several_crowds)
  testthat::expect_false(both$kept_as_list)
  testthat::expect_true(both$used_as_list)

  # Its repair, in the spacing the templates use.
  both_kept <- crowd_calls(paste0(
    makeme_call("c('target', 'others')", ", \n\t\tsimplify_output = FALSE"), loop
  ))
  testthat::expect_true(both_kept$several_crowds)
  testthat::expect_true(both_kept$kept_as_list)

  no_crowd <- "x <- \n\tsaros::makeme(data = data_x, \n\tdep = c(y), \n\ttype = 'chr_table_html')\ngt::gt(x)"
  testthat::expect_identical(nrow(crowd_calls(no_crowd)), 0L)
})

testthat::test_that("a template loops over the crowds of a makeme() result exactly when it is a list", {
  # A list is certain only with `simplify_output = FALSE` (#295). Asking for
  # several crowds is not enough: a crowd with nothing to show is left out,
  # and a single crowd that is left comes back on its own.
  lists <- 0L
  single_objects <- 0L
  several_crowds <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      template <- templates$.template[i]
      calls <- crowd_calls(template)
      label <- template_label(templates, i, variant)

      # Anti-vacuity: a `crowd` argument the reader does not turn into a row,
      # or a result it cannot follow, would pass without being looked at.
      # Every `crowd` in the template is one of a `makeme()` call or one of an
      # `n_range()` call.
      testthat::expect_identical(
        nrow(calls) + crowd_args_to_n_range(template),
        sum(gregexpr("crowd\\s*=", template)[[1]] > 0L),
        info = label
      )
      testthat::expect_false(anyNA(calls$object), info = label)

      for (j in seq_len(nrow(calls))) {
        testthat::expect_true(
          xor(calls$used_as_list[j], calls$used_as_one[j]),
          info = label
        )
        testthat::expect_identical(
          calls$used_as_list[j], calls$kept_as_list[j],
          info = label
        )
        # A call for several crowds is never one that may return one object.
        testthat::expect_true(
          calls$kept_as_list[j] || !calls$several_crowds[j],
          info = label
        )
      }
      lists <- lists + sum(calls$kept_as_list)
      single_objects <- single_objects + sum(!calls$kept_as_list)
      several_crowds <- several_crowds + sum(calls$several_crowds)
    }
  }
  # Both kinds are in the store, so neither side of the comparison is idle,
  # and so are the calls for several crowds that #295 is about.
  testthat::expect_gt(lists, 0L)
  testthat::expect_gt(single_objects, 0L)
  testthat::expect_gt(several_crowds, 0L)
})

################################################################################
# Regression tests for GH #295.
#
# A crowd hidden by `hide_for_crowd_if_valid_n_below` comes back from
# `saros::makeme()` as an empty data frame and not as a plot. Variant 3 asks
# for one crowd at a time and handed the result to `saros::n_range2()`, which
# takes nothing but a plot, so the chapter of a target group below the
# threshold stopped under Quarto.
#
# What `makeme()` returns can only be seen by running saros, which CI does not
# have. The test that renders such a chapter is in
# test-generated_qmd_renders.R. The scan here pins the mechanism wherever the
# suite runs: a line that needs the plot of one crowd stands inside a check
# that there is a plot.

# For each line of `template` that contains `needle`: is it inside an open
# `if (inherits(<object>, 'ggplot')) {{` block? The block is closed by a line
# that holds `}}` and nothing else.
inside_plot_check <- function(template, object, needle) {
  lines <- strsplit(template, "\n", fixed = TRUE)[[1]]
  opens <- which(grepl(
    paste0("if (inherits(", object, ", 'ggplot')) {{"), lines,
    fixed = TRUE
  ))
  closes <- which(trimws(lines) == "}}")
  vapply(
    which(grepl(needle, lines, fixed = TRUE)),
    function(at) {
      open <- opens[opens < at]
      length(open) > 0L && !any(closes > max(open) & closes < at)
    },
    logical(1)
  )
}

testthat::test_that("the plot-check reader sees the reported block", {
  # Guards the guard, with the block from the issue, its repair, and a check
  # that is closed before the plot is used.
  reported <- paste(
    "plot <- saros::makeme(crowd='target')",
    "nrange <- stringi::stri_c('N = ', saros::n_range2(plot))",
    "saros::girafe(ggobj = plot)",
    sep = "\n"
  )
  repaired <- paste(
    "plot <- saros::makeme(crowd='target')",
    "x <- ''",
    "if (inherits(plot, 'ggplot')) {{",
    "  nrange <- stringi::stri_c('N = ', saros::n_range2(plot))",
    "  saros::girafe(ggobj = plot)",
    "}}",
    sep = "\n"
  )
  closed_too_early <- paste(
    "if (inherits(plot, 'ggplot')) {{",
    "  nrange <- stringi::stri_c('N = ', saros::n_range2(plot))",
    "}}",
    "saros::girafe(ggobj = plot)",
    sep = "\n"
  )
  draw <- "girafe(ggobj = plot)"
  count <- "n_range2(plot)"

  testthat::expect_identical(inside_plot_check(reported, "plot", draw), FALSE)
  testthat::expect_identical(inside_plot_check(reported, "plot", count), FALSE)
  testthat::expect_identical(inside_plot_check(repaired, "plot", draw), TRUE)
  testthat::expect_identical(inside_plot_check(repaired, "plot", count), TRUE)
  testthat::expect_identical(inside_plot_check(closed_too_early, "plot", draw), FALSE)
  testthat::expect_identical(inside_plot_check(closed_too_early, "plot", count), TRUE)
  # A check on another object does not count.
  testthat::expect_identical(inside_plot_check(repaired, "plots", draw), FALSE)
})

testthat::test_that("a template checks that it got a plot before it uses the plot of one crowd", {
  checked <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      template <- templates$.template[i]
      calls <- crowd_calls(template)
      label <- template_label(templates, i, variant)

      # The result of a call for one crowd is the plot itself, or the empty
      # data frame of a hidden crowd. A list of crowds is looped over, and a
      # hidden crowd is not in it.
      for (object in unique(calls$object[!calls$kept_as_list])) {
        for (needle in paste0(c("girafe(ggobj = ", "n_range2("), object, ")")) {
          inside <- inside_plot_check(template, object, needle)
          testthat::expect_true(all(inside), info = paste0(label, ": ", needle))
          checked <- checked + length(inside)
        }
      }
    }
  }
  # Positive control: variant 3 draws four such plots and counts N for each.
  testthat::expect_gte(checked, 8L)
})

################################################################################
# Regression tests for GH #280.
#
# The `cat_table_html` templates of the mesos variants print one table per
# crowd, with a line that gives N under each. They counted that N with
# `saros::n_range(data = , dep = )` on the whole chapter data, so the table of
# a target group of 66 and the table of the 234 others both said 300.
#
# What the line finally says is known only once saros has run. The test that
# reads it off a rendered chapter is in test-generated_qmd_renders.R. The scan
# here runs wherever the suite runs, and pins what each count is asked for:
# the crowd of the table it stands under.

# One row per `n_range()` call in `template`: the crowd it is asked to count,
# as written (NA when it names none), whether it is told which group the
# report is for, and the crowds of the `makeme()` call before it, which made
# the table the count is printed under. `n_table_crowds` is 0 when that call
# names no crowd, and `table_crowd` is the crowd when it names exactly one.
n_counts <- function(template) {
  crowd_arg <- "crowd\\s*=\\s*(c\\([^)]*\\)|[^,)]+)"
  makeme_at <- gregexpr("makeme(", template, fixed = TRUE)[[1]]
  makeme_at <- makeme_at[makeme_at > 0L]

  rows <- list()
  starts <- gregexpr("n_range(", template, fixed = TRUE)[[1]]
  for (start in starts[starts > 0L]) {
    call <- call_text(template, start + nchar("n_range"))
    crowd <- regmatches(call, regexpr(crowd_arg, call))
    crowd <- if (length(crowd) == 0L) {
      NA_character_
    } else {
      trimws(sub("^crowd\\s*=\\s*", "", crowd))
    }

    table_crowds <- character()
    before <- makeme_at[makeme_at < start]
    if (length(before) > 0L) {
      made <- call_text(template, max(before) + nchar("makeme"))
      named <- regmatches(made, regexpr(crowd_arg, made))
      if (length(named) > 0L) {
        table_crowds <- regmatches(
          named,
          gregexpr("(?<=['\"])[a-z]+(?=['\"])", named, perl = TRUE)
        )[[1]]
      }
    }

    rows[[length(rows) + 1L]] <- data.frame(
      crowd = crowd,
      of_group =
        grepl("mesos_var = params$mesos_var", call, fixed = TRUE) &&
          grepl("mesos_group = params$mesos_group", call, fixed = TRUE),
      n_table_crowds = length(table_crowds),
      table_crowd = if (length(table_crowds) == 1L) table_crowds else NA_character_
    )
  }
  if (length(rows) == 0L) {
    return(data.frame(
      crowd = character(), of_group = logical(),
      n_table_crowds = integer(), table_crowd = character()
    ))
  }
  do.call(rbind, rows)
}

testthat::test_that("the N-count reader sees the reported caption", {
  # Guards the guard, with the count from the issue, the two forms of its
  # repair, and the calls it must not confuse them with.
  table_of <- function(crowd) {
    paste0(
      "tbls <- \n\tsaros::makeme(data = data_x, \n\t\tdep = c(y), \n\t\t",
      "type='cat_table_html', \n\t\tcrowd=", crowd,
      ", \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group)\n"
    )
  }
  count_of <- function(more = "") {
    paste0("nrange <- saros::n_range(data = data_x, \n\t\tdep = c(y)", more, ")\n")
  }
  group <- ", \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group"

  reported <- n_counts(paste0(table_of("c('target', 'others')"), count_of()))
  testthat::expect_identical(nrow(reported), 1L)
  testthat::expect_true(is.na(reported$crowd))
  testthat::expect_false(reported$of_group)
  testthat::expect_identical(reported$n_table_crowds, 2L)

  one_crowd <- n_counts(paste0(
    table_of("'others'"),
    count_of(paste0(group, ", \n\t\tcrowd = 'others'"))
  ))
  testthat::expect_identical(one_crowd$crowd, "'others'")
  testthat::expect_true(one_crowd$of_group)
  testthat::expect_identical(one_crowd$n_table_crowds, 1L)
  testthat::expect_identical(one_crowd$table_crowd, "others")

  looped <- n_counts(paste0(
    table_of("c('target', 'others')"),
    count_of(paste0(group, ", \n\t\tcrowd = crowd_of[[.x]]"))
  ))
  testthat::expect_identical(looped$crowd, "crowd_of[[.x]]")
  testthat::expect_identical(looped$n_table_crowds, 2L)

  # The group alone is not the crowd.
  testthat::expect_true(is.na(n_counts(paste0(table_of("'others'"), count_of(group)))$crowd))

  # Two tables in one template: each count belongs to the table before it.
  two <- n_counts(paste0(
    table_of("'target'"), count_of(paste0(group, ", \n\t\tcrowd = 'target'")),
    table_of("'others'"), count_of(paste0(group, ", \n\t\tcrowd = 'target'"))
  ))
  testthat::expect_identical(two$table_crowd, c("target", "others"))
  testthat::expect_identical(two$crowd, c("'target'", "'target'"))

  whole <- n_counts(paste0(
    "tbl <- \n\tsaros::makeme(data = data_x, \n\tdep = c(y), \n\ttype = 'cat_table_html')\n",
    count_of()
  ))
  testthat::expect_identical(whole$n_table_crowds, 0L)
  testthat::expect_true(is.na(whole$crowd))

  # `n_range2()` reads N off a plot. It is another function.
  testthat::expect_identical(nrow(n_counts("nrange <- saros::n_range2(plot)")), 0L)
})

testthat::test_that("a caption counts N for the crowd of the table it stands under", {
  one_crowd <- 0L
  looped <- 0L
  whole <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      counts <- n_counts(templates$.template[i])
      label <- template_label(templates, i, variant)

      for (j in seq_len(nrow(counts))) {
        if (counts$n_table_crowds[j] == 0L) {
          # A report on the whole data set has no crowd to choose. Its count
          # must not start to need the `crowd` argument, which saros 1.6.2
          # does not have.
          testthat::expect_true(is.na(counts$crowd[j]), info = label)
          whole <- whole + 1L
          next
        }
        testthat::expect_true(counts$of_group[j], info = label)
        if (counts$n_table_crowds[j] == 1L) {
          testthat::expect_identical(
            counts$crowd[j], paste0("'", counts$table_crowd[j], "'"),
            info = label
          )
          one_crowd <- one_crowd + 1L
        } else {
          # One chunk prints every crowd, in a loop over `.x`. A crowd that
          # does not follow `.x` gives all of them the same N.
          testthat::expect_true(
            grepl("[[.x]]", counts$crowd[j], fixed = TRUE),
            info = label
          )
          looped <- looped + 1L
        }
      }
    }
  }
  # Positive control: all three kinds are in the store. Variant 3 has four
  # tables of one crowd, variants 2 and 4 have two loops each, and variants 1
  # and 5 have two tables each for the whole data set.
  testthat::expect_identical(one_crowd, 4L)
  testthat::expect_identical(looped, 4L)
  testthat::expect_identical(whole, 4L)
})

################################################################################

# Regression tests for GH #305.
#
# The line under a table of variant 3 began with a bare number, `66, download
# ...`, where every other line of the kind says `N = 66`. The two
# `cat_table_html` templates of variant 3 assigned the count without the label
# that all the others put in front of it in code.
#
# #281 above was the opposite fault, a label written twice, and its scan asks
# only for that. This one asks that a count has a label at all: in the code
# that makes it, or as text in front of the inline expression that prints it.

# The lines of `template` that count N for a caption.
count_lines <- function(template) {
  lines <- unlist(strsplit(template, "\n", fixed = TRUE))
  lines[grepl("n_range2?\\(", lines)]
}

testthat::test_that("the count reader sees the reported line", {
  # Guards the guard. A call is spread over several lines of a template, and
  # the count is on the first of them.
  reported <- "table <- saros::makeme(data = d, \n\t\tdep = c(y))\nnrange <- saros::n_range(data = d, \n\t\tdep = c(y), \n\t\tcrowd = 'target')\nx <- 1"
  testthat::expect_identical(count_lines(reported), "nrange <- saros::n_range(data = d, ")
  testthat::expect_false(grepl(coded_n_label_pattern, count_lines(reported), perl = TRUE))

  repaired <- "nrange <- stringi::stri_c('N = ', saros::n_range(data = d, \n\t\tdep = c(y)))"
  testthat::expect_true(grepl(coded_n_label_pattern, count_lines(repaired), perl = TRUE))
  # The count of a plot, and the escaped form inside the child text of
  # variants 2 and 4.
  testthat::expect_length(count_lines("'nrange <- stringi::stri_c(\\'N = \\', saros::n_range2(plots[[.x]]))',"), 1L)
  testthat::expect_length(count_lines("plot <- saros::makeme(data = d)\nsaros::girafe(ggobj = plot)"), 0L)
})

testthat::test_that("every count of N says what the number is", {
  n_counts_seen <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      template <- templates$.template[i]
      counts <- count_lines(template)
      n_counts_seen <- n_counts_seen + length(counts)
      # A label written as text in front of the inline expression serves the
      # same end. No template does that today; #281 sees to it that none does
      # both.
      if (grepl(literal_n_label_pattern, template, perl = TRUE)) next
      for (line in counts) {
        testthat::expect_true(
          grepl(coded_n_label_pattern, line, perl = TRUE),
          info = paste0(template_label(templates, i, variant), ": ", trimws(line))
        )
      }
    }
  }
  # Positive control: the store has twenty counts. Variant 3 has eight of
  # them, four under figures and the four under tables that lacked the label.
  testthat::expect_identical(n_counts_seen, 20L)
})

################################################################################

# Regression tests for GH #304.
#
# Variant 3 wrote the names of its tabs into the templates, as `##### Target`
# and `##### Others`. Variants 2 and 4 take them from saros, which uses the
# labels in `translations` (`crowd_target`, `crowd_others`). A project with
# labels of its own got them in variants 2 and 4 and the two English words in
# variant 3, with no setting to change them.
#
# The scan asks that a tab heading is an inline expression, and that a heading
# which reads a crowd label reads the label of the crowd shown under it. What
# the expression prints is known only once saros has run; the render test in
# test-generated_qmd_renders.R sets labels of its own and reads the headings
# off the page.

# One row for each heading line of `template`: whether it is an inline R
# expression, the crowd whose label it reads (NA when it reads none), and the
# crowd of the first `makeme()` call after it (NA when that names not exactly
# one).
tab_headings <- function(template) {
  lines <- unlist(strsplit(template, "\n", fixed = TRUE))
  at <- grep("^[[:space:]]*'?#{2,6}[[:space:]]", lines)
  if (length(at) == 0L) {
    return(data.frame(
      line = character(), computed = logical(),
      label_of = character(), shows = character()
    ))
  }
  label_of <- function(line) {
    hit <- regmatches(line, regexpr("crowd_[a-z]+", line))
    if (length(hit) == 0L) NA_character_ else sub("^crowd_", "", hit)
  }
  shows <- function(from) {
    rest <- paste(lines[seq(from + 1L, length(lines))], collapse = "\n")
    until <- regexpr("\n[[:space:]]*'?#{2,6}[[:space:]]", rest)
    if (until > 0L) rest <- substr(rest, 1L, until)
    hit <- regmatches(rest, regexpr("crowd\\s*=\\s*'[a-z]+'", rest))
    if (length(hit) == 0L) NA_character_ else sub("^crowd\\s*=\\s*'([a-z]+)'$", "\\1", hit)
  }
  data.frame(
    line = trimws(lines[at]),
    computed = grepl("^[[:space:]]*'?#{2,6}[[:space:]]+`(r|[{][{]r[}][}])[[:space:]]", lines[at]),
    label_of = vapply(lines[at], label_of, character(1), USE.NAMES = FALSE),
    shows = vapply(at, shows, character(1))
  )
}

testthat::test_that("the tab-heading reader sees the reported headings", {
  # Guards the guard, with the two headings of the issue and their repair.
  block_of <- function(crowd) {
    paste0("\n\n```{{r}}\ntable <- saros::makeme(data = d, \n\t\tcrowd='", crowd, "')\n```\n\n")
  }
  reported <- tab_headings(paste0(
    "::: {{.panel-tabset}}\n\n##### Target", block_of("target"),
    "##### Others", block_of("others"), ":::\n"
  ))
  testthat::expect_identical(reported$line, c("##### Target", "##### Others"))
  testthat::expect_identical(reported$computed, c(FALSE, FALSE))
  testthat::expect_identical(reported$shows, c("target", "others"))

  label <- function(crowd) {
    paste0("##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_", crowd, "`")
  }
  repaired <- tab_headings(paste0(
    label("target"), block_of("target"), label("others"), block_of("others")
  ))
  testthat::expect_identical(repaired$computed, c(TRUE, TRUE))
  testthat::expect_identical(repaired$label_of, c("target", "others"))
  testthat::expect_identical(repaired$shows, c("target", "others"))

  # The label of the wrong crowd is seen as such.
  crossed <- tab_headings(paste0(label("others"), block_of("target")))
  testthat::expect_false(identical(crossed$label_of, crossed$shows))

  # The heading of variants 2 and 4, inside the text handed to knit_child():
  # computed, and it reads no label, since `.x` is the label already.
  looped <- tab_headings("lapply(names(tbls), function(.x) {\n\tknitr::knit_child(text = c(\n\t\t'##### `r .x`',\n\t\t'x'))")
  testthat::expect_identical(looped$computed, TRUE)
  testthat::expect_true(is.na(looped$label_of))

  testthat::expect_identical(nrow(tab_headings("plot <- saros::makeme(data = d)")), 0L)
})

testthat::test_that("a tab is named by an expression, and by the label of the crowd it shows", {
  headings <- 0L
  read_a_label <- 0L
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      found <- tab_headings(templates$.template[i])
      label <- template_label(templates, i, variant)
      headings <- headings + nrow(found)
      for (j in seq_len(nrow(found))) {
        testthat::expect_true(found$computed[j], info = paste0(label, ": ", found$line[j]))
        if (!is.na(found$label_of[j])) {
          testthat::expect_identical(
            found$label_of[j], found$shows[j],
            info = paste0(label, ": ", found$line[j])
          )
          read_a_label <- read_a_label + 1L
        }
      }
    }
  }
  # Positive control: six headings in variant 2, eight in variant 3 and two in
  # variant 4. The eight of variant 3 read a crowd label; the others are named
  # by saros, through `.x`.
  testthat::expect_identical(headings, 16L)
  testthat::expect_identical(read_a_label, 8L)
})
