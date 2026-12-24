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
#> /tmp/RtmpZHAtr1/Administration
#> /tmp/RtmpZHAtr1/Administration/Application
#> /tmp/RtmpZHAtr1/Administration/Application/Call
#> /tmp/RtmpZHAtr1/Administration/Application/Formalities
#> /tmp/RtmpZHAtr1/Administration/Application/CVs
#> /tmp/RtmpZHAtr1/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpZHAtr1/Administration/Application/Application
#> /tmp/RtmpZHAtr1/Administration/Application/Pre-analysis
#> /tmp/RtmpZHAtr1/Administration/Application/For submission
#> /tmp/RtmpZHAtr1/Administration/Budget
#> /tmp/RtmpZHAtr1/Administration/Contracts and agreements
#> /tmp/RtmpZHAtr1/Administration/Invoices, accounting and receipts
#> /tmp/RtmpZHAtr1/Administration/Status reports
#> /tmp/RtmpZHAtr1/Administration/Logo and graphical materials
#> /tmp/RtmpZHAtr1/Administration/Internal meetings
#> /tmp/RtmpZHAtr1/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpZHAtr1/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpZHAtr1/Administration/Internal meetings/Minutes
#> /tmp/RtmpZHAtr1/Materials
#> /tmp/RtmpZHAtr1/Materials/Overall planning
#> /tmp/RtmpZHAtr1/Materials/Consent form
#> /tmp/RtmpZHAtr1/Materials/Ethical-GDPR approval
#> /tmp/RtmpZHAtr1/Materials/Survey questionnaires
#> /tmp/RtmpZHAtr1/Materials/Interview guides
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Staff
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Pupils
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Parents
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Researchers
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Leaders
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Teachers
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Principals
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Students
#> /tmp/RtmpZHAtr1/Materials/Interview guides/Population
#> /tmp/RtmpZHAtr1/Materials/Request of data from
#> /tmp/RtmpZHAtr1/Materials/Literature review-design
#> /tmp/RtmpZHAtr1/Materials/Intervention materials
#> /tmp/RtmpZHAtr1/Materials/Randomizing participants
#> /tmp/RtmpZHAtr1/Materials/Chapter overviews
#> /tmp/RtmpZHAtr1/Literature
#> /tmp/RtmpZHAtr1/Literature/Topic has policy relevance
#> /tmp/RtmpZHAtr1/Literature/Pure theory and framework
#> /tmp/RtmpZHAtr1/Literature/Similar empirical studies
#> /tmp/RtmpZHAtr1/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpZHAtr1/Literature/Relevant analytic methodology
#> /tmp/RtmpZHAtr1/Literature/Unprocessed (remove from here)
#> /tmp/RtmpZHAtr1/Data
#> /tmp/RtmpZHAtr1/Data/Population data
#> /tmp/RtmpZHAtr1/Data/Population data/Codebook
#> /tmp/RtmpZHAtr1/Data/Sampling frame
#> /tmp/RtmpZHAtr1/Data/Registry data
#> /tmp/RtmpZHAtr1/Data/Collected respondent lists
#> /tmp/RtmpZHAtr1/Data/Respondent list for survey system
#> /tmp/RtmpZHAtr1/Data/Downloaded response data
#> /tmp/RtmpZHAtr1/Data/Downloaded response data/Codebook
#> /tmp/RtmpZHAtr1/Data/Qualitative data
#> /tmp/RtmpZHAtr1/Data/Qualitative data/Interview recordings
#> /tmp/RtmpZHAtr1/Data/Qualitative data/Observational notes
#> /tmp/RtmpZHAtr1/Data/Text corpus
#> /tmp/RtmpZHAtr1/Data/PDF-reports
#> /tmp/RtmpZHAtr1/Data/Prepared data
#> /tmp/RtmpZHAtr1/Data/Prepared data/Codebooks
#> /tmp/RtmpZHAtr1/Saros_SSN
#> /tmp/RtmpZHAtr1/Saros_SSN/Scripts
#> /tmp/RtmpZHAtr1/Saros_SSN/Resources
#> /tmp/RtmpZHAtr1/Saros_SSN/Draft generations
#> /tmp/RtmpZHAtr1/Saros_SSN/Draft generations/main
#> /tmp/RtmpZHAtr1/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpZHAtr1/Saros_SSN/Drafts in editing
#> /tmp/RtmpZHAtr1/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpZHAtr1/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpZHAtr1/Saros_SSN/Completed drafts
#> /tmp/RtmpZHAtr1/Saros_SSN/Completed drafts/main
#> /tmp/RtmpZHAtr1/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpZHAtr1/Publications
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpZHAtr1/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpZHAtr1/Outreach
#> /tmp/RtmpZHAtr1/Outreach/Research conference presentation
#> /tmp/RtmpZHAtr1/Outreach/Research conference poster
#> /tmp/RtmpZHAtr1/Outreach/Stakeholders and reference group
#> /tmp/RtmpZHAtr1/Outreach/Stakeholders' communication channels
#> /tmp/RtmpZHAtr1/Outreach/Practitioners and special interest channels
#> /tmp/RtmpZHAtr1/Outreach/Public through mass media channels
#> /tmp/RtmpZHAtr1/Other
```
