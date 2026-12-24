# NIFU-NO/saros.base#50 and #72. Sections as tabs, and sections that the reader
# can open and close. What Quarto makes of them is tested in
# test-generated_qmd_renders.R.

# A chapter with questions of three types, each with and without an independent
# variable where the templates have one.
draft_layout <- function(..., indep = "x1_sex, x2_human", dep = "b_1, b_2, c_1, open_comments",
                         variant = 1, organize_by = NULL, envir = parent.frame()) {
  path <- withr::local_tempdir(.local_envir = envir)
  refine_args <- list(
    chapter_overview = data.frame(chapter = "One", dep = dep, indep = indep),
    data = saros.base::ex_survey,
    chunk_templates = do.call(rbind, lapply(variant, saros.base::get_chunk_template_defaults)),
    progress = FALSE
  )
  refine_args$organize_by <- organize_by
  chapter_structure <- suppressMessages(suppressWarnings(
    do.call(saros.base::refine_chapter_overview, refine_args)
  ))
  suppressMessages(saros.base::draft_report(
    data = saros.base::ex_survey, chapter_structure = chapter_structure,
    path = path, combined_report = FALSE, ...
  ))
  readLines(file.path(path, "1_One.qmd"), encoding = "UTF-8", warn = FALSE)
}

# The lines outside the chunks. Raw HTML counts as outside.
outside_chunks <- function(lines) {
  raw <- cumsum(grepl("^```\\{=html\\}$", lines))
  fence <- grepl("^```", lines)
  in_block <- cumsum(fence) %% 2 == 1
  # The first line of the block that a line is in
  opener <- cummax(ifelse(fence & in_block, seq_along(lines), 0L))
  is_raw <- opener > 0 & grepl("^```\\{=html\\}$", lines[pmax(opener, 1L)])
  lines[!fence & (!in_block | is_raw)]
}
headings_of <- function(lines) {
  headings <- grep("^#+ ", outside_chunks(lines), value = TRUE)
  trimws(sub("\\{#sec-.*$", "", headings))
}
chunks_of <- function(lines) {
  in_block <- cumsum(grepl("^```", lines)) %% 2 == 1
  code <- lines[in_block]
  code[!grepl("^</?details|^<summary|^```\\{=html\\}$", code)]
}
# The first line of content in each tabset made of sections
first_in_tabsets <- function(lines) {
  lines <- outside_chunks(lines)
  lines <- lines[nzchar(trimws(lines))]
  lines[which(lines == "::: {.panel-tabset}") + 1L]
}

by_indep <- ".variable_name_indep"
by_element <- ".template_name"
by_question <- ".variable_label_prefix_dep"
layouts <- list(
  tabs_by_indep = list(tabset_heading_for_group = by_indep),
  tabs_in_tabs = list(tabset_heading_for_group = c(by_question, by_indep, by_element)),
  collapsible = list(collapsible_heading_for_group = c(by_question, by_indep), all_collapsed = FALSE),
  both = list(tabset_heading_for_group = by_indep, collapsible_heading_for_group = by_element),
  collapsible_tabs = list(tabset_heading_for_group = by_element, collapsible_heading_for_group = by_question)
)

testthat::test_that("the default chapter has neither tabs nor collapsible sections (#50, #72)", {
  lines <- draft_layout()
  testthat::expect_gt(length(chunks_of(lines)), 0L)
  testthat::expect_false(any(grepl("panel-tabset|<details", lines)))
})

for (layout in names(layouts)) {
  testthat::test_that(paste0("the layout `", layout, "` is well formed, and has every chunk (#50, #72)"), {
    lines <- do.call(draft_layout, layouts[[layout]])
    plain <- draft_layout()
    # Everything of the plain chapter, in the same order
    testthat::expect_identical(chunks_of(lines), chunks_of(plain))

    # Each opening line has its closing line, and none closes before it opens
    fences <- fence_balance(outside_chunks(lines))
    testthat::expect_identical(fences$opens, fences$closes)
    testthat::expect_identical(as.integer(fences$final_depth), 0L)
    testthat::expect_gte(fences$min_depth, 0)
    opens <- startsWith(lines, "<details")
    closes <- lines == "</details>"
    testthat::expect_identical(sum(opens), sum(closes))
    testthat::expect_true(all(cumsum(opens - closes) >= 0))
    testthat::expect_identical(sum(startsWith(lines, "<summary>")), sum(opens))
    # The content is in a div, see collapsible_lines()
    outside <- outside_chunks(lines)
    outside <- outside[nzchar(trimws(outside))]
    testthat::expect_true(all(outside[which(startsWith(outside, "<details")) + 2L] == "::: {.saros-collapsible-content}"))
    testthat::expect_true(all(outside[which(outside == "</details>") - 1L] == ":::"))

    args <- layouts[[layout]]
    testthat::expect_identical(any(opens), !is.null(args$collapsible_heading_for_group))
    tabsets <- first_in_tabsets(lines)
    testthat::expect_identical(length(tabsets) > 0, !is.null(args$tabset_heading_for_group))
    # Quarto leaves out what stands above the first tab, without a message
    testthat::expect_true(all(grepl("^#+ \\S", tabsets)))
  })

  testthat::test_that(paste0("the engines agree on the layout `", layout, "` (#50, #72)"), {
    recursion <- do.call(draft_layout, c(layouts[[layout]], qmd_engine = "recursion"))
    loop <- do.call(draft_layout, c(layouts[[layout]], qmd_engine = "loop"))
    testthat::expect_identical(loop, recursion)
  })
}

testthat::test_that("tabs have the headings of the sections, and a text where these have none (#50)", {
  lines <- draft_layout(dep = "b_1", tabset_heading_for_group = by_indep)
  headings <- headings_of(lines)
  tabs <- grep("^### ", headings, value = TRUE)
  testthat::expect_setequal(tabs, c("### All", "### Gender", "### Is respondent human?"))

  # By element, which has no heading in the default chapter
  testthat::expect_false(any(grepl("Figure|Table", headings_of(draft_layout(dep = "b_1")))))
  lines <- draft_layout(dep = "b_1", tabset_heading_for_group = by_element)
  tabs <- grep("^#### ", headings_of(lines), value = TRUE)
  testthat::expect_setequal(tabs, c("#### Figure", "#### Table"))
  testthat::expect_length(tabs, 6L)
})

testthat::test_that("the anchors of the sections are unique, tabs included (#50)", {
  lines <- do.call(draft_layout, layouts$tabs_in_tabs)
  anchors <- stats::na.omit(stringi::stri_match_first_regex(lines, "\\{#(sec-[^}]+)\\}")[, 2])
  testthat::expect_gt(length(anchors), 5L)
  testthat::expect_identical(anyDuplicated(anchors), 0L)
  testthat::expect_false(any(grepl("-NA-|--", anchors)))
})

testthat::test_that("a section with no other beside it is not a tab (#50)", {
  # Open answers have only one template, and no independent variable
  lines <- draft_layout(dep = "open_comments", indep = "", tabset_heading_for_group = c(by_indep, by_element))
  testthat::expect_gt(length(chunks_of(lines)), 0L)
  testthat::expect_identical(lines, draft_layout(dep = "open_comments", indep = ""))
})

testthat::test_that("every default template has a label, and none has that of another in its section (#50, #72)", {
  labels <- eval(formals(saros.base::draft_report)$section_labels)
  names <- unique(unlist(lapply(
    chunk_template_variants(), function(variant) saros.base::get_chunk_template_defaults(variant)$.template_name
  )))
  testthat::expect_gt(length(names), 3L)
  testthat::expect_setequal(setdiff(names, names(labels)), character())

  # The index of a set of questions next to the figure and table of these
  lines <- draft_layout(
    dep = "b_1, b_2", indep = "", variant = c(6, 5), tabset_heading_for_group = by_element
  )
  tabs <- grep("^#### ", headings_of(lines), value = TRUE)
  testthat::expect_setequal(tabs, c("#### Index", "#### Figure", "#### Table"))
  testthat::expect_identical(anyDuplicated(tabs), 0L)
})

testthat::test_that("section_labels replaces the texts with the same name, and keeps the others (#50, #72)", {
  lines <- draft_layout(
    dep = "b_1", tabset_heading_for_group = c(by_indep, by_element),
    section_labels = c(cat_plot_html = "Figur", .no_indep = "Alle", x1_sex = "Kj\u00f8nn")
  )
  headings <- headings_of(lines)
  testthat::expect_true(all(c("### Alle", "### Kj\u00f8nn", "### Is respondent human?", "#### Figur", "#### Table") %in% headings))
  testthat::expect_false(any(c("### All", "### Gender", "#### Figure") %in% headings))

  lines <- draft_layout(
    dep = "b_1", collapsible_heading_for_group = c(by_question, by_element),
    section_labels = c(cat_table_html = "Tabell <n & %>", .collapsible = "Vis")
  )
  summaries <- unique(grep("^<summary>", lines, value = TRUE))
  testthat::expect_setequal(summaries, c(
    # Below a heading, and in place of one
    "<summary>Vis</summary>", "<summary>Figure</summary>",
    "<summary>Tabell &lt;n &amp; %&gt;</summary>"
  ))
})

testthat::test_that("the heading of a collapsible section stays above it (#72)", {
  lines <- draft_layout(dep = "b_1", collapsible_heading_for_group = by_indep)
  outside <- outside_chunks(lines)
  outside <- outside[nzchar(trimws(outside))]
  at <- which(startsWith(outside, "<details"))
  testthat::expect_identical(headings_of(lines), headings_of(draft_layout(dep = "b_1")))
  testthat::expect_match(outside[at - 1L][-1], "^### ", all = TRUE)
  # The results without an independent variable have no heading
  testthat::expect_identical(outside[at[1] + 1L], "<summary>All</summary>")
  testthat::expect_identical(unique(outside[at[-1] + 1L]), "<summary>Show or hide</summary>")
})

testthat::test_that("all_collapsed decides whether the sections are closed at first (#72)", {
  details <- function(...) {
    unique(grep("^<details", draft_layout(dep = "b_1", collapsible_heading_for_group = by_element, ...), value = TRUE))
  }
  testthat::expect_identical(details(), "<details class=\"saros-collapsible\">")
  testthat::expect_identical(details(all_collapsed = FALSE), "<details class=\"saros-collapsible\" open>")
})

testthat::test_that("tabs and collapsible sections go with the templates of all variants (#50, #72)", {
  for (variant in seq_along(chunk_template_variants())) {
    lines <- draft_layout(
      variant = variant, tabset_heading_for_group = by_indep, collapsible_heading_for_group = by_element
    )
    plain <- draft_layout(variant = variant)
    testthat::expect_identical(chunks_of(lines), chunks_of(plain), info = paste("variant", variant))
    fences <- fence_balance(outside_chunks(lines))
    testthat::expect_identical(fences$opens, fences$closes, info = paste("variant", variant))
    testthat::expect_gt(fences$opens, fence_balance(outside_chunks(plain))$opens)
    testthat::expect_identical(sum(startsWith(lines, "<details")), sum(lines == "</details>"), info = paste("variant", variant))
  }
})

testthat::test_that("a wrong layout stops before anything is written (#50, #72)", {
  chapter_structure <- suppressMessages(saros.base::refine_chapter_overview(
    chapter_overview = data.frame(chapter = "One", dep = "b_1", indep = "x1_sex"),
    data = saros.base::ex_survey, progress = FALSE
  ))
  path <- withr::local_tempdir()
  expect_stop <- function(pattern, ...) {
    testthat::expect_error(
      suppressMessages(saros.base::draft_report(
        data = saros.base::ex_survey, chapter_structure = chapter_structure, path = path, ...
      )),
      pattern
    )
    testthat::expect_length(list.files(path), 0L)
  }
  expect_stop("not a section", tabset_heading_for_group = "x1_sex")
  expect_stop("not sections", collapsible_heading_for_group = c("x1_sex", "b_1"))
  # The first makes the chapters
  first <- dplyr::group_vars(chapter_structure)[1]
  expect_stop("files of their own", tabset_heading_for_group = first)
  expect_stop("must be a character vector", tabset_heading_for_group = TRUE)
  expect_stop("must be a character vector", collapsible_heading_for_group = NA_character_)
  expect_stop("cannot be in both", tabset_heading_for_group = by_indep, collapsible_heading_for_group = by_indep)
  expect_stop(
    "prefix_heading_for_group",
    tabset_heading_for_group = by_indep, prefix_heading_for_group = stats::setNames("Text\n", by_indep)
  )
  expect_stop("all_collapsed", all_collapsed = NA)
  expect_stop("section_labels", section_labels = "Figure")
  expect_stop("section_labels", section_labels = c(cat_plot_html = ""))
  expect_stop("section_labels", section_labels = c(cat_plot_html = "A", cat_plot_html = "B"))
})

testthat::test_that("the layout can be kept in the YAML file of the arguments (#50, #72)", {
  file <- withr::local_tempfile(fileext = ".yaml")
  saros.base::write_default_draft_report_args(path = file)
  args <- saros.base::read_default_draft_report_args(path = file)
  testthat::expect_identical(args$section_labels, eval(formals(saros.base::draft_report)$section_labels))
  testthat::expect_true(args$all_collapsed)

  args$tabset_heading_for_group <- by_indep
  args$section_labels[[".no_indep"]] <- "Everyone"
  yaml::write_yaml(lapply(args, function(x) if (is.null(names(x))) x else as.list(x)), file)
  args <- saros.base::read_default_draft_report_args(path = file)
  lines <- do.call(draft_layout, c(
    list(dep = "b_1"), args[c("tabset_heading_for_group", "collapsible_heading_for_group", "all_collapsed", "section_labels")]
  ))
  testthat::expect_true("### Everyone" %in% headings_of(lines))
})
