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
#> /tmp/RtmpZhsbYg/Administration
#> /tmp/RtmpZhsbYg/Administration/Application
#> /tmp/RtmpZhsbYg/Administration/Application/Call
#> /tmp/RtmpZhsbYg/Administration/Application/Formalities
#> /tmp/RtmpZhsbYg/Administration/Application/CVs
#> /tmp/RtmpZhsbYg/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpZhsbYg/Administration/Application/Application
#> /tmp/RtmpZhsbYg/Administration/Application/Pre-analysis
#> /tmp/RtmpZhsbYg/Administration/Application/For submission
#> /tmp/RtmpZhsbYg/Administration/Budget
#> /tmp/RtmpZhsbYg/Administration/Contracts and agreements
#> /tmp/RtmpZhsbYg/Administration/Invoices, accounting and receipts
#> /tmp/RtmpZhsbYg/Administration/Status reports
#> /tmp/RtmpZhsbYg/Administration/Logo and graphical materials
#> /tmp/RtmpZhsbYg/Administration/Internal meetings
#> /tmp/RtmpZhsbYg/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpZhsbYg/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpZhsbYg/Administration/Internal meetings/Minutes
#> /tmp/RtmpZhsbYg/Materials
#> /tmp/RtmpZhsbYg/Materials/Overall planning
#> /tmp/RtmpZhsbYg/Materials/Consent form
#> /tmp/RtmpZhsbYg/Materials/Ethical-GDPR approval
#> /tmp/RtmpZhsbYg/Materials/Survey questionnaires
#> /tmp/RtmpZhsbYg/Materials/Interview guides
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Staff
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Pupils
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Parents
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Researchers
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Leaders
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Teachers
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Principals
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Students
#> /tmp/RtmpZhsbYg/Materials/Interview guides/Population
#> /tmp/RtmpZhsbYg/Materials/Request of data from
#> /tmp/RtmpZhsbYg/Materials/Literature review-design
#> /tmp/RtmpZhsbYg/Materials/Intervention materials
#> /tmp/RtmpZhsbYg/Materials/Randomizing participants
#> /tmp/RtmpZhsbYg/Materials/Chapter overviews
#> /tmp/RtmpZhsbYg/Literature
#> /tmp/RtmpZhsbYg/Literature/Topic has policy relevance
#> /tmp/RtmpZhsbYg/Literature/Pure theory and framework
#> /tmp/RtmpZhsbYg/Literature/Similar empirical studies
#> /tmp/RtmpZhsbYg/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpZhsbYg/Literature/Relevant analytic methodology
#> /tmp/RtmpZhsbYg/Literature/Unprocessed (remove from here)
#> /tmp/RtmpZhsbYg/Data
#> /tmp/RtmpZhsbYg/Data/Population data
#> /tmp/RtmpZhsbYg/Data/Population data/Codebook
#> /tmp/RtmpZhsbYg/Data/Sampling frame
#> /tmp/RtmpZhsbYg/Data/Registry data
#> /tmp/RtmpZhsbYg/Data/Collected respondent lists
#> /tmp/RtmpZhsbYg/Data/Respondent list for survey system
#> /tmp/RtmpZhsbYg/Data/Downloaded response data
#> /tmp/RtmpZhsbYg/Data/Downloaded response data/Codebook
#> /tmp/RtmpZhsbYg/Data/Qualitative data
#> /tmp/RtmpZhsbYg/Data/Qualitative data/Interview recordings
#> /tmp/RtmpZhsbYg/Data/Qualitative data/Observational notes
#> /tmp/RtmpZhsbYg/Data/Text corpus
#> /tmp/RtmpZhsbYg/Data/PDF-reports
#> /tmp/RtmpZhsbYg/Data/Prepared data
#> /tmp/RtmpZhsbYg/Data/Prepared data/Codebooks
#> /tmp/RtmpZhsbYg/Saros_SSN
#> /tmp/RtmpZhsbYg/Saros_SSN/Scripts
#> /tmp/RtmpZhsbYg/Saros_SSN/Resources
#> /tmp/RtmpZhsbYg/Saros_SSN/Draft generations
#> /tmp/RtmpZhsbYg/Saros_SSN/Draft generations/main
#> /tmp/RtmpZhsbYg/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpZhsbYg/Saros_SSN/Drafts in editing
#> /tmp/RtmpZhsbYg/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpZhsbYg/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpZhsbYg/Saros_SSN/Completed drafts
#> /tmp/RtmpZhsbYg/Saros_SSN/Completed drafts/main
#> /tmp/RtmpZhsbYg/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpZhsbYg/Publications
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpZhsbYg/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpZhsbYg/Outreach
#> /tmp/RtmpZhsbYg/Outreach/Research conference presentation
#> /tmp/RtmpZhsbYg/Outreach/Research conference poster
#> /tmp/RtmpZhsbYg/Outreach/Stakeholders and reference group
#> /tmp/RtmpZhsbYg/Outreach/Stakeholders' communication channels
#> /tmp/RtmpZhsbYg/Outreach/Practitioners and special interest channels
#> /tmp/RtmpZhsbYg/Outreach/Public through mass media channels
#> /tmp/RtmpZhsbYg/Other
```
