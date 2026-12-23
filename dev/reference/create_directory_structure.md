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
#> /tmp/RtmpcKqjfy/Administration
#> /tmp/RtmpcKqjfy/Administration/Application
#> /tmp/RtmpcKqjfy/Administration/Application/Call
#> /tmp/RtmpcKqjfy/Administration/Application/Formalities
#> /tmp/RtmpcKqjfy/Administration/Application/CVs
#> /tmp/RtmpcKqjfy/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpcKqjfy/Administration/Application/Application
#> /tmp/RtmpcKqjfy/Administration/Application/Pre-analysis
#> /tmp/RtmpcKqjfy/Administration/Application/For submission
#> /tmp/RtmpcKqjfy/Administration/Budget
#> /tmp/RtmpcKqjfy/Administration/Contracts and agreements
#> /tmp/RtmpcKqjfy/Administration/Invoices, accounting and receipts
#> /tmp/RtmpcKqjfy/Administration/Status reports
#> /tmp/RtmpcKqjfy/Administration/Logo and graphical materials
#> /tmp/RtmpcKqjfy/Administration/Internal meetings
#> /tmp/RtmpcKqjfy/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpcKqjfy/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpcKqjfy/Administration/Internal meetings/Minutes
#> /tmp/RtmpcKqjfy/Materials
#> /tmp/RtmpcKqjfy/Materials/Overall planning
#> /tmp/RtmpcKqjfy/Materials/Consent form
#> /tmp/RtmpcKqjfy/Materials/Ethical-GDPR approval
#> /tmp/RtmpcKqjfy/Materials/Survey questionnaires
#> /tmp/RtmpcKqjfy/Materials/Interview guides
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Staff
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Pupils
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Parents
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Researchers
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Leaders
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Teachers
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Principals
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Students
#> /tmp/RtmpcKqjfy/Materials/Interview guides/Population
#> /tmp/RtmpcKqjfy/Materials/Request of data from
#> /tmp/RtmpcKqjfy/Materials/Literature review-design
#> /tmp/RtmpcKqjfy/Materials/Intervention materials
#> /tmp/RtmpcKqjfy/Materials/Randomizing participants
#> /tmp/RtmpcKqjfy/Materials/Chapter overviews
#> /tmp/RtmpcKqjfy/Literature
#> /tmp/RtmpcKqjfy/Literature/Topic has policy relevance
#> /tmp/RtmpcKqjfy/Literature/Pure theory and framework
#> /tmp/RtmpcKqjfy/Literature/Similar empirical studies
#> /tmp/RtmpcKqjfy/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpcKqjfy/Literature/Relevant analytic methodology
#> /tmp/RtmpcKqjfy/Literature/Unprocessed (remove from here)
#> /tmp/RtmpcKqjfy/Data
#> /tmp/RtmpcKqjfy/Data/Population data
#> /tmp/RtmpcKqjfy/Data/Population data/Codebook
#> /tmp/RtmpcKqjfy/Data/Sampling frame
#> /tmp/RtmpcKqjfy/Data/Registry data
#> /tmp/RtmpcKqjfy/Data/Collected respondent lists
#> /tmp/RtmpcKqjfy/Data/Respondent list for survey system
#> /tmp/RtmpcKqjfy/Data/Downloaded response data
#> /tmp/RtmpcKqjfy/Data/Downloaded response data/Codebook
#> /tmp/RtmpcKqjfy/Data/Qualitative data
#> /tmp/RtmpcKqjfy/Data/Qualitative data/Interview recordings
#> /tmp/RtmpcKqjfy/Data/Qualitative data/Observational notes
#> /tmp/RtmpcKqjfy/Data/Text corpus
#> /tmp/RtmpcKqjfy/Data/PDF-reports
#> /tmp/RtmpcKqjfy/Data/Prepared data
#> /tmp/RtmpcKqjfy/Data/Prepared data/Codebooks
#> /tmp/RtmpcKqjfy/Saros_SSN
#> /tmp/RtmpcKqjfy/Saros_SSN/Scripts
#> /tmp/RtmpcKqjfy/Saros_SSN/Resources
#> /tmp/RtmpcKqjfy/Saros_SSN/Draft generations
#> /tmp/RtmpcKqjfy/Saros_SSN/Draft generations/main
#> /tmp/RtmpcKqjfy/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpcKqjfy/Saros_SSN/Drafts in editing
#> /tmp/RtmpcKqjfy/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpcKqjfy/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpcKqjfy/Saros_SSN/Completed drafts
#> /tmp/RtmpcKqjfy/Saros_SSN/Completed drafts/main
#> /tmp/RtmpcKqjfy/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpcKqjfy/Publications
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpcKqjfy/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpcKqjfy/Outreach
#> /tmp/RtmpcKqjfy/Outreach/Research conference presentation
#> /tmp/RtmpcKqjfy/Outreach/Research conference poster
#> /tmp/RtmpcKqjfy/Outreach/Stakeholders and reference group
#> /tmp/RtmpcKqjfy/Outreach/Stakeholders' communication channels
#> /tmp/RtmpcKqjfy/Outreach/Practitioners and special interest channels
#> /tmp/RtmpcKqjfy/Outreach/Public through mass media channels
#> /tmp/RtmpcKqjfy/Other
```
