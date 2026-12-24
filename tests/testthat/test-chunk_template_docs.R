# What `?get_chunk_template_defaults` says about the default template sets
# (GH #279), checked against the sets themselves.
#
# The help page states which variants exist, which templates each has, which
# are for mesos reports, and which `saros::makeme()` type a template calls.
# None of that is derived from the store when the page is built, so nothing
# stops the two from drifting apart. Each expectation below is one sentence or
# table of that page. When one fails because the templates changed on purpose,
# change the page too, and the variant table in `vig_08_adopting_saros`.

# One row per template of a variant, with `indep` as with/without.
template_rows <- function(variant) {
  templates <- saros.base::get_chunk_template_defaults(variant)
  paste(
    templates$.template_name,
    ifelse(is.na(templates$.template_variable_type_indep), "without", "with")
  )
}

testthat::test_that("there are seven variants, numbered 1 to 7", {
  testthat::expect_identical(chunk_template_variants(), 1:7)
  testthat::expect_error(saros.base::get_chunk_template_defaults(8), "variant")
})

testthat::test_that("a set is a data frame with the four documented columns", {
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    testthat::expect_s3_class(templates, "data.frame")
    testthat::expect_named(
      templates,
      c(
        ".template_name", ".template_variable_type_dep",
        ".template_variable_type_indep", ".template"
      ),
      ignore.order = TRUE,
      info = paste("variant", variant)
    )
  }
})

testthat::test_that("the documented variable types are the ones in use", {
  dep <- character()
  indep <- character()
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    dep <- union(dep, templates$.template_variable_type_dep)
    indep <- union(indep, templates$.template_variable_type_indep)
  }
  testthat::expect_setequal(dep, c("fct;ord", "int;dbl", "chr", "fct;ord;int;dbl"))
  # "The independent variable is always a factor."
  testthat::expect_setequal(indep, c("fct;ord", NA))
})

testthat::test_that("every variant has the templates the help page says it has", {
  in_every_variant <- c(
    "cat_plot_html with", "cat_plot_html without",
    "cat_table_html with", "cat_table_html without",
    "chr_table without"
  )
  # The table "The variants do not all have the same templates for numbers".
  for_numbers <- list(
    "1" = c("int_plot_html with", "int_table_html without"),
    "2" = c("int_plot_html with", "int_plot_html without"),
    "3" = character(),
    "4" = c("int_plot_html with", "int_plot_html without"),
    "5" = c("int_plot_html with", "int_plot_html without")
  )

  for (variant in chunk_template_variants()) {
    testthat::expect_setequal(
      template_rows(variant),
      if (variant %in% 6:7) {
        c("index_plot_html with", "index_plot_html without")
      } else {
        c(in_every_variant, for_numbers[[as.character(variant)]])
      }
    )
    # No template listed twice for the same combination.
    testthat::expect_false(
      anyDuplicated(template_rows(variant)) > 0,
      info = paste("variant", variant)
    )
  }
})

testthat::test_that("variants 2, 3, 4 and 7 are the ones that read the mesos parameters", {
  reads_params <- vapply(chunk_template_variants(), function(variant) {
    templates <- saros.base::get_chunk_template_defaults(variant)$.template
    any(grepl("params$mesos_var", templates, fixed = TRUE)) &&
      any(grepl("params$mesos_group", templates, fixed = TRUE))
  }, logical(1))
  testthat::expect_identical(chunk_template_variants()[reads_params], c(2:4, 7L))

  # "Their `chr_table` shows the answers of the target group only."
  for (variant in 2:4) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    chr_table <- templates$.template[templates$.template_name == "chr_table"]
    testthat::expect_length(chr_table, 1L)
    # Written `crowd=c('target')` in variants 2 and 4, `crowd = 'target'` in 3.
    testthat::expect_match(
      chr_table, "crowd\\s*=\\s*(c\\()?'target'",
      info = paste("variant", variant)
    )
    testthat::expect_false(
      grepl("others", chr_table, fixed = TRUE),
      info = paste("variant", variant)
    )
  }
})

testthat::test_that("the open answers of a mesos report follow the size of the group in every variant (#311)", {
  # `saros::makeme()` compares `hide_for_crowd_if_valid_n_below` with the number
  # of answers, and few respondents write one. So the three rules that count
  # answers are off in the call, and the template compares the threshold with
  # the respondents of the group. Variants 2 and 4 had the rules off and no
  # comparison, and variant 3 had neither.
  for (variant in 2:4) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    chr_table <- templates$.template[templates$.template_name == "chr_table"]
    info <- paste("variant", variant)
    for (rule in c("valid_n", "category_n", "cell_n")) {
      testthat::expect_match(
        chr_table, paste0("hide_for_crowd_if_", rule, "_below = 0"),
        fixed = TRUE, info = info
      )
    }

    # In this order: the table is made, emptied for a small group, with the
    # note of #339 in its place, and shown when it is not empty. All name the
    # same object.
    lines <- strsplit(chr_table, "\n", fixed = TRUE)[[1]]
    made <- grep("^[a-z_.{}]+ <- *$", lines)
    emptied <- grep("hide_for_crowd_if_valid_n_below)) {{", lines, fixed = TRUE)
    shown <- grep("gt::gt(", lines, fixed = TRUE)
    testthat::expect_identical(lengths(list(made, emptied, shown)), c(1L, 1L, 1L), info = info)
    testthat::expect_true(made < emptied && emptied < shown, info = info)
    object <- sub(" <- *$", "", lines[made])
    testthat::expect_identical(
      trimws(lines[emptied + 1:3]),
      c(
        paste0(object, " <- data.frame()"),
        "note_hidden <- saros::global_settings_get(fn_name = 'makeme')$translations$hidden_note",
        "}}"
      ),
      info = info
    )
    # gt in HTML, kable in Word, where a gt table in a float damages the
    # file (#391).
    testthat::expect_identical(
      lines[shown + -1:1],
      c(
        paste0("if (nrow(", object, ") > 0L) {{"),
        paste0(
          "  if (knitr::pandoc_to('docx')) knitr::kable(", object,
          ") else gt::gt(", object, ")"
        ),
        "}}"
      ),
      info = info
    )
  }
})

testthat::test_that("a template calls the makeme type of its own name, chr_table and index_plot_html excepted", {
  for (variant in chunk_template_variants()) {
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      # Also matches `plot_type = '...'` in variant 4's call to
      # `crowd_plots_as_tabset()`, which has to name the same type.
      types <- unlist(regmatches(
        templates$.template[i],
        gregexpr("type\\s*=\\s*'[a-z_]+'", templates$.template[i])
      ))
      # The value alone: the spacing around `=` differs between templates.
      types <- unique(gsub("^type\\s*=\\s*'|'$", "", types))
      expected <- if (templates$.template_name[i] == "chr_table") {
        "chr_table_html"
      } else if (templates$.template_name[i] == "index_plot_html") {
        "int_plot_html"
      } else {
        templates$.template_name[i]
      }
      testthat::expect_identical(
        types, expected,
        info = paste0("variant ", variant, ", row ", i, " (", templates$.template_name[i], ")")
      )
    }
  }
})
