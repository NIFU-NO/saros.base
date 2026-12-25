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
#> /tmp/RtmpDVdo5L/Administration
#> /tmp/RtmpDVdo5L/Administration/Application
#> /tmp/RtmpDVdo5L/Administration/Application/Call
#> /tmp/RtmpDVdo5L/Administration/Application/Formalities
#> /tmp/RtmpDVdo5L/Administration/Application/CVs
#> /tmp/RtmpDVdo5L/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpDVdo5L/Administration/Application/Application
#> /tmp/RtmpDVdo5L/Administration/Application/Pre-analysis
#> /tmp/RtmpDVdo5L/Administration/Application/For submission
#> /tmp/RtmpDVdo5L/Administration/Budget
#> /tmp/RtmpDVdo5L/Administration/Contracts and agreements
#> /tmp/RtmpDVdo5L/Administration/Invoices, accounting and receipts
#> /tmp/RtmpDVdo5L/Administration/Status reports
#> /tmp/RtmpDVdo5L/Administration/Logo and graphical materials
#> /tmp/RtmpDVdo5L/Administration/Internal meetings
#> /tmp/RtmpDVdo5L/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpDVdo5L/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpDVdo5L/Administration/Internal meetings/Minutes
#> /tmp/RtmpDVdo5L/Materials
#> /tmp/RtmpDVdo5L/Materials/Overall planning
#> /tmp/RtmpDVdo5L/Materials/Consent form
#> /tmp/RtmpDVdo5L/Materials/Ethical-GDPR approval
#> /tmp/RtmpDVdo5L/Materials/Survey questionnaires
#> /tmp/RtmpDVdo5L/Materials/Interview guides
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Staff
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Pupils
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Parents
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Researchers
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Leaders
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Teachers
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Principals
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Students
#> /tmp/RtmpDVdo5L/Materials/Interview guides/Population
#> /tmp/RtmpDVdo5L/Materials/Request of data from
#> /tmp/RtmpDVdo5L/Materials/Literature review-design
#> /tmp/RtmpDVdo5L/Materials/Intervention materials
#> /tmp/RtmpDVdo5L/Materials/Randomizing participants
#> /tmp/RtmpDVdo5L/Materials/Chapter overviews
#> /tmp/RtmpDVdo5L/Literature
#> /tmp/RtmpDVdo5L/Literature/Topic has policy relevance
#> /tmp/RtmpDVdo5L/Literature/Pure theory and framework
#> /tmp/RtmpDVdo5L/Literature/Similar empirical studies
#> /tmp/RtmpDVdo5L/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpDVdo5L/Literature/Relevant analytic methodology
#> /tmp/RtmpDVdo5L/Literature/Unprocessed (remove from here)
#> /tmp/RtmpDVdo5L/Data
#> /tmp/RtmpDVdo5L/Data/Population data
#> /tmp/RtmpDVdo5L/Data/Population data/Codebook
#> /tmp/RtmpDVdo5L/Data/Sampling frame
#> /tmp/RtmpDVdo5L/Data/Registry data
#> /tmp/RtmpDVdo5L/Data/Collected respondent lists
#> /tmp/RtmpDVdo5L/Data/Respondent list for survey system
#> /tmp/RtmpDVdo5L/Data/Downloaded response data
#> /tmp/RtmpDVdo5L/Data/Downloaded response data/Codebook
#> /tmp/RtmpDVdo5L/Data/Qualitative data
#> /tmp/RtmpDVdo5L/Data/Qualitative data/Interview recordings
#> /tmp/RtmpDVdo5L/Data/Qualitative data/Observational notes
#> /tmp/RtmpDVdo5L/Data/Text corpus
#> /tmp/RtmpDVdo5L/Data/PDF-reports
#> /tmp/RtmpDVdo5L/Data/Prepared data
#> /tmp/RtmpDVdo5L/Data/Prepared data/Codebooks
#> /tmp/RtmpDVdo5L/Saros_SSN
#> /tmp/RtmpDVdo5L/Saros_SSN/Scripts
#> /tmp/RtmpDVdo5L/Saros_SSN/Resources
#> /tmp/RtmpDVdo5L/Saros_SSN/Draft generations
#> /tmp/RtmpDVdo5L/Saros_SSN/Draft generations/main
#> /tmp/RtmpDVdo5L/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpDVdo5L/Saros_SSN/Drafts in editing
#> /tmp/RtmpDVdo5L/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpDVdo5L/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpDVdo5L/Saros_SSN/Completed drafts
#> /tmp/RtmpDVdo5L/Saros_SSN/Completed drafts/main
#> /tmp/RtmpDVdo5L/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpDVdo5L/Publications
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpDVdo5L/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpDVdo5L/Outreach
#> /tmp/RtmpDVdo5L/Outreach/Research conference presentation
#> /tmp/RtmpDVdo5L/Outreach/Research conference poster
#> /tmp/RtmpDVdo5L/Outreach/Stakeholders and reference group
#> /tmp/RtmpDVdo5L/Outreach/Stakeholders' communication channels
#> /tmp/RtmpDVdo5L/Outreach/Practitioners and special interest channels
#> /tmp/RtmpDVdo5L/Outreach/Public through mass media channels
#> /tmp/RtmpDVdo5L/Other
```
