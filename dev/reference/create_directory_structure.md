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
#> /tmp/Rtmp2YrMWv/Administration
#> /tmp/Rtmp2YrMWv/Administration/Application
#> /tmp/Rtmp2YrMWv/Administration/Application/Call
#> /tmp/Rtmp2YrMWv/Administration/Application/Formalities
#> /tmp/Rtmp2YrMWv/Administration/Application/CVs
#> /tmp/Rtmp2YrMWv/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp2YrMWv/Administration/Application/Application
#> /tmp/Rtmp2YrMWv/Administration/Application/Pre-analysis
#> /tmp/Rtmp2YrMWv/Administration/Application/For submission
#> /tmp/Rtmp2YrMWv/Administration/Budget
#> /tmp/Rtmp2YrMWv/Administration/Contracts and agreements
#> /tmp/Rtmp2YrMWv/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp2YrMWv/Administration/Status reports
#> /tmp/Rtmp2YrMWv/Administration/Logo and graphical materials
#> /tmp/Rtmp2YrMWv/Administration/Internal meetings
#> /tmp/Rtmp2YrMWv/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp2YrMWv/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp2YrMWv/Administration/Internal meetings/Minutes
#> /tmp/Rtmp2YrMWv/Materials
#> /tmp/Rtmp2YrMWv/Materials/Overall planning
#> /tmp/Rtmp2YrMWv/Materials/Consent form
#> /tmp/Rtmp2YrMWv/Materials/Ethical-GDPR approval
#> /tmp/Rtmp2YrMWv/Materials/Survey questionnaires
#> /tmp/Rtmp2YrMWv/Materials/Interview guides
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Staff
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Pupils
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Parents
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Researchers
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Leaders
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Teachers
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Principals
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Students
#> /tmp/Rtmp2YrMWv/Materials/Interview guides/Population
#> /tmp/Rtmp2YrMWv/Materials/Request of data from
#> /tmp/Rtmp2YrMWv/Materials/Literature review-design
#> /tmp/Rtmp2YrMWv/Materials/Intervention materials
#> /tmp/Rtmp2YrMWv/Materials/Randomizing participants
#> /tmp/Rtmp2YrMWv/Materials/Chapter overviews
#> /tmp/Rtmp2YrMWv/Literature
#> /tmp/Rtmp2YrMWv/Literature/Topic has policy relevance
#> /tmp/Rtmp2YrMWv/Literature/Pure theory and framework
#> /tmp/Rtmp2YrMWv/Literature/Similar empirical studies
#> /tmp/Rtmp2YrMWv/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp2YrMWv/Literature/Relevant analytic methodology
#> /tmp/Rtmp2YrMWv/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp2YrMWv/Data
#> /tmp/Rtmp2YrMWv/Data/Population data
#> /tmp/Rtmp2YrMWv/Data/Population data/Codebook
#> /tmp/Rtmp2YrMWv/Data/Sampling frame
#> /tmp/Rtmp2YrMWv/Data/Registry data
#> /tmp/Rtmp2YrMWv/Data/Collected respondent lists
#> /tmp/Rtmp2YrMWv/Data/Respondent list for survey system
#> /tmp/Rtmp2YrMWv/Data/Downloaded response data
#> /tmp/Rtmp2YrMWv/Data/Downloaded response data/Codebook
#> /tmp/Rtmp2YrMWv/Data/Qualitative data
#> /tmp/Rtmp2YrMWv/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp2YrMWv/Data/Qualitative data/Observational notes
#> /tmp/Rtmp2YrMWv/Data/Text corpus
#> /tmp/Rtmp2YrMWv/Data/PDF-reports
#> /tmp/Rtmp2YrMWv/Data/Prepared data
#> /tmp/Rtmp2YrMWv/Data/Prepared data/Codebooks
#> /tmp/Rtmp2YrMWv/Saros_SSN
#> /tmp/Rtmp2YrMWv/Saros_SSN/Scripts
#> /tmp/Rtmp2YrMWv/Saros_SSN/Resources
#> /tmp/Rtmp2YrMWv/Saros_SSN/Draft generations
#> /tmp/Rtmp2YrMWv/Saros_SSN/Draft generations/main
#> /tmp/Rtmp2YrMWv/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp2YrMWv/Saros_SSN/Drafts in editing
#> /tmp/Rtmp2YrMWv/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp2YrMWv/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp2YrMWv/Saros_SSN/Completed drafts
#> /tmp/Rtmp2YrMWv/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp2YrMWv/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp2YrMWv/Publications
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp2YrMWv/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp2YrMWv/Outreach
#> /tmp/Rtmp2YrMWv/Outreach/Research conference presentation
#> /tmp/Rtmp2YrMWv/Outreach/Research conference poster
#> /tmp/Rtmp2YrMWv/Outreach/Stakeholders and reference group
#> /tmp/Rtmp2YrMWv/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp2YrMWv/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp2YrMWv/Outreach/Public through mass media channels
#> /tmp/Rtmp2YrMWv/Other
```
