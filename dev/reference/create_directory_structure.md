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
#> /tmp/RtmpMsIKyT/Administration
#> /tmp/RtmpMsIKyT/Administration/Application
#> /tmp/RtmpMsIKyT/Administration/Application/Call
#> /tmp/RtmpMsIKyT/Administration/Application/Formalities
#> /tmp/RtmpMsIKyT/Administration/Application/CVs
#> /tmp/RtmpMsIKyT/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpMsIKyT/Administration/Application/Application
#> /tmp/RtmpMsIKyT/Administration/Application/Pre-analysis
#> /tmp/RtmpMsIKyT/Administration/Application/For submission
#> /tmp/RtmpMsIKyT/Administration/Budget
#> /tmp/RtmpMsIKyT/Administration/Contracts and agreements
#> /tmp/RtmpMsIKyT/Administration/Invoices, accounting and receipts
#> /tmp/RtmpMsIKyT/Administration/Status reports
#> /tmp/RtmpMsIKyT/Administration/Logo and graphical materials
#> /tmp/RtmpMsIKyT/Administration/Internal meetings
#> /tmp/RtmpMsIKyT/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpMsIKyT/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpMsIKyT/Administration/Internal meetings/Minutes
#> /tmp/RtmpMsIKyT/Materials
#> /tmp/RtmpMsIKyT/Materials/Overall planning
#> /tmp/RtmpMsIKyT/Materials/Consent form
#> /tmp/RtmpMsIKyT/Materials/Ethical-GDPR approval
#> /tmp/RtmpMsIKyT/Materials/Survey questionnaires
#> /tmp/RtmpMsIKyT/Materials/Interview guides
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Staff
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Pupils
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Parents
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Researchers
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Leaders
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Teachers
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Principals
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Students
#> /tmp/RtmpMsIKyT/Materials/Interview guides/Population
#> /tmp/RtmpMsIKyT/Materials/Request of data from
#> /tmp/RtmpMsIKyT/Materials/Literature review-design
#> /tmp/RtmpMsIKyT/Materials/Intervention materials
#> /tmp/RtmpMsIKyT/Materials/Randomizing participants
#> /tmp/RtmpMsIKyT/Materials/Chapter overviews
#> /tmp/RtmpMsIKyT/Literature
#> /tmp/RtmpMsIKyT/Literature/Topic has policy relevance
#> /tmp/RtmpMsIKyT/Literature/Pure theory and framework
#> /tmp/RtmpMsIKyT/Literature/Similar empirical studies
#> /tmp/RtmpMsIKyT/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpMsIKyT/Literature/Relevant analytic methodology
#> /tmp/RtmpMsIKyT/Literature/Unprocessed (remove from here)
#> /tmp/RtmpMsIKyT/Data
#> /tmp/RtmpMsIKyT/Data/Population data
#> /tmp/RtmpMsIKyT/Data/Population data/Codebook
#> /tmp/RtmpMsIKyT/Data/Sampling frame
#> /tmp/RtmpMsIKyT/Data/Registry data
#> /tmp/RtmpMsIKyT/Data/Collected respondent lists
#> /tmp/RtmpMsIKyT/Data/Respondent list for survey system
#> /tmp/RtmpMsIKyT/Data/Downloaded response data
#> /tmp/RtmpMsIKyT/Data/Downloaded response data/Codebook
#> /tmp/RtmpMsIKyT/Data/Qualitative data
#> /tmp/RtmpMsIKyT/Data/Qualitative data/Interview recordings
#> /tmp/RtmpMsIKyT/Data/Qualitative data/Observational notes
#> /tmp/RtmpMsIKyT/Data/Text corpus
#> /tmp/RtmpMsIKyT/Data/PDF-reports
#> /tmp/RtmpMsIKyT/Data/Prepared data
#> /tmp/RtmpMsIKyT/Data/Prepared data/Codebooks
#> /tmp/RtmpMsIKyT/Saros_SSN
#> /tmp/RtmpMsIKyT/Saros_SSN/Scripts
#> /tmp/RtmpMsIKyT/Saros_SSN/Resources
#> /tmp/RtmpMsIKyT/Saros_SSN/Draft generations
#> /tmp/RtmpMsIKyT/Saros_SSN/Draft generations/main
#> /tmp/RtmpMsIKyT/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpMsIKyT/Saros_SSN/Drafts in editing
#> /tmp/RtmpMsIKyT/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpMsIKyT/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpMsIKyT/Saros_SSN/Completed drafts
#> /tmp/RtmpMsIKyT/Saros_SSN/Completed drafts/main
#> /tmp/RtmpMsIKyT/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpMsIKyT/Publications
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpMsIKyT/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpMsIKyT/Outreach
#> /tmp/RtmpMsIKyT/Outreach/Research conference presentation
#> /tmp/RtmpMsIKyT/Outreach/Research conference poster
#> /tmp/RtmpMsIKyT/Outreach/Stakeholders and reference group
#> /tmp/RtmpMsIKyT/Outreach/Stakeholders' communication channels
#> /tmp/RtmpMsIKyT/Outreach/Practitioners and special interest channels
#> /tmp/RtmpMsIKyT/Outreach/Public through mass media channels
#> /tmp/RtmpMsIKyT/Other
```
