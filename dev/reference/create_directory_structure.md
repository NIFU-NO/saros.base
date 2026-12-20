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
  count_existing_folders = FALSE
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

  String. Defaults to word_separator.

- numbering_name_separator:

  String. Separator between numbering part and name.

- case:

  String. One of c("asis", "sentence", "lower", "upper", "title",
  "snake").

- replacement_list:

  named character vector. Each name in this vector will be replaced with
  its `"{{value}}"` in the structure_path file

- create:

  Flag. Whether to make the folders, and in
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  the R files of `r_files_out_path`. With `FALSE` nothing is written,
  and the path of each folder is listed instead.

- count_existing_folders:

  Boolean. Defaults to FALSE.

## Value

No return value, called for side effects

## Examples

``` r
struct <- create_directory_structure(path = tempdir(), create = FALSE)
#> /tmp/RtmpsQnXA6/Administration
#> /tmp/RtmpsQnXA6/Administration/Application
#> /tmp/RtmpsQnXA6/Administration/Application/Call
#> /tmp/RtmpsQnXA6/Administration/Application/Formalities
#> /tmp/RtmpsQnXA6/Administration/Application/CVs
#> /tmp/RtmpsQnXA6/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpsQnXA6/Administration/Application/Application
#> /tmp/RtmpsQnXA6/Administration/Application/Pre-analysis
#> /tmp/RtmpsQnXA6/Administration/Application/For submission
#> /tmp/RtmpsQnXA6/Administration/Budget
#> /tmp/RtmpsQnXA6/Administration/Contracts and agreements
#> /tmp/RtmpsQnXA6/Administration/Invoices, accounting and receipts
#> /tmp/RtmpsQnXA6/Administration/Status reports
#> /tmp/RtmpsQnXA6/Administration/Logo and graphical materials
#> /tmp/RtmpsQnXA6/Administration/Internal meetings
#> /tmp/RtmpsQnXA6/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpsQnXA6/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpsQnXA6/Administration/Internal meetings/Minutes
#> /tmp/RtmpsQnXA6/Materials
#> /tmp/RtmpsQnXA6/Materials/Overall planning
#> /tmp/RtmpsQnXA6/Materials/Consent form
#> /tmp/RtmpsQnXA6/Materials/Ethical-GDPR approval
#> /tmp/RtmpsQnXA6/Materials/Survey questionnaires
#> /tmp/RtmpsQnXA6/Materials/Interview guides
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Staff
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Pupils
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Parents
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Researchers
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Leaders
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Teachers
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Principals
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Students
#> /tmp/RtmpsQnXA6/Materials/Interview guides/Population
#> /tmp/RtmpsQnXA6/Materials/Request of data from
#> /tmp/RtmpsQnXA6/Materials/Literature review-design
#> /tmp/RtmpsQnXA6/Materials/Intervention materials
#> /tmp/RtmpsQnXA6/Materials/Randomizing participants
#> /tmp/RtmpsQnXA6/Materials/Chapter overviews
#> /tmp/RtmpsQnXA6/Literature
#> /tmp/RtmpsQnXA6/Literature/Topic has policy relevance
#> /tmp/RtmpsQnXA6/Literature/Pure theory and framework
#> /tmp/RtmpsQnXA6/Literature/Similar empirical studies
#> /tmp/RtmpsQnXA6/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpsQnXA6/Literature/Relevant analytic methodology
#> /tmp/RtmpsQnXA6/Literature/Unprocessed (remove from here)
#> /tmp/RtmpsQnXA6/Data
#> /tmp/RtmpsQnXA6/Data/Population data
#> /tmp/RtmpsQnXA6/Data/Population data/Codebook
#> /tmp/RtmpsQnXA6/Data/Sampling frame
#> /tmp/RtmpsQnXA6/Data/Registry data
#> /tmp/RtmpsQnXA6/Data/Collected respondent lists
#> /tmp/RtmpsQnXA6/Data/Respondent list for survey system
#> /tmp/RtmpsQnXA6/Data/Downloaded response data
#> /tmp/RtmpsQnXA6/Data/Downloaded response data/Codebook
#> /tmp/RtmpsQnXA6/Data/Qualitative data
#> /tmp/RtmpsQnXA6/Data/Qualitative data/Interview recordings
#> /tmp/RtmpsQnXA6/Data/Qualitative data/Observational notes
#> /tmp/RtmpsQnXA6/Data/Text corpus
#> /tmp/RtmpsQnXA6/Data/PDF-reports
#> /tmp/RtmpsQnXA6/Data/Prepared data
#> /tmp/RtmpsQnXA6/Data/Prepared data/Codebooks
#> /tmp/RtmpsQnXA6/Saros_SSN
#> /tmp/RtmpsQnXA6/Saros_SSN/Scripts
#> /tmp/RtmpsQnXA6/Saros_SSN/Resources
#> /tmp/RtmpsQnXA6/Saros_SSN/Draft generations
#> /tmp/RtmpsQnXA6/Saros_SSN/Draft generations/main
#> /tmp/RtmpsQnXA6/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpsQnXA6/Saros_SSN/Drafts in editing
#> /tmp/RtmpsQnXA6/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpsQnXA6/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpsQnXA6/Saros_SSN/Completed drafts
#> /tmp/RtmpsQnXA6/Saros_SSN/Completed drafts/main
#> /tmp/RtmpsQnXA6/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpsQnXA6/Publications
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpsQnXA6/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpsQnXA6/Outreach
#> /tmp/RtmpsQnXA6/Outreach/Research conference presentation
#> /tmp/RtmpsQnXA6/Outreach/Research conference poster
#> /tmp/RtmpsQnXA6/Outreach/Stakeholders and reference group
#> /tmp/RtmpsQnXA6/Outreach/Stakeholders' communication channels
#> /tmp/RtmpsQnXA6/Outreach/Practitioners and special interest channels
#> /tmp/RtmpsQnXA6/Outreach/Public through mass media channels
#> /tmp/RtmpsQnXA6/Other
```
