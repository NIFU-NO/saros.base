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
#> /tmp/RtmpTAxT46/Administration
#> /tmp/RtmpTAxT46/Administration/Application
#> /tmp/RtmpTAxT46/Administration/Application/Call
#> /tmp/RtmpTAxT46/Administration/Application/Formalities
#> /tmp/RtmpTAxT46/Administration/Application/CVs
#> /tmp/RtmpTAxT46/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpTAxT46/Administration/Application/Application
#> /tmp/RtmpTAxT46/Administration/Application/Pre-analysis
#> /tmp/RtmpTAxT46/Administration/Application/For submission
#> /tmp/RtmpTAxT46/Administration/Budget
#> /tmp/RtmpTAxT46/Administration/Contracts and agreements
#> /tmp/RtmpTAxT46/Administration/Invoices, accounting and receipts
#> /tmp/RtmpTAxT46/Administration/Status reports
#> /tmp/RtmpTAxT46/Administration/Logo and graphical materials
#> /tmp/RtmpTAxT46/Administration/Internal meetings
#> /tmp/RtmpTAxT46/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpTAxT46/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpTAxT46/Administration/Internal meetings/Minutes
#> /tmp/RtmpTAxT46/Materials
#> /tmp/RtmpTAxT46/Materials/Overall planning
#> /tmp/RtmpTAxT46/Materials/Consent form
#> /tmp/RtmpTAxT46/Materials/Ethical-GDPR approval
#> /tmp/RtmpTAxT46/Materials/Survey questionnaires
#> /tmp/RtmpTAxT46/Materials/Interview guides
#> /tmp/RtmpTAxT46/Materials/Interview guides/Staff
#> /tmp/RtmpTAxT46/Materials/Interview guides/Pupils
#> /tmp/RtmpTAxT46/Materials/Interview guides/Parents
#> /tmp/RtmpTAxT46/Materials/Interview guides/Researchers
#> /tmp/RtmpTAxT46/Materials/Interview guides/Leaders
#> /tmp/RtmpTAxT46/Materials/Interview guides/Teachers
#> /tmp/RtmpTAxT46/Materials/Interview guides/Principals
#> /tmp/RtmpTAxT46/Materials/Interview guides/Students
#> /tmp/RtmpTAxT46/Materials/Interview guides/Population
#> /tmp/RtmpTAxT46/Materials/Request of data from
#> /tmp/RtmpTAxT46/Materials/Literature review-design
#> /tmp/RtmpTAxT46/Materials/Intervention materials
#> /tmp/RtmpTAxT46/Materials/Randomizing participants
#> /tmp/RtmpTAxT46/Materials/Chapter overviews
#> /tmp/RtmpTAxT46/Literature
#> /tmp/RtmpTAxT46/Literature/Topic has policy relevance
#> /tmp/RtmpTAxT46/Literature/Pure theory and framework
#> /tmp/RtmpTAxT46/Literature/Similar empirical studies
#> /tmp/RtmpTAxT46/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpTAxT46/Literature/Relevant analytic methodology
#> /tmp/RtmpTAxT46/Literature/Unprocessed (remove from here)
#> /tmp/RtmpTAxT46/Data
#> /tmp/RtmpTAxT46/Data/Population data
#> /tmp/RtmpTAxT46/Data/Population data/Codebook
#> /tmp/RtmpTAxT46/Data/Sampling frame
#> /tmp/RtmpTAxT46/Data/Registry data
#> /tmp/RtmpTAxT46/Data/Collected respondent lists
#> /tmp/RtmpTAxT46/Data/Respondent list for survey system
#> /tmp/RtmpTAxT46/Data/Downloaded response data
#> /tmp/RtmpTAxT46/Data/Downloaded response data/Codebook
#> /tmp/RtmpTAxT46/Data/Qualitative data
#> /tmp/RtmpTAxT46/Data/Qualitative data/Interview recordings
#> /tmp/RtmpTAxT46/Data/Qualitative data/Observational notes
#> /tmp/RtmpTAxT46/Data/Text corpus
#> /tmp/RtmpTAxT46/Data/PDF-reports
#> /tmp/RtmpTAxT46/Data/Prepared data
#> /tmp/RtmpTAxT46/Data/Prepared data/Codebooks
#> /tmp/RtmpTAxT46/Saros_SSN
#> /tmp/RtmpTAxT46/Saros_SSN/Scripts
#> /tmp/RtmpTAxT46/Saros_SSN/Resources
#> /tmp/RtmpTAxT46/Saros_SSN/Draft generations
#> /tmp/RtmpTAxT46/Saros_SSN/Draft generations/main
#> /tmp/RtmpTAxT46/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpTAxT46/Saros_SSN/Drafts in editing
#> /tmp/RtmpTAxT46/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpTAxT46/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpTAxT46/Saros_SSN/Completed drafts
#> /tmp/RtmpTAxT46/Saros_SSN/Completed drafts/main
#> /tmp/RtmpTAxT46/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpTAxT46/Publications
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpTAxT46/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpTAxT46/Outreach
#> /tmp/RtmpTAxT46/Outreach/Research conference presentation
#> /tmp/RtmpTAxT46/Outreach/Research conference poster
#> /tmp/RtmpTAxT46/Outreach/Stakeholders and reference group
#> /tmp/RtmpTAxT46/Outreach/Stakeholders' communication channels
#> /tmp/RtmpTAxT46/Outreach/Practitioners and special interest channels
#> /tmp/RtmpTAxT46/Outreach/Public through mass media channels
#> /tmp/RtmpTAxT46/Other
```
