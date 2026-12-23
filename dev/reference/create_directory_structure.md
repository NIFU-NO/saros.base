# Create a Pre-defined Directory Hierarchy on Disk

Create a Pre-defined Directory Hierarchy on Disk

## Usage

``` r
create_directory_structure(
  path,
  structure_path = system.file("templates", "_project_structure_en.yaml", package =
    "saros.base"),
  numbering_prefix = c("none", "max_local", "max_global"),
  numbering_inheritance = TRUE,
  word_separator = NULL,
  numbering_parent_child_separator = word_separator,
  numbering_name_separator = " ",
  case = c("asis", "sentence", "title", "lower", "upper", "snake"),
  replacement_list = c(project_initials = "SSN"),
  create = FALSE,
  count_existing_folders = NULL
)
```

## Arguments

- path:

  String, path to where to create the project files

- structure_path:

  String. Path to the YAML file that defines the folder structure.
  Defaults to system.file("templates", "\_project_structure_en.yaml").

- numbering_prefix:

  String. One of c("none", "max_local", "max_global").

- numbering_inheritance:

  Flag. Whether to inherit numbering from parent folder.

- word_separator:

  String. Replace separators between words in folder names. Defaults to
  NULL.

- numbering_parent_child_separator:

  String. Defaults to word_separator. Put between the number of a
  folder's parent and the number of the folder itself, so it is not used
  with `numbering_prefix = "none"` or `numbering_inheritance = FALSE`.

- numbering_name_separator:

  String. Separator between numbering part and name.

- case:

  String. One of c("asis", "sentence", "lower", "upper", "title",
  "snake"). `"sentence"` puts the first letter of a name in upper case
  and the rest in lower case, as
  [`stringr::str_to_sentence()`](https://stringr.tidyverse.org/reference/case.html)
  does; `"title"` does so for each word.

- replacement_list:

  named character vector. Each name in this vector will be replaced with
  its `"{{value}}"` in the structure_path file

- create:

  Flag. Whether to make the folders, and in
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  the R files of `r_files_out_path`. With `FALSE` nothing is written,
  and the path of each folder is listed instead.

- count_existing_folders:

  Removed in saros.base 2.x. It never had an effect: the numbering of
  the folders starts at 1, whatever is in `path`. A call that gives it
  stops, and says so.

## Value

No return value, called for side effects

## Examples

``` r
struct <- create_directory_structure(path = tempdir(), create = FALSE)
#> /tmp/Rtmp3GVzUU/Administration
#> /tmp/Rtmp3GVzUU/Administration/Application
#> /tmp/Rtmp3GVzUU/Administration/Application/Call
#> /tmp/Rtmp3GVzUU/Administration/Application/Formalities
#> /tmp/Rtmp3GVzUU/Administration/Application/CVs
#> /tmp/Rtmp3GVzUU/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp3GVzUU/Administration/Application/Application
#> /tmp/Rtmp3GVzUU/Administration/Application/Pre-analysis
#> /tmp/Rtmp3GVzUU/Administration/Application/For submission
#> /tmp/Rtmp3GVzUU/Administration/Budget
#> /tmp/Rtmp3GVzUU/Administration/Contracts and agreements
#> /tmp/Rtmp3GVzUU/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp3GVzUU/Administration/Status reports
#> /tmp/Rtmp3GVzUU/Administration/Logo and graphical materials
#> /tmp/Rtmp3GVzUU/Administration/Internal meetings
#> /tmp/Rtmp3GVzUU/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp3GVzUU/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp3GVzUU/Administration/Internal meetings/Minutes
#> /tmp/Rtmp3GVzUU/Materials
#> /tmp/Rtmp3GVzUU/Materials/Overall planning
#> /tmp/Rtmp3GVzUU/Materials/Consent form
#> /tmp/Rtmp3GVzUU/Materials/Ethical-GDPR approval
#> /tmp/Rtmp3GVzUU/Materials/Survey questionnaires
#> /tmp/Rtmp3GVzUU/Materials/Interview guides
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Staff
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Pupils
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Parents
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Researchers
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Leaders
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Teachers
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Principals
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Students
#> /tmp/Rtmp3GVzUU/Materials/Interview guides/Population
#> /tmp/Rtmp3GVzUU/Materials/Request of data from
#> /tmp/Rtmp3GVzUU/Materials/Literature review-design
#> /tmp/Rtmp3GVzUU/Materials/Intervention materials
#> /tmp/Rtmp3GVzUU/Materials/Randomizing participants
#> /tmp/Rtmp3GVzUU/Materials/Chapter overviews
#> /tmp/Rtmp3GVzUU/Literature
#> /tmp/Rtmp3GVzUU/Literature/Topic has policy relevance
#> /tmp/Rtmp3GVzUU/Literature/Pure theory and framework
#> /tmp/Rtmp3GVzUU/Literature/Similar empirical studies
#> /tmp/Rtmp3GVzUU/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp3GVzUU/Literature/Relevant analytic methodology
#> /tmp/Rtmp3GVzUU/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp3GVzUU/Data
#> /tmp/Rtmp3GVzUU/Data/Population data
#> /tmp/Rtmp3GVzUU/Data/Population data/Codebook
#> /tmp/Rtmp3GVzUU/Data/Sampling frame
#> /tmp/Rtmp3GVzUU/Data/Registry data
#> /tmp/Rtmp3GVzUU/Data/Collected respondent lists
#> /tmp/Rtmp3GVzUU/Data/Respondent list for survey system
#> /tmp/Rtmp3GVzUU/Data/Downloaded response data
#> /tmp/Rtmp3GVzUU/Data/Downloaded response data/Codebook
#> /tmp/Rtmp3GVzUU/Data/Qualitative data
#> /tmp/Rtmp3GVzUU/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp3GVzUU/Data/Qualitative data/Observational notes
#> /tmp/Rtmp3GVzUU/Data/Text corpus
#> /tmp/Rtmp3GVzUU/Data/PDF-reports
#> /tmp/Rtmp3GVzUU/Data/Prepared data
#> /tmp/Rtmp3GVzUU/Data/Prepared data/Codebooks
#> /tmp/Rtmp3GVzUU/Saros_SSN
#> /tmp/Rtmp3GVzUU/Saros_SSN/Scripts
#> /tmp/Rtmp3GVzUU/Saros_SSN/Resources
#> /tmp/Rtmp3GVzUU/Saros_SSN/Draft generations
#> /tmp/Rtmp3GVzUU/Saros_SSN/Draft generations/main
#> /tmp/Rtmp3GVzUU/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp3GVzUU/Saros_SSN/Drafts in editing
#> /tmp/Rtmp3GVzUU/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp3GVzUU/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp3GVzUU/Saros_SSN/Completed drafts
#> /tmp/Rtmp3GVzUU/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp3GVzUU/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp3GVzUU/Publications
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp3GVzUU/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp3GVzUU/Outreach
#> /tmp/Rtmp3GVzUU/Outreach/Research conference presentation
#> /tmp/Rtmp3GVzUU/Outreach/Research conference poster
#> /tmp/Rtmp3GVzUU/Outreach/Stakeholders and reference group
#> /tmp/Rtmp3GVzUU/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp3GVzUU/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp3GVzUU/Outreach/Public through mass media channels
#> /tmp/Rtmp3GVzUU/Other
```
