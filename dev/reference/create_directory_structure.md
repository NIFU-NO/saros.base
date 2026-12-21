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
#> /tmp/RtmpuaqGke/Administration
#> /tmp/RtmpuaqGke/Administration/Application
#> /tmp/RtmpuaqGke/Administration/Application/Call
#> /tmp/RtmpuaqGke/Administration/Application/Formalities
#> /tmp/RtmpuaqGke/Administration/Application/CVs
#> /tmp/RtmpuaqGke/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpuaqGke/Administration/Application/Application
#> /tmp/RtmpuaqGke/Administration/Application/Pre-analysis
#> /tmp/RtmpuaqGke/Administration/Application/For submission
#> /tmp/RtmpuaqGke/Administration/Budget
#> /tmp/RtmpuaqGke/Administration/Contracts and agreements
#> /tmp/RtmpuaqGke/Administration/Invoices, accounting and receipts
#> /tmp/RtmpuaqGke/Administration/Status reports
#> /tmp/RtmpuaqGke/Administration/Logo and graphical materials
#> /tmp/RtmpuaqGke/Administration/Internal meetings
#> /tmp/RtmpuaqGke/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpuaqGke/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpuaqGke/Administration/Internal meetings/Minutes
#> /tmp/RtmpuaqGke/Materials
#> /tmp/RtmpuaqGke/Materials/Overall planning
#> /tmp/RtmpuaqGke/Materials/Consent form
#> /tmp/RtmpuaqGke/Materials/Ethical-GDPR approval
#> /tmp/RtmpuaqGke/Materials/Survey questionnaires
#> /tmp/RtmpuaqGke/Materials/Interview guides
#> /tmp/RtmpuaqGke/Materials/Interview guides/Staff
#> /tmp/RtmpuaqGke/Materials/Interview guides/Pupils
#> /tmp/RtmpuaqGke/Materials/Interview guides/Parents
#> /tmp/RtmpuaqGke/Materials/Interview guides/Researchers
#> /tmp/RtmpuaqGke/Materials/Interview guides/Leaders
#> /tmp/RtmpuaqGke/Materials/Interview guides/Teachers
#> /tmp/RtmpuaqGke/Materials/Interview guides/Principals
#> /tmp/RtmpuaqGke/Materials/Interview guides/Students
#> /tmp/RtmpuaqGke/Materials/Interview guides/Population
#> /tmp/RtmpuaqGke/Materials/Request of data from
#> /tmp/RtmpuaqGke/Materials/Literature review-design
#> /tmp/RtmpuaqGke/Materials/Intervention materials
#> /tmp/RtmpuaqGke/Materials/Randomizing participants
#> /tmp/RtmpuaqGke/Materials/Chapter overviews
#> /tmp/RtmpuaqGke/Literature
#> /tmp/RtmpuaqGke/Literature/Topic has policy relevance
#> /tmp/RtmpuaqGke/Literature/Pure theory and framework
#> /tmp/RtmpuaqGke/Literature/Similar empirical studies
#> /tmp/RtmpuaqGke/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpuaqGke/Literature/Relevant analytic methodology
#> /tmp/RtmpuaqGke/Literature/Unprocessed (remove from here)
#> /tmp/RtmpuaqGke/Data
#> /tmp/RtmpuaqGke/Data/Population data
#> /tmp/RtmpuaqGke/Data/Population data/Codebook
#> /tmp/RtmpuaqGke/Data/Sampling frame
#> /tmp/RtmpuaqGke/Data/Registry data
#> /tmp/RtmpuaqGke/Data/Collected respondent lists
#> /tmp/RtmpuaqGke/Data/Respondent list for survey system
#> /tmp/RtmpuaqGke/Data/Downloaded response data
#> /tmp/RtmpuaqGke/Data/Downloaded response data/Codebook
#> /tmp/RtmpuaqGke/Data/Qualitative data
#> /tmp/RtmpuaqGke/Data/Qualitative data/Interview recordings
#> /tmp/RtmpuaqGke/Data/Qualitative data/Observational notes
#> /tmp/RtmpuaqGke/Data/Text corpus
#> /tmp/RtmpuaqGke/Data/PDF-reports
#> /tmp/RtmpuaqGke/Data/Prepared data
#> /tmp/RtmpuaqGke/Data/Prepared data/Codebooks
#> /tmp/RtmpuaqGke/Saros_SSN
#> /tmp/RtmpuaqGke/Saros_SSN/Scripts
#> /tmp/RtmpuaqGke/Saros_SSN/Resources
#> /tmp/RtmpuaqGke/Saros_SSN/Draft generations
#> /tmp/RtmpuaqGke/Saros_SSN/Draft generations/main
#> /tmp/RtmpuaqGke/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpuaqGke/Saros_SSN/Drafts in editing
#> /tmp/RtmpuaqGke/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpuaqGke/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpuaqGke/Saros_SSN/Completed drafts
#> /tmp/RtmpuaqGke/Saros_SSN/Completed drafts/main
#> /tmp/RtmpuaqGke/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpuaqGke/Publications
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpuaqGke/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpuaqGke/Outreach
#> /tmp/RtmpuaqGke/Outreach/Research conference presentation
#> /tmp/RtmpuaqGke/Outreach/Research conference poster
#> /tmp/RtmpuaqGke/Outreach/Stakeholders and reference group
#> /tmp/RtmpuaqGke/Outreach/Stakeholders' communication channels
#> /tmp/RtmpuaqGke/Outreach/Practitioners and special interest channels
#> /tmp/RtmpuaqGke/Outreach/Public through mass media channels
#> /tmp/RtmpuaqGke/Other
```
