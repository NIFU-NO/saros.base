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
#> /tmp/RtmpGNaXh7/Administration
#> /tmp/RtmpGNaXh7/Administration/Application
#> /tmp/RtmpGNaXh7/Administration/Application/Call
#> /tmp/RtmpGNaXh7/Administration/Application/Formalities
#> /tmp/RtmpGNaXh7/Administration/Application/CVs
#> /tmp/RtmpGNaXh7/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpGNaXh7/Administration/Application/Application
#> /tmp/RtmpGNaXh7/Administration/Application/Pre-analysis
#> /tmp/RtmpGNaXh7/Administration/Application/For submission
#> /tmp/RtmpGNaXh7/Administration/Budget
#> /tmp/RtmpGNaXh7/Administration/Contracts and agreements
#> /tmp/RtmpGNaXh7/Administration/Invoices, accounting and receipts
#> /tmp/RtmpGNaXh7/Administration/Status reports
#> /tmp/RtmpGNaXh7/Administration/Logo and graphical materials
#> /tmp/RtmpGNaXh7/Administration/Internal meetings
#> /tmp/RtmpGNaXh7/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpGNaXh7/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpGNaXh7/Administration/Internal meetings/Minutes
#> /tmp/RtmpGNaXh7/Materials
#> /tmp/RtmpGNaXh7/Materials/Overall planning
#> /tmp/RtmpGNaXh7/Materials/Consent form
#> /tmp/RtmpGNaXh7/Materials/Ethical-GDPR approval
#> /tmp/RtmpGNaXh7/Materials/Survey questionnaires
#> /tmp/RtmpGNaXh7/Materials/Interview guides
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Staff
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Pupils
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Parents
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Researchers
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Leaders
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Teachers
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Principals
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Students
#> /tmp/RtmpGNaXh7/Materials/Interview guides/Population
#> /tmp/RtmpGNaXh7/Materials/Request of data from
#> /tmp/RtmpGNaXh7/Materials/Literature review-design
#> /tmp/RtmpGNaXh7/Materials/Intervention materials
#> /tmp/RtmpGNaXh7/Materials/Randomizing participants
#> /tmp/RtmpGNaXh7/Materials/Chapter overviews
#> /tmp/RtmpGNaXh7/Literature
#> /tmp/RtmpGNaXh7/Literature/Topic has policy relevance
#> /tmp/RtmpGNaXh7/Literature/Pure theory and framework
#> /tmp/RtmpGNaXh7/Literature/Similar empirical studies
#> /tmp/RtmpGNaXh7/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpGNaXh7/Literature/Relevant analytic methodology
#> /tmp/RtmpGNaXh7/Literature/Unprocessed (remove from here)
#> /tmp/RtmpGNaXh7/Data
#> /tmp/RtmpGNaXh7/Data/Population data
#> /tmp/RtmpGNaXh7/Data/Population data/Codebook
#> /tmp/RtmpGNaXh7/Data/Sampling frame
#> /tmp/RtmpGNaXh7/Data/Registry data
#> /tmp/RtmpGNaXh7/Data/Collected respondent lists
#> /tmp/RtmpGNaXh7/Data/Respondent list for survey system
#> /tmp/RtmpGNaXh7/Data/Downloaded response data
#> /tmp/RtmpGNaXh7/Data/Downloaded response data/Codebook
#> /tmp/RtmpGNaXh7/Data/Qualitative data
#> /tmp/RtmpGNaXh7/Data/Qualitative data/Interview recordings
#> /tmp/RtmpGNaXh7/Data/Qualitative data/Observational notes
#> /tmp/RtmpGNaXh7/Data/Text corpus
#> /tmp/RtmpGNaXh7/Data/PDF-reports
#> /tmp/RtmpGNaXh7/Data/Prepared data
#> /tmp/RtmpGNaXh7/Data/Prepared data/Codebooks
#> /tmp/RtmpGNaXh7/Saros_SSN
#> /tmp/RtmpGNaXh7/Saros_SSN/Scripts
#> /tmp/RtmpGNaXh7/Saros_SSN/Resources
#> /tmp/RtmpGNaXh7/Saros_SSN/Draft generations
#> /tmp/RtmpGNaXh7/Saros_SSN/Draft generations/main
#> /tmp/RtmpGNaXh7/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpGNaXh7/Saros_SSN/Drafts in editing
#> /tmp/RtmpGNaXh7/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpGNaXh7/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpGNaXh7/Saros_SSN/Completed drafts
#> /tmp/RtmpGNaXh7/Saros_SSN/Completed drafts/main
#> /tmp/RtmpGNaXh7/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpGNaXh7/Publications
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpGNaXh7/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpGNaXh7/Outreach
#> /tmp/RtmpGNaXh7/Outreach/Research conference presentation
#> /tmp/RtmpGNaXh7/Outreach/Research conference poster
#> /tmp/RtmpGNaXh7/Outreach/Stakeholders and reference group
#> /tmp/RtmpGNaXh7/Outreach/Stakeholders' communication channels
#> /tmp/RtmpGNaXh7/Outreach/Practitioners and special interest channels
#> /tmp/RtmpGNaXh7/Outreach/Public through mass media channels
#> /tmp/RtmpGNaXh7/Other
```
