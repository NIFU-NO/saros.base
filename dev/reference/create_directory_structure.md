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
#> /tmp/RtmpNQmkmJ/Administration
#> /tmp/RtmpNQmkmJ/Administration/Application
#> /tmp/RtmpNQmkmJ/Administration/Application/Call
#> /tmp/RtmpNQmkmJ/Administration/Application/Formalities
#> /tmp/RtmpNQmkmJ/Administration/Application/CVs
#> /tmp/RtmpNQmkmJ/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpNQmkmJ/Administration/Application/Application
#> /tmp/RtmpNQmkmJ/Administration/Application/Pre-analysis
#> /tmp/RtmpNQmkmJ/Administration/Application/For submission
#> /tmp/RtmpNQmkmJ/Administration/Budget
#> /tmp/RtmpNQmkmJ/Administration/Contracts and agreements
#> /tmp/RtmpNQmkmJ/Administration/Invoices, accounting and receipts
#> /tmp/RtmpNQmkmJ/Administration/Status reports
#> /tmp/RtmpNQmkmJ/Administration/Logo and graphical materials
#> /tmp/RtmpNQmkmJ/Administration/Internal meetings
#> /tmp/RtmpNQmkmJ/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpNQmkmJ/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpNQmkmJ/Administration/Internal meetings/Minutes
#> /tmp/RtmpNQmkmJ/Materials
#> /tmp/RtmpNQmkmJ/Materials/Overall planning
#> /tmp/RtmpNQmkmJ/Materials/Consent form
#> /tmp/RtmpNQmkmJ/Materials/Ethical-GDPR approval
#> /tmp/RtmpNQmkmJ/Materials/Survey questionnaires
#> /tmp/RtmpNQmkmJ/Materials/Interview guides
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Staff
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Pupils
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Parents
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Researchers
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Leaders
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Teachers
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Principals
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Students
#> /tmp/RtmpNQmkmJ/Materials/Interview guides/Population
#> /tmp/RtmpNQmkmJ/Materials/Request of data from
#> /tmp/RtmpNQmkmJ/Materials/Literature review-design
#> /tmp/RtmpNQmkmJ/Materials/Intervention materials
#> /tmp/RtmpNQmkmJ/Materials/Randomizing participants
#> /tmp/RtmpNQmkmJ/Materials/Chapter overviews
#> /tmp/RtmpNQmkmJ/Literature
#> /tmp/RtmpNQmkmJ/Literature/Topic has policy relevance
#> /tmp/RtmpNQmkmJ/Literature/Pure theory and framework
#> /tmp/RtmpNQmkmJ/Literature/Similar empirical studies
#> /tmp/RtmpNQmkmJ/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpNQmkmJ/Literature/Relevant analytic methodology
#> /tmp/RtmpNQmkmJ/Literature/Unprocessed (remove from here)
#> /tmp/RtmpNQmkmJ/Data
#> /tmp/RtmpNQmkmJ/Data/Population data
#> /tmp/RtmpNQmkmJ/Data/Population data/Codebook
#> /tmp/RtmpNQmkmJ/Data/Sampling frame
#> /tmp/RtmpNQmkmJ/Data/Registry data
#> /tmp/RtmpNQmkmJ/Data/Collected respondent lists
#> /tmp/RtmpNQmkmJ/Data/Respondent list for survey system
#> /tmp/RtmpNQmkmJ/Data/Downloaded response data
#> /tmp/RtmpNQmkmJ/Data/Downloaded response data/Codebook
#> /tmp/RtmpNQmkmJ/Data/Qualitative data
#> /tmp/RtmpNQmkmJ/Data/Qualitative data/Interview recordings
#> /tmp/RtmpNQmkmJ/Data/Qualitative data/Observational notes
#> /tmp/RtmpNQmkmJ/Data/Text corpus
#> /tmp/RtmpNQmkmJ/Data/PDF-reports
#> /tmp/RtmpNQmkmJ/Data/Prepared data
#> /tmp/RtmpNQmkmJ/Data/Prepared data/Codebooks
#> /tmp/RtmpNQmkmJ/Saros_SSN
#> /tmp/RtmpNQmkmJ/Saros_SSN/Scripts
#> /tmp/RtmpNQmkmJ/Saros_SSN/Resources
#> /tmp/RtmpNQmkmJ/Saros_SSN/Draft generations
#> /tmp/RtmpNQmkmJ/Saros_SSN/Draft generations/main
#> /tmp/RtmpNQmkmJ/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpNQmkmJ/Saros_SSN/Drafts in editing
#> /tmp/RtmpNQmkmJ/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpNQmkmJ/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpNQmkmJ/Saros_SSN/Completed drafts
#> /tmp/RtmpNQmkmJ/Saros_SSN/Completed drafts/main
#> /tmp/RtmpNQmkmJ/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpNQmkmJ/Publications
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpNQmkmJ/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpNQmkmJ/Outreach
#> /tmp/RtmpNQmkmJ/Outreach/Research conference presentation
#> /tmp/RtmpNQmkmJ/Outreach/Research conference poster
#> /tmp/RtmpNQmkmJ/Outreach/Stakeholders and reference group
#> /tmp/RtmpNQmkmJ/Outreach/Stakeholders' communication channels
#> /tmp/RtmpNQmkmJ/Outreach/Practitioners and special interest channels
#> /tmp/RtmpNQmkmJ/Outreach/Public through mass media channels
#> /tmp/RtmpNQmkmJ/Other
```
