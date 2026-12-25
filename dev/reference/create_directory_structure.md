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
#> /tmp/RtmpRDHmzU/Administration
#> /tmp/RtmpRDHmzU/Administration/Application
#> /tmp/RtmpRDHmzU/Administration/Application/Call
#> /tmp/RtmpRDHmzU/Administration/Application/Formalities
#> /tmp/RtmpRDHmzU/Administration/Application/CVs
#> /tmp/RtmpRDHmzU/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpRDHmzU/Administration/Application/Application
#> /tmp/RtmpRDHmzU/Administration/Application/Pre-analysis
#> /tmp/RtmpRDHmzU/Administration/Application/For submission
#> /tmp/RtmpRDHmzU/Administration/Budget
#> /tmp/RtmpRDHmzU/Administration/Contracts and agreements
#> /tmp/RtmpRDHmzU/Administration/Invoices, accounting and receipts
#> /tmp/RtmpRDHmzU/Administration/Status reports
#> /tmp/RtmpRDHmzU/Administration/Logo and graphical materials
#> /tmp/RtmpRDHmzU/Administration/Internal meetings
#> /tmp/RtmpRDHmzU/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpRDHmzU/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpRDHmzU/Administration/Internal meetings/Minutes
#> /tmp/RtmpRDHmzU/Materials
#> /tmp/RtmpRDHmzU/Materials/Overall planning
#> /tmp/RtmpRDHmzU/Materials/Consent form
#> /tmp/RtmpRDHmzU/Materials/Ethical-GDPR approval
#> /tmp/RtmpRDHmzU/Materials/Survey questionnaires
#> /tmp/RtmpRDHmzU/Materials/Interview guides
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Staff
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Pupils
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Parents
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Researchers
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Leaders
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Teachers
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Principals
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Students
#> /tmp/RtmpRDHmzU/Materials/Interview guides/Population
#> /tmp/RtmpRDHmzU/Materials/Request of data from
#> /tmp/RtmpRDHmzU/Materials/Literature review-design
#> /tmp/RtmpRDHmzU/Materials/Intervention materials
#> /tmp/RtmpRDHmzU/Materials/Randomizing participants
#> /tmp/RtmpRDHmzU/Materials/Chapter overviews
#> /tmp/RtmpRDHmzU/Literature
#> /tmp/RtmpRDHmzU/Literature/Topic has policy relevance
#> /tmp/RtmpRDHmzU/Literature/Pure theory and framework
#> /tmp/RtmpRDHmzU/Literature/Similar empirical studies
#> /tmp/RtmpRDHmzU/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpRDHmzU/Literature/Relevant analytic methodology
#> /tmp/RtmpRDHmzU/Literature/Unprocessed (remove from here)
#> /tmp/RtmpRDHmzU/Data
#> /tmp/RtmpRDHmzU/Data/Population data
#> /tmp/RtmpRDHmzU/Data/Population data/Codebook
#> /tmp/RtmpRDHmzU/Data/Sampling frame
#> /tmp/RtmpRDHmzU/Data/Registry data
#> /tmp/RtmpRDHmzU/Data/Collected respondent lists
#> /tmp/RtmpRDHmzU/Data/Respondent list for survey system
#> /tmp/RtmpRDHmzU/Data/Downloaded response data
#> /tmp/RtmpRDHmzU/Data/Downloaded response data/Codebook
#> /tmp/RtmpRDHmzU/Data/Qualitative data
#> /tmp/RtmpRDHmzU/Data/Qualitative data/Interview recordings
#> /tmp/RtmpRDHmzU/Data/Qualitative data/Observational notes
#> /tmp/RtmpRDHmzU/Data/Text corpus
#> /tmp/RtmpRDHmzU/Data/PDF-reports
#> /tmp/RtmpRDHmzU/Data/Prepared data
#> /tmp/RtmpRDHmzU/Data/Prepared data/Codebooks
#> /tmp/RtmpRDHmzU/Saros_SSN
#> /tmp/RtmpRDHmzU/Saros_SSN/Scripts
#> /tmp/RtmpRDHmzU/Saros_SSN/Resources
#> /tmp/RtmpRDHmzU/Saros_SSN/Draft generations
#> /tmp/RtmpRDHmzU/Saros_SSN/Draft generations/main
#> /tmp/RtmpRDHmzU/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpRDHmzU/Saros_SSN/Drafts in editing
#> /tmp/RtmpRDHmzU/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpRDHmzU/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpRDHmzU/Saros_SSN/Completed drafts
#> /tmp/RtmpRDHmzU/Saros_SSN/Completed drafts/main
#> /tmp/RtmpRDHmzU/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpRDHmzU/Publications
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpRDHmzU/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpRDHmzU/Outreach
#> /tmp/RtmpRDHmzU/Outreach/Research conference presentation
#> /tmp/RtmpRDHmzU/Outreach/Research conference poster
#> /tmp/RtmpRDHmzU/Outreach/Stakeholders and reference group
#> /tmp/RtmpRDHmzU/Outreach/Stakeholders' communication channels
#> /tmp/RtmpRDHmzU/Outreach/Practitioners and special interest channels
#> /tmp/RtmpRDHmzU/Outreach/Public through mass media channels
#> /tmp/RtmpRDHmzU/Other
```
