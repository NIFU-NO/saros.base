# Read Default Arguments for [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md) from YAML-file

Read Default Arguments for
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
from YAML-file

## Usage

``` r
read_default_draft_report_args(path)
```

## Arguments

- path:

  `scalar<character>` // Required

  Path of the YAML-file to read. There is no default; pass an explicit
  path, e.g. the one given to
  [`write_default_draft_report_args()`](https://nifu-no.github.io/saros.base/dev/reference/write_default_draft_report_args.md).

## Value

The defaults as a `yaml`-object.

## Examples

``` r
tmpfile <- tempfile(fileext = ".yaml")
write_default_draft_report_args(path = tmpfile)
#> [1] "/tmp/RtmpRDHmzU/file1cf52bf84966.yaml"
read_default_draft_report_args(path = tmpfile)
#> $title
#> NULL
#> 
#> $authors
#> NULL
#> 
#> $authors_col
#> [1] "author"
#> 
#> $chapter_yaml_file
#> NULL
#> 
#> $chapter_qmd_start_section_filepath
#> NULL
#> 
#> $chapter_qmd_end_section_filepath
#> NULL
#> 
#> $index_filename
#> [1] "index"
#> 
#> $index_yaml_file
#> NULL
#> 
#> $index_qmd_start_section_filepath
#> NULL
#> 
#> $index_qmd_end_section_filepath
#> NULL
#> 
#> $report_filename
#> [1] "report"
#> 
#> $report_yaml_file
#> NULL
#> 
#> $report_qmd_start_section_filepath
#> NULL
#> 
#> $report_qmd_end_section_filepath
#> NULL
#> 
#> $report_includes_files
#> [1] FALSE
#> 
#> $ignore_heading_for_group
#> [1] ".template_name"       ".variable_type_dep"   ".variable_type_indep"
#> [4] ".variable_group_dep"  ".chapter_number"      "chapter"             
#> 
#> $replace_heading_for_group
#>                      chapter   .variable_label_suffix_dep 
#>            ".chapter_number"         ".variable_name_dep" 
#> .variable_label_suffix_indep 
#>       ".variable_name_indep" 
#> 
#> $prefix_heading_for_group
#> NULL
#> 
#> $suffix_heading_for_group
#> NULL
#> 
#> $glue_heading_for_group
#> NULL
#> 
#> $tabset_heading_for_group
#> NULL
#> 
#> $collapsible_heading_for_group
#> NULL
#> 
#> $all_collapsed
#> [1] TRUE
#> 
#> $section_labels
#>   cat_plot_html   int_plot_html index_plot_html  cat_table_html  int_table_html 
#>        "Figure"        "Figure"         "Index"         "Table"         "Table" 
#>       chr_table       .no_indep    .collapsible 
#>       "Answers"           "All"  "Show or hide" 
#> 
#> $chapter_setup_packages
#> [1] "saros" "gt"   
#> 
#> $chapter_setup_parameters
#> [1] TRUE
#> 
#> $format
#> [1] "html"
#> 
#> $require_common_categories
#> [1] TRUE
#> 
#> $combined_report
#> [1] TRUE
#> 
#> $write_qmd
#> [1] TRUE
#> 
#> $attach_chapter_dataset
#> [1] TRUE
#> 
#> $chapter_dataset
#> [1] "whole"   "chapter"
#> 
#> $display_rules
#> NULL
#> 
#> $auxiliary_variables
#> NULL
#> 
#> $serialized_format
#> [1] "rds"
#> 
#> $max_path_warning_threshold
#> [1] 260
#> 
#> $report_includes_prefix
#> [1] "{{< include \""
#> 
#> $report_includes_suffix
#> [1] "\" >}}"
#> 
#> $qmd_engine
#> [1] "recursion" "loop"     
#> 
#> $log_file
#> NULL
#> 
```
