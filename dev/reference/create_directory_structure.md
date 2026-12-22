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
#> /tmp/RtmpKwkSJd/Administration
#> /tmp/RtmpKwkSJd/Administration/Application
#> /tmp/RtmpKwkSJd/Administration/Application/Call
#> /tmp/RtmpKwkSJd/Administration/Application/Formalities
#> /tmp/RtmpKwkSJd/Administration/Application/CVs
#> /tmp/RtmpKwkSJd/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpKwkSJd/Administration/Application/Application
#> /tmp/RtmpKwkSJd/Administration/Application/Pre-analysis
#> /tmp/RtmpKwkSJd/Administration/Application/For submission
#> /tmp/RtmpKwkSJd/Administration/Budget
#> /tmp/RtmpKwkSJd/Administration/Contracts and agreements
#> /tmp/RtmpKwkSJd/Administration/Invoices, accounting and receipts
#> /tmp/RtmpKwkSJd/Administration/Status reports
#> /tmp/RtmpKwkSJd/Administration/Logo and graphical materials
#> /tmp/RtmpKwkSJd/Administration/Internal meetings
#> /tmp/RtmpKwkSJd/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpKwkSJd/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpKwkSJd/Administration/Internal meetings/Minutes
#> /tmp/RtmpKwkSJd/Materials
#> /tmp/RtmpKwkSJd/Materials/Overall planning
#> /tmp/RtmpKwkSJd/Materials/Consent form
#> /tmp/RtmpKwkSJd/Materials/Ethical-GDPR approval
#> /tmp/RtmpKwkSJd/Materials/Survey questionnaires
#> /tmp/RtmpKwkSJd/Materials/Interview guides
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Staff
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Pupils
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Parents
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Researchers
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Leaders
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Teachers
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Principals
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Students
#> /tmp/RtmpKwkSJd/Materials/Interview guides/Population
#> /tmp/RtmpKwkSJd/Materials/Request of data from
#> /tmp/RtmpKwkSJd/Materials/Literature review-design
#> /tmp/RtmpKwkSJd/Materials/Intervention materials
#> /tmp/RtmpKwkSJd/Materials/Randomizing participants
#> /tmp/RtmpKwkSJd/Materials/Chapter overviews
#> /tmp/RtmpKwkSJd/Literature
#> /tmp/RtmpKwkSJd/Literature/Topic has policy relevance
#> /tmp/RtmpKwkSJd/Literature/Pure theory and framework
#> /tmp/RtmpKwkSJd/Literature/Similar empirical studies
#> /tmp/RtmpKwkSJd/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpKwkSJd/Literature/Relevant analytic methodology
#> /tmp/RtmpKwkSJd/Literature/Unprocessed (remove from here)
#> /tmp/RtmpKwkSJd/Data
#> /tmp/RtmpKwkSJd/Data/Population data
#> /tmp/RtmpKwkSJd/Data/Population data/Codebook
#> /tmp/RtmpKwkSJd/Data/Sampling frame
#> /tmp/RtmpKwkSJd/Data/Registry data
#> /tmp/RtmpKwkSJd/Data/Collected respondent lists
#> /tmp/RtmpKwkSJd/Data/Respondent list for survey system
#> /tmp/RtmpKwkSJd/Data/Downloaded response data
#> /tmp/RtmpKwkSJd/Data/Downloaded response data/Codebook
#> /tmp/RtmpKwkSJd/Data/Qualitative data
#> /tmp/RtmpKwkSJd/Data/Qualitative data/Interview recordings
#> /tmp/RtmpKwkSJd/Data/Qualitative data/Observational notes
#> /tmp/RtmpKwkSJd/Data/Text corpus
#> /tmp/RtmpKwkSJd/Data/PDF-reports
#> /tmp/RtmpKwkSJd/Data/Prepared data
#> /tmp/RtmpKwkSJd/Data/Prepared data/Codebooks
#> /tmp/RtmpKwkSJd/Saros_SSN
#> /tmp/RtmpKwkSJd/Saros_SSN/Scripts
#> /tmp/RtmpKwkSJd/Saros_SSN/Resources
#> /tmp/RtmpKwkSJd/Saros_SSN/Draft generations
#> /tmp/RtmpKwkSJd/Saros_SSN/Draft generations/main
#> /tmp/RtmpKwkSJd/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpKwkSJd/Saros_SSN/Drafts in editing
#> /tmp/RtmpKwkSJd/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpKwkSJd/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpKwkSJd/Saros_SSN/Completed drafts
#> /tmp/RtmpKwkSJd/Saros_SSN/Completed drafts/main
#> /tmp/RtmpKwkSJd/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpKwkSJd/Publications
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpKwkSJd/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpKwkSJd/Outreach
#> /tmp/RtmpKwkSJd/Outreach/Research conference presentation
#> /tmp/RtmpKwkSJd/Outreach/Research conference poster
#> /tmp/RtmpKwkSJd/Outreach/Stakeholders and reference group
#> /tmp/RtmpKwkSJd/Outreach/Stakeholders' communication channels
#> /tmp/RtmpKwkSJd/Outreach/Practitioners and special interest channels
#> /tmp/RtmpKwkSJd/Outreach/Public through mass media channels
#> /tmp/RtmpKwkSJd/Other
```
