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
#> /tmp/RtmpYSS6uH/Administration
#> /tmp/RtmpYSS6uH/Administration/Application
#> /tmp/RtmpYSS6uH/Administration/Application/Call
#> /tmp/RtmpYSS6uH/Administration/Application/Formalities
#> /tmp/RtmpYSS6uH/Administration/Application/CVs
#> /tmp/RtmpYSS6uH/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpYSS6uH/Administration/Application/Application
#> /tmp/RtmpYSS6uH/Administration/Application/Pre-analysis
#> /tmp/RtmpYSS6uH/Administration/Application/For submission
#> /tmp/RtmpYSS6uH/Administration/Budget
#> /tmp/RtmpYSS6uH/Administration/Contracts and agreements
#> /tmp/RtmpYSS6uH/Administration/Invoices, accounting and receipts
#> /tmp/RtmpYSS6uH/Administration/Status reports
#> /tmp/RtmpYSS6uH/Administration/Logo and graphical materials
#> /tmp/RtmpYSS6uH/Administration/Internal meetings
#> /tmp/RtmpYSS6uH/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpYSS6uH/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpYSS6uH/Administration/Internal meetings/Minutes
#> /tmp/RtmpYSS6uH/Materials
#> /tmp/RtmpYSS6uH/Materials/Overall planning
#> /tmp/RtmpYSS6uH/Materials/Consent form
#> /tmp/RtmpYSS6uH/Materials/Ethical-GDPR approval
#> /tmp/RtmpYSS6uH/Materials/Survey questionnaires
#> /tmp/RtmpYSS6uH/Materials/Interview guides
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Staff
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Pupils
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Parents
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Researchers
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Leaders
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Teachers
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Principals
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Students
#> /tmp/RtmpYSS6uH/Materials/Interview guides/Population
#> /tmp/RtmpYSS6uH/Materials/Request of data from
#> /tmp/RtmpYSS6uH/Materials/Literature review-design
#> /tmp/RtmpYSS6uH/Materials/Intervention materials
#> /tmp/RtmpYSS6uH/Materials/Randomizing participants
#> /tmp/RtmpYSS6uH/Materials/Chapter overviews
#> /tmp/RtmpYSS6uH/Literature
#> /tmp/RtmpYSS6uH/Literature/Topic has policy relevance
#> /tmp/RtmpYSS6uH/Literature/Pure theory and framework
#> /tmp/RtmpYSS6uH/Literature/Similar empirical studies
#> /tmp/RtmpYSS6uH/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpYSS6uH/Literature/Relevant analytic methodology
#> /tmp/RtmpYSS6uH/Literature/Unprocessed (remove from here)
#> /tmp/RtmpYSS6uH/Data
#> /tmp/RtmpYSS6uH/Data/Population data
#> /tmp/RtmpYSS6uH/Data/Population data/Codebook
#> /tmp/RtmpYSS6uH/Data/Sampling frame
#> /tmp/RtmpYSS6uH/Data/Registry data
#> /tmp/RtmpYSS6uH/Data/Collected respondent lists
#> /tmp/RtmpYSS6uH/Data/Respondent list for survey system
#> /tmp/RtmpYSS6uH/Data/Downloaded response data
#> /tmp/RtmpYSS6uH/Data/Downloaded response data/Codebook
#> /tmp/RtmpYSS6uH/Data/Qualitative data
#> /tmp/RtmpYSS6uH/Data/Qualitative data/Interview recordings
#> /tmp/RtmpYSS6uH/Data/Qualitative data/Observational notes
#> /tmp/RtmpYSS6uH/Data/Text corpus
#> /tmp/RtmpYSS6uH/Data/PDF-reports
#> /tmp/RtmpYSS6uH/Data/Prepared data
#> /tmp/RtmpYSS6uH/Data/Prepared data/Codebooks
#> /tmp/RtmpYSS6uH/Saros_SSN
#> /tmp/RtmpYSS6uH/Saros_SSN/Scripts
#> /tmp/RtmpYSS6uH/Saros_SSN/Resources
#> /tmp/RtmpYSS6uH/Saros_SSN/Draft generations
#> /tmp/RtmpYSS6uH/Saros_SSN/Draft generations/main
#> /tmp/RtmpYSS6uH/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpYSS6uH/Saros_SSN/Drafts in editing
#> /tmp/RtmpYSS6uH/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpYSS6uH/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpYSS6uH/Saros_SSN/Completed drafts
#> /tmp/RtmpYSS6uH/Saros_SSN/Completed drafts/main
#> /tmp/RtmpYSS6uH/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpYSS6uH/Publications
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpYSS6uH/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpYSS6uH/Outreach
#> /tmp/RtmpYSS6uH/Outreach/Research conference presentation
#> /tmp/RtmpYSS6uH/Outreach/Research conference poster
#> /tmp/RtmpYSS6uH/Outreach/Stakeholders and reference group
#> /tmp/RtmpYSS6uH/Outreach/Stakeholders' communication channels
#> /tmp/RtmpYSS6uH/Outreach/Practitioners and special interest channels
#> /tmp/RtmpYSS6uH/Outreach/Public through mass media channels
#> /tmp/RtmpYSS6uH/Other
```
