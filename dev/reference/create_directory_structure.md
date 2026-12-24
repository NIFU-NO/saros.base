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
#> /tmp/Rtmpc9rU2A/Administration
#> /tmp/Rtmpc9rU2A/Administration/Application
#> /tmp/Rtmpc9rU2A/Administration/Application/Call
#> /tmp/Rtmpc9rU2A/Administration/Application/Formalities
#> /tmp/Rtmpc9rU2A/Administration/Application/CVs
#> /tmp/Rtmpc9rU2A/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmpc9rU2A/Administration/Application/Application
#> /tmp/Rtmpc9rU2A/Administration/Application/Pre-analysis
#> /tmp/Rtmpc9rU2A/Administration/Application/For submission
#> /tmp/Rtmpc9rU2A/Administration/Budget
#> /tmp/Rtmpc9rU2A/Administration/Contracts and agreements
#> /tmp/Rtmpc9rU2A/Administration/Invoices, accounting and receipts
#> /tmp/Rtmpc9rU2A/Administration/Status reports
#> /tmp/Rtmpc9rU2A/Administration/Logo and graphical materials
#> /tmp/Rtmpc9rU2A/Administration/Internal meetings
#> /tmp/Rtmpc9rU2A/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmpc9rU2A/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmpc9rU2A/Administration/Internal meetings/Minutes
#> /tmp/Rtmpc9rU2A/Materials
#> /tmp/Rtmpc9rU2A/Materials/Overall planning
#> /tmp/Rtmpc9rU2A/Materials/Consent form
#> /tmp/Rtmpc9rU2A/Materials/Ethical-GDPR approval
#> /tmp/Rtmpc9rU2A/Materials/Survey questionnaires
#> /tmp/Rtmpc9rU2A/Materials/Interview guides
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Staff
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Pupils
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Parents
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Researchers
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Leaders
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Teachers
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Principals
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Students
#> /tmp/Rtmpc9rU2A/Materials/Interview guides/Population
#> /tmp/Rtmpc9rU2A/Materials/Request of data from
#> /tmp/Rtmpc9rU2A/Materials/Literature review-design
#> /tmp/Rtmpc9rU2A/Materials/Intervention materials
#> /tmp/Rtmpc9rU2A/Materials/Randomizing participants
#> /tmp/Rtmpc9rU2A/Materials/Chapter overviews
#> /tmp/Rtmpc9rU2A/Literature
#> /tmp/Rtmpc9rU2A/Literature/Topic has policy relevance
#> /tmp/Rtmpc9rU2A/Literature/Pure theory and framework
#> /tmp/Rtmpc9rU2A/Literature/Similar empirical studies
#> /tmp/Rtmpc9rU2A/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmpc9rU2A/Literature/Relevant analytic methodology
#> /tmp/Rtmpc9rU2A/Literature/Unprocessed (remove from here)
#> /tmp/Rtmpc9rU2A/Data
#> /tmp/Rtmpc9rU2A/Data/Population data
#> /tmp/Rtmpc9rU2A/Data/Population data/Codebook
#> /tmp/Rtmpc9rU2A/Data/Sampling frame
#> /tmp/Rtmpc9rU2A/Data/Registry data
#> /tmp/Rtmpc9rU2A/Data/Collected respondent lists
#> /tmp/Rtmpc9rU2A/Data/Respondent list for survey system
#> /tmp/Rtmpc9rU2A/Data/Downloaded response data
#> /tmp/Rtmpc9rU2A/Data/Downloaded response data/Codebook
#> /tmp/Rtmpc9rU2A/Data/Qualitative data
#> /tmp/Rtmpc9rU2A/Data/Qualitative data/Interview recordings
#> /tmp/Rtmpc9rU2A/Data/Qualitative data/Observational notes
#> /tmp/Rtmpc9rU2A/Data/Text corpus
#> /tmp/Rtmpc9rU2A/Data/PDF-reports
#> /tmp/Rtmpc9rU2A/Data/Prepared data
#> /tmp/Rtmpc9rU2A/Data/Prepared data/Codebooks
#> /tmp/Rtmpc9rU2A/Saros_SSN
#> /tmp/Rtmpc9rU2A/Saros_SSN/Scripts
#> /tmp/Rtmpc9rU2A/Saros_SSN/Resources
#> /tmp/Rtmpc9rU2A/Saros_SSN/Draft generations
#> /tmp/Rtmpc9rU2A/Saros_SSN/Draft generations/main
#> /tmp/Rtmpc9rU2A/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmpc9rU2A/Saros_SSN/Drafts in editing
#> /tmp/Rtmpc9rU2A/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmpc9rU2A/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmpc9rU2A/Saros_SSN/Completed drafts
#> /tmp/Rtmpc9rU2A/Saros_SSN/Completed drafts/main
#> /tmp/Rtmpc9rU2A/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmpc9rU2A/Publications
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmpc9rU2A/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmpc9rU2A/Outreach
#> /tmp/Rtmpc9rU2A/Outreach/Research conference presentation
#> /tmp/Rtmpc9rU2A/Outreach/Research conference poster
#> /tmp/Rtmpc9rU2A/Outreach/Stakeholders and reference group
#> /tmp/Rtmpc9rU2A/Outreach/Stakeholders' communication channels
#> /tmp/Rtmpc9rU2A/Outreach/Practitioners and special interest channels
#> /tmp/Rtmpc9rU2A/Outreach/Public through mass media channels
#> /tmp/Rtmpc9rU2A/Other
```
