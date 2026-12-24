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
#> /tmp/RtmpitHx75/Administration
#> /tmp/RtmpitHx75/Administration/Application
#> /tmp/RtmpitHx75/Administration/Application/Call
#> /tmp/RtmpitHx75/Administration/Application/Formalities
#> /tmp/RtmpitHx75/Administration/Application/CVs
#> /tmp/RtmpitHx75/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpitHx75/Administration/Application/Application
#> /tmp/RtmpitHx75/Administration/Application/Pre-analysis
#> /tmp/RtmpitHx75/Administration/Application/For submission
#> /tmp/RtmpitHx75/Administration/Budget
#> /tmp/RtmpitHx75/Administration/Contracts and agreements
#> /tmp/RtmpitHx75/Administration/Invoices, accounting and receipts
#> /tmp/RtmpitHx75/Administration/Status reports
#> /tmp/RtmpitHx75/Administration/Logo and graphical materials
#> /tmp/RtmpitHx75/Administration/Internal meetings
#> /tmp/RtmpitHx75/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpitHx75/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpitHx75/Administration/Internal meetings/Minutes
#> /tmp/RtmpitHx75/Materials
#> /tmp/RtmpitHx75/Materials/Overall planning
#> /tmp/RtmpitHx75/Materials/Consent form
#> /tmp/RtmpitHx75/Materials/Ethical-GDPR approval
#> /tmp/RtmpitHx75/Materials/Survey questionnaires
#> /tmp/RtmpitHx75/Materials/Interview guides
#> /tmp/RtmpitHx75/Materials/Interview guides/Staff
#> /tmp/RtmpitHx75/Materials/Interview guides/Pupils
#> /tmp/RtmpitHx75/Materials/Interview guides/Parents
#> /tmp/RtmpitHx75/Materials/Interview guides/Researchers
#> /tmp/RtmpitHx75/Materials/Interview guides/Leaders
#> /tmp/RtmpitHx75/Materials/Interview guides/Teachers
#> /tmp/RtmpitHx75/Materials/Interview guides/Principals
#> /tmp/RtmpitHx75/Materials/Interview guides/Students
#> /tmp/RtmpitHx75/Materials/Interview guides/Population
#> /tmp/RtmpitHx75/Materials/Request of data from
#> /tmp/RtmpitHx75/Materials/Literature review-design
#> /tmp/RtmpitHx75/Materials/Intervention materials
#> /tmp/RtmpitHx75/Materials/Randomizing participants
#> /tmp/RtmpitHx75/Materials/Chapter overviews
#> /tmp/RtmpitHx75/Literature
#> /tmp/RtmpitHx75/Literature/Topic has policy relevance
#> /tmp/RtmpitHx75/Literature/Pure theory and framework
#> /tmp/RtmpitHx75/Literature/Similar empirical studies
#> /tmp/RtmpitHx75/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpitHx75/Literature/Relevant analytic methodology
#> /tmp/RtmpitHx75/Literature/Unprocessed (remove from here)
#> /tmp/RtmpitHx75/Data
#> /tmp/RtmpitHx75/Data/Population data
#> /tmp/RtmpitHx75/Data/Population data/Codebook
#> /tmp/RtmpitHx75/Data/Sampling frame
#> /tmp/RtmpitHx75/Data/Registry data
#> /tmp/RtmpitHx75/Data/Collected respondent lists
#> /tmp/RtmpitHx75/Data/Respondent list for survey system
#> /tmp/RtmpitHx75/Data/Downloaded response data
#> /tmp/RtmpitHx75/Data/Downloaded response data/Codebook
#> /tmp/RtmpitHx75/Data/Qualitative data
#> /tmp/RtmpitHx75/Data/Qualitative data/Interview recordings
#> /tmp/RtmpitHx75/Data/Qualitative data/Observational notes
#> /tmp/RtmpitHx75/Data/Text corpus
#> /tmp/RtmpitHx75/Data/PDF-reports
#> /tmp/RtmpitHx75/Data/Prepared data
#> /tmp/RtmpitHx75/Data/Prepared data/Codebooks
#> /tmp/RtmpitHx75/Saros_SSN
#> /tmp/RtmpitHx75/Saros_SSN/Scripts
#> /tmp/RtmpitHx75/Saros_SSN/Resources
#> /tmp/RtmpitHx75/Saros_SSN/Draft generations
#> /tmp/RtmpitHx75/Saros_SSN/Draft generations/main
#> /tmp/RtmpitHx75/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpitHx75/Saros_SSN/Drafts in editing
#> /tmp/RtmpitHx75/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpitHx75/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpitHx75/Saros_SSN/Completed drafts
#> /tmp/RtmpitHx75/Saros_SSN/Completed drafts/main
#> /tmp/RtmpitHx75/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpitHx75/Publications
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpitHx75/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpitHx75/Outreach
#> /tmp/RtmpitHx75/Outreach/Research conference presentation
#> /tmp/RtmpitHx75/Outreach/Research conference poster
#> /tmp/RtmpitHx75/Outreach/Stakeholders and reference group
#> /tmp/RtmpitHx75/Outreach/Stakeholders' communication channels
#> /tmp/RtmpitHx75/Outreach/Practitioners and special interest channels
#> /tmp/RtmpitHx75/Outreach/Public through mass media channels
#> /tmp/RtmpitHx75/Other
```
