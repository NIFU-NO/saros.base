utils::globalVariables(names = c(".", ".data", ".env"))

# Package-internal store for settings and the default chunk templates.
# An actual environment -- previously this was NULL, which the first `$<-`
# silently coerced to a list -- so the assignments in .onLoad() mutate it in
# place rather than copying the whole store on every write, and the binding
# itself is never rebound after the namespace is sealed.
.saros.env <- new.env(parent = emptyenv())

.onLoad <- function(libname, pkgname) {
  .saros.env$core_chapter_structure_cols <-
    c(
      "chapter",
      paste0(
        c(
          ".variable_role",
          ".variable_selection",
          ".variable_position",
          ".variable_name",
          ".variable_name_prefix",
          ".variable_name_suffix",
          ".variable_label_prefix",
          ".variable_label_suffix",
          ".variable_type"
        ),
        "_dep"
      ),
      paste0(
        c(
          ".variable_role",
          ".variable_selection",
          ".variable_position",
          ".variable_name",
          ".variable_name_prefix",
          ".variable_name_suffix",
          ".variable_label_prefix",
          ".variable_label_suffix",
          ".variable_type"
        ),
        "_indep"
      ),
      ".bi_test",
      ".p_value",
      ".template_name",
      ".template",
      ".variable_group_id",
      ".n",
      ".n_range",
      ".n_cats_dep",
      ".max_chars_cats_dep",
      ".max_chars_labels_dep",
      ".n_dep",
      ".n_indep",
      ".obj_name",
      ".chunk_name",
      ".file_name",
      ".chapter_number",
      ".chapter_foldername"
    )

  .saros.env$peripheral_chapter_structure_cols <-
    c(
      ".keep_indep",
      ".keep_bi_rows",
      ".n_cats_indep",
      ".max_chars_cats_indep",
      ".max_chars_labels_indep"
    )

  # These actually do not exist in this form, but contain some suffixes
  .saros.env$core_chapter_structure_pattern <-
    "\\.template_variable_type_dep|\\.template_variable_type_indep"

  .saros.env$ignore_args <- c(
    "data",
    "dep",
    "indep",
    "chapter_overview",
    "chapter_structure",
    "call",
    "..."
  )

  ################################################################################
  # for a single crowd only, no mesos
  .saros.env$default_chunk_templates_1 <-
    data.frame(
      .template_name = character(),
      .template_variable_type_dep = character(),
      .template_variable_type_indep = character(),
      .template = character()
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_cats_y={.max_chars_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, n_x={.n_indep}, n_cats_x={.n_cats_indep}, max_chars_cats_x={.max_chars_cats_indep}, max_chars_labels_x={.max_chars_labels_indep})}}
{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'cat_plot_html')
nrange <- stringi::stri_c('N = ', saros::n_range2({.obj_name}))
link <- saros::make_link(data = {.obj_name}$data)
link_plot <- saros::make_link(data = {.obj_name}, \n\t\tfile_suffix = '.png', link_prefix='[PNG](', \n\t\tsave_fn = saros::ggsaver)
x <- I(paste0(c(nrange, link, link_plot), collapse=', '))
saros::girafe(ggobj = {.obj_name})
```

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, max_chars_cats_y={.max_chars_cats_dep})}}
{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'cat_plot_html')
nrange <- stringi::stri_c('N = ', saros::n_range2({.obj_name}))
link <- saros::make_link(data = {.obj_name}$data)
link_plot <- saros::make_link(data = {.obj_name}, \n\t\tfile_suffix = '.png', link_prefix='[PNG](', \n\t\tsave_fn = saros::ggsaver)
x <- I(paste0(c(nrange, link, link_plot), collapse=', '))
saros::girafe(ggobj = {.obj_name})
```

_{.variable_label_prefix_dep}_. `{{r}} x`.

:::

"
    ) |>
    tibble::add_row(
      .template_name = "int_plot_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'int_plot_html')
link <- saros::make_link(data = {.obj_name}$data)
link_plot <- saros::make_link(data = {.obj_name}, \n\t\tfile_suffix = '.png', link_prefix='[PNG](', \n\t\tsave_fn = saros::ggsaver)
x <- I(paste0(c(link, link_plot), collapse=', '))
saros::girafe(ggobj = {.obj_name})
```

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} x`.

:::

"
    ) |>
    tibble::add_row(
      .template_name = "int_table_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'int_table_html')
link <- saros::make_link(data = {.obj_name})
x <- I(link)
if (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})
```

_{.variable_label_prefix_dep}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}),  \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'cat_table_html')
nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\tindep = c({.variable_name_indep})))
link <- saros::make_link(data={.obj_name})
x <- I(paste0(c(nrange, link), collapse=', '))
if (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})
```

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'cat_table_html')
nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep})))
link <- saros::make_link(data={.obj_name})
x <- I(paste0(c(nrange, link), collapse=', '))
if (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})
```

_{.variable_label_prefix_dep}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "chr_table",
      .template_variable_type_dep = "chr",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
{.obj_name} <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype = 'chr_table_html')
if (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})
```

_{.variable_label_prefix_dep}_.

:::


"
    ) #|>

  #     tibble::add_row(.template_name = "sigtest_table_html",
  #                     .template =
  #                       "
  # ::: {{#tbl-{.chunk_name}}}
  #
  # ```{{r}}
  # {.obj_name} <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'sigtest_table_html')
  # gt::gt({.obj_name})
  # ```
  #
  # _Significance tests_.
  #
  # :::
  #
  #
  # ",
  #                     .template_variable_type_dep = "fct;ord;int;dbl",
  #                     .template_variable_type_indep = "fct;ord;int;dbl")

  #######################################################################################################################
  #### For crowd = c("target", "others") (and/or "all") in a tidy way

  .saros.env$default_chunk_templates_2 <-
    data.frame(
      .template_name = character(),
      .template_variable_type_dep = character(),
      .template_variable_type_indep = character(),
      .template = character()
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_plot_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)

if(!all(vapply(plots, is.null, logical(1)))) {{

  lapply(names(plots), function(.x) {{
    knitr::knit_child(text = c(
      '',
      '',
      '##### `r .x`',
      '```{{r}}',
      'library(saros)',
      'knitr::opts_template$set(fig = list(fig.height = saros::fig_height_h_barchart2(plots[[.x]])))',
      '```',
      '',
      '```{{r, opts.label=\\'fig\\'}}',
      'library(ggplot2)',
      'library(ggiraph)',
      'nrange <- stringi::stri_c(\\'N = \\', saros::n_range2(plots[[.x]]))',
      'link <- saros::make_link(data = plots[[.x]]$data)',
      'link_plot <- saros::make_link(data = plots[[.x]], link_prefix=\\'[PNG](\\', file_suffix = \\'.png\\', save_fn = saros::ggsaver)',
      'x <- I(paste0(c(nrange, link, link_plot), collapse=\\', \\'))',
      'saros::girafe(ggobj = plots[[.x]])',
      '```',
      '',
      '`r x`',
      ''
      ), envir = environment(), quiet = TRUE)
  }}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='cat_plot_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)

if(!all(vapply(plots, is.null, logical(1)))) {{

  lapply(names(plots), function(.x) {{
    knitr::knit_child(text = c(
      '',
      '',
      '##### `r .x`',
      '',
      '',
      '```{{r}}',
      'library(saros)',
      'knitr::opts_template$set(fig = list(fig.height = saros::fig_height_h_barchart2(plots[[.x]])))',
      '',
      '```',
      '',
      '```{{r, opts.label=\\'fig\\'}}',
      'library(ggplot2)',
      'library(ggiraph)',
      'nrange <- stringi::stri_c(\\'N = \\', saros::n_range2(plots[[.x]]))',
      'link <- saros::make_link(data = plots[[.x]]$data)',
      'link_plot <- saros::make_link(data = plots[[.x]], link_prefix=\\'[PNG](\\', file_suffix = \\'.png\\', save_fn = saros::ggsaver)',
      'x <- I(paste0(c(nrange, link, link_plot), collapse=\\', \\'))',
      'saros::girafe(ggobj = plots[[.x]])',
      '```',
      '',
      '`r x`'
      ), envir = environment(), quiet = TRUE)
  }}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_.

:::

"
    ) |>
    tibble::add_row(
      .template_name = "int_plot_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='int_plot_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)

if(!all(vapply(plots, is.null, logical(1)))) {{

  lapply(names(plots), function(.x) {{
    knitr::knit_child(text = c(
      '',
      '',
      '##### `r .x`',
      '',
      '```{{r}}',
      'library(ggplot2)',
      'library(ggiraph)',
      'link <- saros::make_link(data = plots[[.x]]$data)',
      'link_plot <- saros::make_link(data = plots[[.x]], link_prefix=\\'[PNG](\\', file_suffix = \\'.png\\', save_fn = saros::ggsaver)',
      'x <- I(paste0(c(link, link_plot), collapse=\\', \\'))',
      'saros::girafe(ggobj = plots[[.x]])',
      '```',
      '',
      '`r x`',
      ''
      ), envir = environment(), quiet = TRUE)
  }}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "int_plot_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='int_plot_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)

if(!all(vapply(plots, is.null, logical(1)))) {{

  lapply(names(plots), function(.x) {{
    knitr::knit_child(text = c(
      '',
      '',
      '##### `r .x`',
      '',
      '```{{r}}',
      'library(ggplot2)',
      'library(ggiraph)',
      'link <- saros::make_link(data = plots[[.x]]$data)',
      'link_plot <- saros::make_link(data = plots[[.x]], link_prefix=\\'[PNG](\\', file_suffix = \\'.png\\', save_fn = saros::ggsaver)',
      'x <- I(paste0(c(link, link_plot), collapse=\\', \\'))',
      'saros::girafe(ggobj = plots[[.x]])',
      '```',
      '',
      '`r x`',
      ''
      ), envir = environment(), quiet = TRUE)
  }}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
tbls <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_table_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(tbls)
if(!all(vapply(tbls, is.null, logical(1)))) {{
crowd_of <- c('target', 'others') # by the label of the crowd, which names its tab
names(crowd_of) <- unlist(saros::global_settings_get(fn_name = 'makeme')$translations[paste0('crowd_', crowd_of)])

lapply(names(tbls), function(.x) {{
  knitr::knit_child(text = c(
      '',
      '',
    '##### `r .x`',
    '',
    '```{{r}}',
    'library(gt)',
    'library(saros)',
    'nrange <- stringi::stri_c(\\'N = \\', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = crowd_of[[.x]]))',
    'link <- saros::make_link(data = tbls[[.x]])',
    'x <- I(paste0(c(nrange, link), collapse=\\', \\'))',
    'if (knitr::pandoc_to(\\'docx\\')) knitr::kable(tbls[[.x]]) else gt::gt(tbls[[.x]])',
    '```',
    '',
    '`r x`',
    ''
    ), envir = environment(), quiet = TRUE)
}}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
tbls <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='cat_table_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(tbls)
if(!all(vapply(tbls, is.null, logical(1)))) {{
crowd_of <- c('target', 'others') # by the label of the crowd, which names its tab
names(crowd_of) <- unlist(saros::global_settings_get(fn_name = 'makeme')$translations[paste0('crowd_', crowd_of)])

lapply(names(tbls), function(.x) {{
  knitr::knit_child(text = c(
      '',
      '',
    '##### `r .x`',
    '',
    '```{{r}}',
    'library(gt)',
    'library(saros)',
    'nrange <- stringi::stri_c(\\'N = \\', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = crowd_of[[.x]]))',
    'link <- saros::make_link(data = tbls[[.x]])',
    'x <- I(paste0(c(nrange, link), collapse=\\', \\'))',
    'if (knitr::pandoc_to(\\'docx\\')) knitr::kable(tbls[[.x]]) else gt::gt(tbls[[.x]])',
    '```',
    '',
    '`r x`',
    ''
    ), envir = environment(), quiet = TRUE)
}}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "chr_table",
      .template_variable_type_dep = "chr",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
library(gt)
{.obj_name} <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\ttype = 'chr_table_html', \n\tcrowd=c('target'),\n\thide_for_crowd_if_valid_n_below = 0,\n\thide_for_crowd_if_category_n_below = 0,\n\thide_for_crowd_if_cell_n_below = 0,\n\tmesos_var = params$mesos_var, \n\tmesos_group = params$mesos_group, \n\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note({.obj_name})
if (isTRUE(sum(data_{.chapter_foldername}[[params$mesos_var]] == params$mesos_group, na.rm = TRUE) < saros::global_settings_get(fn_name = 'makeme')$hide_for_crowd_if_valid_n_below)) {{
  {.obj_name} <- data.frame()
  note_hidden <- saros::global_settings_get(fn_name = 'makeme')$translations$hidden_note
}}
if (nrow({.obj_name}) > 0L) {{
  if (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ for `{{r}} params$mesos_group`.

:::


"
    )

  ##################################################################################################################################
  # For crowd = c("target", "others") when ggiraph has limitations in loops: manual solution
  .saros.env$default_chunk_templates_3 <-
    data.frame(
      .template_name = character(),
      .template_variable_type_dep = character(),
      .template_variable_type_indep = character(),
      .template = character()
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{.panel-tabset}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_target`

::: {{#fig-{.chunk_name}-target}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, max_chars_cats_y={.max_chars_cats_dep}, n_x={.n_indep}, n_cats_x={.n_cats_indep}, max_chars_labels_x={.max_chars_labels_indep}, max_chars_cats_x={.max_chars_cats_indep})}}
library(saros)
library(ggiraph)
plot <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_plot_html', \n\t\tcrowd='target', \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plot)
x <- I(r\"---[_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.]---\")
if (inherits(plot, 'ggplot')) {{
  nrange <- stringi::stri_c('N = ', saros::n_range2(plot))
  link <- saros::make_link(data = plot$data)
  link_plot <- saros::make_link(data = plot, link_prefix='[PNG](', \n\t\tfile_suffix = '.png', save_fn = saros::ggsaver)
  x <- I(paste0(paste0(c(nrange, link, link_plot), collapse = ', '), '.'))
  saros::girafe(ggobj = plot)
}}
```

`{{r}} note_hidden`

`{{r}} x`

:::

{{{{< pagebreak >}}}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_others`

::: {{#fig-{.chunk_name}-others}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, max_chars_cats_y={.max_chars_cats_dep}, n_x={.n_indep}, n_cats_x={.n_cats_indep}, max_chars_labels_x={.max_chars_labels_indep}, max_chars_cats_x={.max_chars_cats_indep})}}
library(saros)
library(ggiraph)
plot <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_plot_html', \n\t\tcrowd='others', \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plot)
x <- I(r\"---[_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.]---\")
if (inherits(plot, 'ggplot')) {{
  nrange <- stringi::stri_c('N = ', saros::n_range2(plot))
  link <- saros::make_link(data = plot$data)
  link_plot <- saros::make_link(data = plot, link_prefix='[PNG](', \n\t\tfile_suffix = '.png', save_fn = saros::ggsaver)
  x <- I(paste0(paste0(c(nrange, link, link_plot), collapse = ', '), '.'))
  saros::girafe(ggobj = plot)
}}
```

`{{r}} note_hidden`

`{{r}} x`

:::

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{.panel-tabset}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_target`

::: {{#fig-{.chunk_name}-target}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, max_chars_cats_y={.max_chars_cats_dep})}}
library(saros)
library(ggiraph)
plot <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\ttype='cat_plot_html', \n\tcrowd='target', \n\tmesos_var = params$mesos_var, \n\tmesos_group = params$mesos_group, \n\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plot)
x <- I(r\"---[_{.variable_label_prefix_dep}_.]---\")
if (inherits(plot, 'ggplot')) {{
  nrange <- stringi::stri_c('N = ', saros::n_range2(plot))
  link <- saros::make_link(data = plot$data)
  link_plot <- saros::make_link(data = plot, link_prefix='[PNG](', \n\t\tfile_suffix = '.png', save_fn = saros::ggsaver)
  x <- I(paste0(paste0(c(nrange, link, link_plot), collapse = ', '), '.'))
  saros::girafe(ggobj = plot)
}}
```

`{{r}} note_hidden`

`{{r}} x`

:::

{{{{< pagebreak >}}}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_others`

::: {{#fig-{.chunk_name}-others}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, max_chars_cats_y={.max_chars_cats_dep})}}
library(saros)
library(ggiraph)
plot <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\ttype='cat_plot_html', \n\tcrowd='others', \n\tmesos_var = params$mesos_var, \n\tmesos_group = params$mesos_group, \n\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plot)
x <- I(r\"---[_{.variable_label_prefix_dep}_.]---\")
if (inherits(plot, 'ggplot')) {{
  nrange <- stringi::stri_c('N = ', saros::n_range2(plot))
  link <- saros::make_link(data = plot$data)
  link_plot <- saros::make_link(data = plot, link_prefix='[PNG](', \n\t\tfile_suffix = '.png', save_fn = saros::ggsaver)
  x <- I(paste0(paste0(c(nrange, link, link_plot), collapse = ', '), '.'))
  saros::girafe(ggobj = plot)
}}
```

`{{r}} note_hidden`

`{{r}} x`

:::

_{.variable_label_prefix_dep}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{.panel-tabset}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_target`

::: {{#tbl-{.chunk_name}-target}}

```{{r}}
library(saros)
library(gt)
table <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_table_html', \n\t\tcrowd='target', \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(table)
x <- I(r\"---[_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.]---\")
if (nrow(table) > 0L) {{
  nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = 'target'))
  link <- saros::make_link(data = table)
  x <- I(paste0(paste0(c(nrange, link), collapse = ', '), '.'))
  if (knitr::pandoc_to('docx')) knitr::kable(table) else gt::gt(table)
}}
```

`{{r}} note_hidden`

`{{r}} x`

:::

{{{{< pagebreak >}}}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_others`

::: {{#tbl-{.chunk_name}-others}}

```{{r}}
library(saros)
library(gt)
table <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_table_html', \n\tcrowd='others', \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(table)
x <- I(r\"---[_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.]---\")
if (nrow(table) > 0L) {{
  nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = 'others'))
  link <- saros::make_link(data = table)
  x <- I(paste0(paste0(c(nrange, link), collapse = ', '), '.'))
  if (knitr::pandoc_to('docx')) knitr::kable(table) else gt::gt(table)
}}

```

`{{r}} note_hidden`

`{{r}} x`

:::

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.


:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{.panel-tabset}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_target`

::: {{#tbl-{.chunk_name}-target}}

```{{r}}
library(saros)
library(gt)
table <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='cat_table_html', \n\t\tcrowd='target', \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(table)
x <- I(r\"---[_{.variable_label_prefix_dep}_.]---\")
if (nrow(table) > 0L) {{
  nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = 'target'))
  link <- saros::make_link(data = table)
  x <- I(paste0(paste0(c(nrange, link), collapse = ', '), '.'))
  if (knitr::pandoc_to('docx')) knitr::kable(table) else gt::gt(table)
}}
```

`{{r}} note_hidden`

`{{r}} x`

:::

{{{{< pagebreak >}}}}

##### `{{r}} saros::global_settings_get(fn_name = 'makeme')$translations$crowd_others`

::: {{#tbl-{.chunk_name}-others}}

```{{r}}
table <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='cat_table_html', \n\tcrowd='others', \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(table)
x <- I(r\"---[_{.variable_label_prefix_dep}_.]---\")
if (nrow(table) > 0L) {{
  nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = 'others'))
  link <- saros::make_link(data = table)
  x <- I(paste0(paste0(c(nrange, link), collapse = ', '), '.'))
  if (knitr::pandoc_to('docx')) knitr::kable(table) else gt::gt(table)
}}

```

`{{r}} note_hidden`

`{{r}} x`

:::

_{.variable_label_prefix_dep}_.

:::

"
    ) |>
    tibble::add_row(
      .template_name = "chr_table",
      .template_variable_type_dep = "chr",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}-target}}

```{{r}}
library(saros)
library(gt)
table <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype = 'chr_table_html', \n\t\tcrowd='target', \n\t\thide_for_crowd_if_valid_n_below = 0,\n\t\thide_for_crowd_if_category_n_below = 0,\n\t\thide_for_crowd_if_cell_n_below = 0, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(table)
if (isTRUE(sum(data_{.chapter_foldername}[[params$mesos_var]] == params$mesos_group, na.rm = TRUE) < saros::global_settings_get(fn_name = 'makeme')$hide_for_crowd_if_valid_n_below)) {{
  table <- data.frame()
  note_hidden <- saros::global_settings_get(fn_name = 'makeme')$translations$hidden_note
}}
if (nrow(table) > 0L) {{
  if (knitr::pandoc_to('docx')) knitr::kable(table) else gt::gt(table)
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ for `{{r}} params$mesos_group`.

:::


"
    )

  ##################################################################################################################################
  # For mesos using crowd_plots_as_tabset and txt_from_cat_mesos_plots
  .saros.env$default_chunk_templates_4 <-
    data.frame(
      .template_name = character(),
      .template_variable_type_dep = character(),
      .template_variable_type_indep = character(),
      .template = character()
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_plot_html', \n\t\tcrowd = c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)
txts <- saros::txt_from_cat_mesos_plots(plots)
saros::crowd_plots_as_tabset(plots, plot_type = 'cat_plot_html', save = parameters$save)
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.

:::

`{{r}} I(paste0(txts, collapse = ' '))`

"
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='cat_plot_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)
txts <- saros::txt_from_cat_mesos_plots(plots)
saros::crowd_plots_as_tabset(plots, plot_type = 'cat_plot_html', save = parameters$save)
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_.

:::

`{{r}} I(paste0(txts, collapse = ' '))`

"
    ) |>
    tibble::add_row(
      .template_name = "int_plot_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='int_plot_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)

saros::crowd_plots_as_tabset(plots, plot_type = 'int_plot_html', save = parameters$save)
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "int_plot_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
plots <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='int_plot_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)
saros::crowd_plots_as_tabset(plots, plot_type = 'int_plot_html', save = parameters$save)
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
tbls <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='cat_table_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(tbls)
if(!all(vapply(tbls, is.null, logical(1)))) {{
crowd_of <- c('target', 'others') # by the label of the crowd, which names its tab
names(crowd_of) <- unlist(saros::global_settings_get(fn_name = 'makeme')$translations[paste0('crowd_', crowd_of)])

lapply(names(tbls), function(.x) {{
  knitr::knit_child(text = c(
      '',
      '',
    '##### `r .x`',
    '',
    '```{{r}}',
    'library(gt)',
    'library(saros)',
    'nrange <- stringi::stri_c(\\'N = \\', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = crowd_of[[.x]]))',
    'link <- saros::make_link(data = tbls[[.x]])',
    'x <- I(paste0(c(nrange, link), collapse=\\', \\'))',
    'if (knitr::pandoc_to(\\'docx\\')) knitr::kable(tbls[[.x]]) else gt::gt(tbls[[.x]])',
    '```',
    '',
    '`r x`',
    ''
    ), envir = environment(), quiet = TRUE)
}}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
tbls <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype='cat_table_html', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(tbls)
if(!all(vapply(tbls, is.null, logical(1)))) {{
crowd_of <- c('target', 'others') # by the label of the crowd, which names its tab
names(crowd_of) <- unlist(saros::global_settings_get(fn_name = 'makeme')$translations[paste0('crowd_', crowd_of)])

  lapply(names(tbls), function(.x) {{
    knitr::knit_child(text = c(
        '',
        '',
      '##### `r .x`',
      '',
      '```{{r}}',
      'library(gt)',
      'library(saros)',
      'nrange <- stringi::stri_c(\\'N = \\', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\tcrowd = crowd_of[[.x]]))',
      'link <- saros::make_link(data = tbls[[.x]])',
      'x <- I(paste0(c(nrange, link), collapse=\\', \\'))',
      'if (knitr::pandoc_to(\\'docx\\')) knitr::kable(tbls[[.x]]) else gt::gt(tbls[[.x]])',
      '```',
      '',
      '`r x`',
      ''
      ), envir = environment(), quiet = TRUE)
  }}) |> unlist() |> cat(sep = '\\n')
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "chr_table",
      .template_variable_type_dep = "chr",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
library(gt)
tbl <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\ttype = 'chr_table_html', \n\tcrowd=c('target'),\n\thide_for_crowd_if_valid_n_below = 0,\n\thide_for_crowd_if_category_n_below = 0,\n\thide_for_crowd_if_cell_n_below = 0,\n\tmesos_var = params$mesos_var, \n\tmesos_group = params$mesos_group, \n\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(tbl)
if (isTRUE(sum(data_{.chapter_foldername}[[params$mesos_var]] == params$mesos_group, na.rm = TRUE) < saros::global_settings_get(fn_name = 'makeme')$hide_for_crowd_if_valid_n_below)) {{
  tbl <- data.frame()
  note_hidden <- saros::global_settings_get(fn_name = 'makeme')$translations$hidden_note
}}
if (nrow(tbl) > 0L) {{
  if (knitr::pandoc_to('docx')) knitr::kable(tbl) else gt::gt(tbl)
}}
```

`{{r}} note_hidden`

_{.variable_label_prefix_dep}_ for `{{r}} params$mesos_group`.

:::


"
    )

  ################################################################################
  # for a single crowd only, no mesos. Simplified
  .saros.env$default_chunk_templates_5 <-
    data.frame(
      .template_name = character(),
      .template_variable_type_dep = character(),
      .template_variable_type_indep = character(),
      .template = character()
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_cats_y={.max_chars_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, n_x={.n_indep}, n_cats_x={.n_cats_indep}, max_chars_cats_x={.max_chars_cats_indep}, max_chars_labels_x={.max_chars_labels_indep})}}
plot <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'cat_plot_html')
x <- saros::get_fig_title_suffix_from_ggplot(plot, save = parameters$save)
saros::girafe(ggobj = plot)
```

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_plot_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, max_chars_cats_y={.max_chars_cats_dep})}}
plot <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'cat_plot_html')
x <- saros::get_fig_title_suffix_from_ggplot(plot, save = parameters$save)
saros::girafe(ggobj = plot)
```

_{.variable_label_prefix_dep}_. `{{r}} x`.

:::

"
    ) |>
    tibble::add_row(
      .template_name = "int_plot_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
plot <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'int_plot_html')
x <- saros::get_fig_title_suffix_from_ggplot(plot, save = parameters$save)
saros::girafe(ggobj = plot)

```

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} x`.

:::

"
    ) |>
    tibble::add_row(
      .template_name = "int_plot_html",
      .template_variable_type_dep = "int;dbl",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
plot <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'int_plot_html')
x <- saros::get_fig_title_suffix_from_ggplot(plot, save = parameters$save)
saros::girafe(ggobj = plot)
```

_{.variable_label_prefix_dep}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
tbl <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}),  \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'cat_table_html')
nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\tindep = c({.variable_name_indep})))
link <- saros::make_link(data=tbl)
x <- I(paste0(c(nrange, link), collapse=', '))
if (knitr::pandoc_to('docx')) knitr::kable(tbl) else gt::gt(tbl)
```

_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "cat_table_html",
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
tbl <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'cat_table_html')
nrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep})))
link <- saros::make_link(data=tbl)
x <- I(paste0(c(nrange, link), collapse=', '))
if (knitr::pandoc_to('docx')) knitr::kable(tbl) else gt::gt(tbl)
```

_{.variable_label_prefix_dep}_. `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "chr_table",
      .template_variable_type_dep = "chr",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#tbl-{.chunk_name}}}

```{{r}}
tbl <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype = 'chr_table_html')
if (knitr::pandoc_to('docx')) knitr::kable(tbl) else gt::gt(tbl)
```

_{.variable_label_prefix_dep}_.

:::


"
    ) #|>

  #     tibble::add_row(.template_name = "sigtest_table_html",
  #                     .template =
  #                       "
  # ::: {{#tbl-{.chunk_name}}}
  #
  # ```{{r}}
  # {.obj_name} <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'sigtest_table_html')
  # gt::gt({.obj_name})
  # ```
  #
  # _Significance tests_.
  #
  # :::
  #
  #
  # ",
  #                     .template_variable_type_dep = "fct;ord;int;dbl",
  #                     .template_variable_type_indep = "fct;ord;int;dbl")

  ################################################################################
  # An index of each set of related questions, for a report on the whole data set
  .saros.env$default_chunk_templates_6 <-
    data.frame(
      .template_name = character(),
      .template_variable_type_dep = character(),
      .template_variable_type_indep = character(),
      .template = character()
    ) |>
    tibble::add_row(
      .template_name = "index_plot_html",
      .template_variable_type_dep = "fct;ord;int;dbl",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
index <- \n\tsaros::add_index(data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\treverse = c({.index_reverse}), \n\t\tlabel = r\"---[{.index_label}]---\")
plot <- \n\tsaros::makeme(data = index, \n\t\tdep = .index, \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'int_plot_html', \n\t\tinterval_label = 'mean')
x <- saros::get_fig_title_suffix_from_ggplot(plot, save = parameters$save)
saros::girafe(ggobj = plot)
```

_{.index_label}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} saros::index_note(index)` `{{r}} x`.

:::


"
    ) |>
    tibble::add_row(
      .template_name = "index_plot_html",
      .template_variable_type_dep = "fct;ord;int;dbl",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
index <- \n\tsaros::add_index(data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\treverse = c({.index_reverse}), \n\t\tlabel = r\"---[{.index_label}]---\")
plot <- \n\tsaros::makeme(data = index, \n\t\tdep = .index, \n\t\ttype = 'int_plot_html', \n\t\tinterval_label = 'mean')
x <- saros::get_fig_title_suffix_from_ggplot(plot, save = parameters$save)
saros::girafe(ggobj = plot)
```

_{.index_label}_. `{{r}} saros::index_note(index)` `{{r}} x`.

:::


"
    )

  ################################################################################
  # An index of each set of related questions, for a mesos report
  .saros.env$default_chunk_templates_7 <-
    data.frame(
      .template_name = character(),
      .template_variable_type_dep = character(),
      .template_variable_type_indep = character(),
      .template = character()
    ) |>
    tibble::add_row(
      .template_name = "index_plot_html",
      .template_variable_type_dep = "fct;ord;int;dbl",
      .template_variable_type_indep = "fct;ord",
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
index <- \n\tsaros::add_index(data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\treverse = c({.index_reverse}), \n\t\tlabel = r\"---[{.index_label}]---\")
plots <- \n\tsaros::makeme(data = index, \n\t\tdep = .index, \n\t\tindep = c({.variable_name_indep}), \n\t\ttype='int_plot_html', \n\t\tinterval_label = 'mean', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)

saros::crowd_plots_as_tabset(plots, plot_type = 'int_plot_html', save = parameters$save)
```

`{{r}} note_hidden`

_{.index_label}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} saros::index_note(index)`

:::


"
    ) |>
    tibble::add_row(
      .template_name = "index_plot_html",
      .template_variable_type_dep = "fct;ord;int;dbl",
      .template_variable_type_indep = NA_character_,
      .template = "
::: {{#fig-{.chunk_name}}}

```{{r}}
#| output: asis
#| panel: tabset
index <- \n\tsaros::add_index(data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\treverse = c({.index_reverse}), \n\t\tlabel = r\"---[{.index_label}]---\")
plots <- \n\tsaros::makeme(data = index, \n\t\tdep = .index, \n\t\ttype='int_plot_html', \n\t\tinterval_label = 'mean', \n\t\tcrowd=c('target', 'others'), \n\t\tsimplify_output = FALSE, \n\t\tmesos_var = params$mesos_var, \n\t\tmesos_group = params$mesos_group, \n\t\trecord_hidden = TRUE)
note_hidden <- saros::hidden_note(plots)

saros::crowd_plots_as_tabset(plots, plot_type = 'int_plot_html', save = parameters$save)
```

`{{r}} note_hidden`

_{.index_label}_. `{{r}} saros::index_note(index)`

:::


"
    )
}
