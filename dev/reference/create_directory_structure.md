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
#> /tmp/RtmpDFaMME/Administration
#> /tmp/RtmpDFaMME/Administration/Application
#> /tmp/RtmpDFaMME/Administration/Application/Call
#> /tmp/RtmpDFaMME/Administration/Application/Formalities
#> /tmp/RtmpDFaMME/Administration/Application/CVs
#> /tmp/RtmpDFaMME/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpDFaMME/Administration/Application/Application
#> /tmp/RtmpDFaMME/Administration/Application/Pre-analysis
#> /tmp/RtmpDFaMME/Administration/Application/For submission
#> /tmp/RtmpDFaMME/Administration/Budget
#> /tmp/RtmpDFaMME/Administration/Contracts and agreements
#> /tmp/RtmpDFaMME/Administration/Invoices, accounting and receipts
#> /tmp/RtmpDFaMME/Administration/Status reports
#> /tmp/RtmpDFaMME/Administration/Logo and graphical materials
#> /tmp/RtmpDFaMME/Administration/Internal meetings
#> /tmp/RtmpDFaMME/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpDFaMME/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpDFaMME/Administration/Internal meetings/Minutes
#> /tmp/RtmpDFaMME/Materials
#> /tmp/RtmpDFaMME/Materials/Overall planning
#> /tmp/RtmpDFaMME/Materials/Consent form
#> /tmp/RtmpDFaMME/Materials/Ethical-GDPR approval
#> /tmp/RtmpDFaMME/Materials/Survey questionnaires
#> /tmp/RtmpDFaMME/Materials/Interview guides
#> /tmp/RtmpDFaMME/Materials/Interview guides/Staff
#> /tmp/RtmpDFaMME/Materials/Interview guides/Pupils
#> /tmp/RtmpDFaMME/Materials/Interview guides/Parents
#> /tmp/RtmpDFaMME/Materials/Interview guides/Researchers
#> /tmp/RtmpDFaMME/Materials/Interview guides/Leaders
#> /tmp/RtmpDFaMME/Materials/Interview guides/Teachers
#> /tmp/RtmpDFaMME/Materials/Interview guides/Principals
#> /tmp/RtmpDFaMME/Materials/Interview guides/Students
#> /tmp/RtmpDFaMME/Materials/Interview guides/Population
#> /tmp/RtmpDFaMME/Materials/Request of data from
#> /tmp/RtmpDFaMME/Materials/Literature review-design
#> /tmp/RtmpDFaMME/Materials/Intervention materials
#> /tmp/RtmpDFaMME/Materials/Randomizing participants
#> /tmp/RtmpDFaMME/Materials/Chapter overviews
#> /tmp/RtmpDFaMME/Literature
#> /tmp/RtmpDFaMME/Literature/Topic has policy relevance
#> /tmp/RtmpDFaMME/Literature/Pure theory and framework
#> /tmp/RtmpDFaMME/Literature/Similar empirical studies
#> /tmp/RtmpDFaMME/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpDFaMME/Literature/Relevant analytic methodology
#> /tmp/RtmpDFaMME/Literature/Unprocessed (remove from here)
#> /tmp/RtmpDFaMME/Data
#> /tmp/RtmpDFaMME/Data/Population data
#> /tmp/RtmpDFaMME/Data/Population data/Codebook
#> /tmp/RtmpDFaMME/Data/Sampling frame
#> /tmp/RtmpDFaMME/Data/Registry data
#> /tmp/RtmpDFaMME/Data/Collected respondent lists
#> /tmp/RtmpDFaMME/Data/Respondent list for survey system
#> /tmp/RtmpDFaMME/Data/Downloaded response data
#> /tmp/RtmpDFaMME/Data/Downloaded response data/Codebook
#> /tmp/RtmpDFaMME/Data/Qualitative data
#> /tmp/RtmpDFaMME/Data/Qualitative data/Interview recordings
#> /tmp/RtmpDFaMME/Data/Qualitative data/Observational notes
#> /tmp/RtmpDFaMME/Data/Text corpus
#> /tmp/RtmpDFaMME/Data/PDF-reports
#> /tmp/RtmpDFaMME/Data/Prepared data
#> /tmp/RtmpDFaMME/Data/Prepared data/Codebooks
#> /tmp/RtmpDFaMME/Saros_SSN
#> /tmp/RtmpDFaMME/Saros_SSN/Scripts
#> /tmp/RtmpDFaMME/Saros_SSN/Resources
#> /tmp/RtmpDFaMME/Saros_SSN/Draft generations
#> /tmp/RtmpDFaMME/Saros_SSN/Draft generations/main
#> /tmp/RtmpDFaMME/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpDFaMME/Saros_SSN/Drafts in editing
#> /tmp/RtmpDFaMME/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpDFaMME/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpDFaMME/Saros_SSN/Completed drafts
#> /tmp/RtmpDFaMME/Saros_SSN/Completed drafts/main
#> /tmp/RtmpDFaMME/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpDFaMME/Publications
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpDFaMME/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpDFaMME/Outreach
#> /tmp/RtmpDFaMME/Outreach/Research conference presentation
#> /tmp/RtmpDFaMME/Outreach/Research conference poster
#> /tmp/RtmpDFaMME/Outreach/Stakeholders and reference group
#> /tmp/RtmpDFaMME/Outreach/Stakeholders' communication channels
#> /tmp/RtmpDFaMME/Outreach/Practitioners and special interest channels
#> /tmp/RtmpDFaMME/Outreach/Public through mass media channels
#> /tmp/RtmpDFaMME/Other
```
