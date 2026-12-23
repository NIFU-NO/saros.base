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
#> /tmp/Rtmp71yCgr/Administration
#> /tmp/Rtmp71yCgr/Administration/Application
#> /tmp/Rtmp71yCgr/Administration/Application/Call
#> /tmp/Rtmp71yCgr/Administration/Application/Formalities
#> /tmp/Rtmp71yCgr/Administration/Application/CVs
#> /tmp/Rtmp71yCgr/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp71yCgr/Administration/Application/Application
#> /tmp/Rtmp71yCgr/Administration/Application/Pre-analysis
#> /tmp/Rtmp71yCgr/Administration/Application/For submission
#> /tmp/Rtmp71yCgr/Administration/Budget
#> /tmp/Rtmp71yCgr/Administration/Contracts and agreements
#> /tmp/Rtmp71yCgr/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp71yCgr/Administration/Status reports
#> /tmp/Rtmp71yCgr/Administration/Logo and graphical materials
#> /tmp/Rtmp71yCgr/Administration/Internal meetings
#> /tmp/Rtmp71yCgr/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp71yCgr/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp71yCgr/Administration/Internal meetings/Minutes
#> /tmp/Rtmp71yCgr/Materials
#> /tmp/Rtmp71yCgr/Materials/Overall planning
#> /tmp/Rtmp71yCgr/Materials/Consent form
#> /tmp/Rtmp71yCgr/Materials/Ethical-GDPR approval
#> /tmp/Rtmp71yCgr/Materials/Survey questionnaires
#> /tmp/Rtmp71yCgr/Materials/Interview guides
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Staff
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Pupils
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Parents
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Researchers
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Leaders
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Teachers
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Principals
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Students
#> /tmp/Rtmp71yCgr/Materials/Interview guides/Population
#> /tmp/Rtmp71yCgr/Materials/Request of data from
#> /tmp/Rtmp71yCgr/Materials/Literature review-design
#> /tmp/Rtmp71yCgr/Materials/Intervention materials
#> /tmp/Rtmp71yCgr/Materials/Randomizing participants
#> /tmp/Rtmp71yCgr/Materials/Chapter overviews
#> /tmp/Rtmp71yCgr/Literature
#> /tmp/Rtmp71yCgr/Literature/Topic has policy relevance
#> /tmp/Rtmp71yCgr/Literature/Pure theory and framework
#> /tmp/Rtmp71yCgr/Literature/Similar empirical studies
#> /tmp/Rtmp71yCgr/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp71yCgr/Literature/Relevant analytic methodology
#> /tmp/Rtmp71yCgr/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp71yCgr/Data
#> /tmp/Rtmp71yCgr/Data/Population data
#> /tmp/Rtmp71yCgr/Data/Population data/Codebook
#> /tmp/Rtmp71yCgr/Data/Sampling frame
#> /tmp/Rtmp71yCgr/Data/Registry data
#> /tmp/Rtmp71yCgr/Data/Collected respondent lists
#> /tmp/Rtmp71yCgr/Data/Respondent list for survey system
#> /tmp/Rtmp71yCgr/Data/Downloaded response data
#> /tmp/Rtmp71yCgr/Data/Downloaded response data/Codebook
#> /tmp/Rtmp71yCgr/Data/Qualitative data
#> /tmp/Rtmp71yCgr/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp71yCgr/Data/Qualitative data/Observational notes
#> /tmp/Rtmp71yCgr/Data/Text corpus
#> /tmp/Rtmp71yCgr/Data/PDF-reports
#> /tmp/Rtmp71yCgr/Data/Prepared data
#> /tmp/Rtmp71yCgr/Data/Prepared data/Codebooks
#> /tmp/Rtmp71yCgr/Saros_SSN
#> /tmp/Rtmp71yCgr/Saros_SSN/Scripts
#> /tmp/Rtmp71yCgr/Saros_SSN/Resources
#> /tmp/Rtmp71yCgr/Saros_SSN/Draft generations
#> /tmp/Rtmp71yCgr/Saros_SSN/Draft generations/main
#> /tmp/Rtmp71yCgr/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp71yCgr/Saros_SSN/Drafts in editing
#> /tmp/Rtmp71yCgr/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp71yCgr/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp71yCgr/Saros_SSN/Completed drafts
#> /tmp/Rtmp71yCgr/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp71yCgr/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp71yCgr/Publications
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp71yCgr/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp71yCgr/Outreach
#> /tmp/Rtmp71yCgr/Outreach/Research conference presentation
#> /tmp/Rtmp71yCgr/Outreach/Research conference poster
#> /tmp/Rtmp71yCgr/Outreach/Stakeholders and reference group
#> /tmp/Rtmp71yCgr/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp71yCgr/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp71yCgr/Outreach/Public through mass media channels
#> /tmp/Rtmp71yCgr/Other
```
