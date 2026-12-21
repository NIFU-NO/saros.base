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
#> /tmp/RtmpQehsg7/Administration
#> /tmp/RtmpQehsg7/Administration/Application
#> /tmp/RtmpQehsg7/Administration/Application/Call
#> /tmp/RtmpQehsg7/Administration/Application/Formalities
#> /tmp/RtmpQehsg7/Administration/Application/CVs
#> /tmp/RtmpQehsg7/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpQehsg7/Administration/Application/Application
#> /tmp/RtmpQehsg7/Administration/Application/Pre-analysis
#> /tmp/RtmpQehsg7/Administration/Application/For submission
#> /tmp/RtmpQehsg7/Administration/Budget
#> /tmp/RtmpQehsg7/Administration/Contracts and agreements
#> /tmp/RtmpQehsg7/Administration/Invoices, accounting and receipts
#> /tmp/RtmpQehsg7/Administration/Status reports
#> /tmp/RtmpQehsg7/Administration/Logo and graphical materials
#> /tmp/RtmpQehsg7/Administration/Internal meetings
#> /tmp/RtmpQehsg7/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpQehsg7/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpQehsg7/Administration/Internal meetings/Minutes
#> /tmp/RtmpQehsg7/Materials
#> /tmp/RtmpQehsg7/Materials/Overall planning
#> /tmp/RtmpQehsg7/Materials/Consent form
#> /tmp/RtmpQehsg7/Materials/Ethical-GDPR approval
#> /tmp/RtmpQehsg7/Materials/Survey questionnaires
#> /tmp/RtmpQehsg7/Materials/Interview guides
#> /tmp/RtmpQehsg7/Materials/Interview guides/Staff
#> /tmp/RtmpQehsg7/Materials/Interview guides/Pupils
#> /tmp/RtmpQehsg7/Materials/Interview guides/Parents
#> /tmp/RtmpQehsg7/Materials/Interview guides/Researchers
#> /tmp/RtmpQehsg7/Materials/Interview guides/Leaders
#> /tmp/RtmpQehsg7/Materials/Interview guides/Teachers
#> /tmp/RtmpQehsg7/Materials/Interview guides/Principals
#> /tmp/RtmpQehsg7/Materials/Interview guides/Students
#> /tmp/RtmpQehsg7/Materials/Interview guides/Population
#> /tmp/RtmpQehsg7/Materials/Request of data from
#> /tmp/RtmpQehsg7/Materials/Literature review-design
#> /tmp/RtmpQehsg7/Materials/Intervention materials
#> /tmp/RtmpQehsg7/Materials/Randomizing participants
#> /tmp/RtmpQehsg7/Materials/Chapter overviews
#> /tmp/RtmpQehsg7/Literature
#> /tmp/RtmpQehsg7/Literature/Topic has policy relevance
#> /tmp/RtmpQehsg7/Literature/Pure theory and framework
#> /tmp/RtmpQehsg7/Literature/Similar empirical studies
#> /tmp/RtmpQehsg7/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpQehsg7/Literature/Relevant analytic methodology
#> /tmp/RtmpQehsg7/Literature/Unprocessed (remove from here)
#> /tmp/RtmpQehsg7/Data
#> /tmp/RtmpQehsg7/Data/Population data
#> /tmp/RtmpQehsg7/Data/Population data/Codebook
#> /tmp/RtmpQehsg7/Data/Sampling frame
#> /tmp/RtmpQehsg7/Data/Registry data
#> /tmp/RtmpQehsg7/Data/Collected respondent lists
#> /tmp/RtmpQehsg7/Data/Respondent list for survey system
#> /tmp/RtmpQehsg7/Data/Downloaded response data
#> /tmp/RtmpQehsg7/Data/Downloaded response data/Codebook
#> /tmp/RtmpQehsg7/Data/Qualitative data
#> /tmp/RtmpQehsg7/Data/Qualitative data/Interview recordings
#> /tmp/RtmpQehsg7/Data/Qualitative data/Observational notes
#> /tmp/RtmpQehsg7/Data/Text corpus
#> /tmp/RtmpQehsg7/Data/PDF-reports
#> /tmp/RtmpQehsg7/Data/Prepared data
#> /tmp/RtmpQehsg7/Data/Prepared data/Codebooks
#> /tmp/RtmpQehsg7/Saros_SSN
#> /tmp/RtmpQehsg7/Saros_SSN/Scripts
#> /tmp/RtmpQehsg7/Saros_SSN/Resources
#> /tmp/RtmpQehsg7/Saros_SSN/Draft generations
#> /tmp/RtmpQehsg7/Saros_SSN/Draft generations/main
#> /tmp/RtmpQehsg7/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpQehsg7/Saros_SSN/Drafts in editing
#> /tmp/RtmpQehsg7/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpQehsg7/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpQehsg7/Saros_SSN/Completed drafts
#> /tmp/RtmpQehsg7/Saros_SSN/Completed drafts/main
#> /tmp/RtmpQehsg7/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpQehsg7/Publications
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpQehsg7/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpQehsg7/Outreach
#> /tmp/RtmpQehsg7/Outreach/Research conference presentation
#> /tmp/RtmpQehsg7/Outreach/Research conference poster
#> /tmp/RtmpQehsg7/Outreach/Stakeholders and reference group
#> /tmp/RtmpQehsg7/Outreach/Stakeholders' communication channels
#> /tmp/RtmpQehsg7/Outreach/Practitioners and special interest channels
#> /tmp/RtmpQehsg7/Outreach/Public through mass media channels
#> /tmp/RtmpQehsg7/Other
```
