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
#> /tmp/Rtmp2dhMFd/Administration
#> /tmp/Rtmp2dhMFd/Administration/Application
#> /tmp/Rtmp2dhMFd/Administration/Application/Call
#> /tmp/Rtmp2dhMFd/Administration/Application/Formalities
#> /tmp/Rtmp2dhMFd/Administration/Application/CVs
#> /tmp/Rtmp2dhMFd/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp2dhMFd/Administration/Application/Application
#> /tmp/Rtmp2dhMFd/Administration/Application/Pre-analysis
#> /tmp/Rtmp2dhMFd/Administration/Application/For submission
#> /tmp/Rtmp2dhMFd/Administration/Budget
#> /tmp/Rtmp2dhMFd/Administration/Contracts and agreements
#> /tmp/Rtmp2dhMFd/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp2dhMFd/Administration/Status reports
#> /tmp/Rtmp2dhMFd/Administration/Logo and graphical materials
#> /tmp/Rtmp2dhMFd/Administration/Internal meetings
#> /tmp/Rtmp2dhMFd/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp2dhMFd/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp2dhMFd/Administration/Internal meetings/Minutes
#> /tmp/Rtmp2dhMFd/Materials
#> /tmp/Rtmp2dhMFd/Materials/Overall planning
#> /tmp/Rtmp2dhMFd/Materials/Consent form
#> /tmp/Rtmp2dhMFd/Materials/Ethical-GDPR approval
#> /tmp/Rtmp2dhMFd/Materials/Survey questionnaires
#> /tmp/Rtmp2dhMFd/Materials/Interview guides
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Staff
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Pupils
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Parents
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Researchers
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Leaders
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Teachers
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Principals
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Students
#> /tmp/Rtmp2dhMFd/Materials/Interview guides/Population
#> /tmp/Rtmp2dhMFd/Materials/Request of data from
#> /tmp/Rtmp2dhMFd/Materials/Literature review-design
#> /tmp/Rtmp2dhMFd/Materials/Intervention materials
#> /tmp/Rtmp2dhMFd/Materials/Randomizing participants
#> /tmp/Rtmp2dhMFd/Materials/Chapter overviews
#> /tmp/Rtmp2dhMFd/Literature
#> /tmp/Rtmp2dhMFd/Literature/Topic has policy relevance
#> /tmp/Rtmp2dhMFd/Literature/Pure theory and framework
#> /tmp/Rtmp2dhMFd/Literature/Similar empirical studies
#> /tmp/Rtmp2dhMFd/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp2dhMFd/Literature/Relevant analytic methodology
#> /tmp/Rtmp2dhMFd/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp2dhMFd/Data
#> /tmp/Rtmp2dhMFd/Data/Population data
#> /tmp/Rtmp2dhMFd/Data/Population data/Codebook
#> /tmp/Rtmp2dhMFd/Data/Sampling frame
#> /tmp/Rtmp2dhMFd/Data/Registry data
#> /tmp/Rtmp2dhMFd/Data/Collected respondent lists
#> /tmp/Rtmp2dhMFd/Data/Respondent list for survey system
#> /tmp/Rtmp2dhMFd/Data/Downloaded response data
#> /tmp/Rtmp2dhMFd/Data/Downloaded response data/Codebook
#> /tmp/Rtmp2dhMFd/Data/Qualitative data
#> /tmp/Rtmp2dhMFd/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp2dhMFd/Data/Qualitative data/Observational notes
#> /tmp/Rtmp2dhMFd/Data/Text corpus
#> /tmp/Rtmp2dhMFd/Data/PDF-reports
#> /tmp/Rtmp2dhMFd/Data/Prepared data
#> /tmp/Rtmp2dhMFd/Data/Prepared data/Codebooks
#> /tmp/Rtmp2dhMFd/Saros_SSN
#> /tmp/Rtmp2dhMFd/Saros_SSN/Scripts
#> /tmp/Rtmp2dhMFd/Saros_SSN/Resources
#> /tmp/Rtmp2dhMFd/Saros_SSN/Draft generations
#> /tmp/Rtmp2dhMFd/Saros_SSN/Draft generations/main
#> /tmp/Rtmp2dhMFd/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp2dhMFd/Saros_SSN/Drafts in editing
#> /tmp/Rtmp2dhMFd/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp2dhMFd/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp2dhMFd/Saros_SSN/Completed drafts
#> /tmp/Rtmp2dhMFd/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp2dhMFd/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp2dhMFd/Publications
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp2dhMFd/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp2dhMFd/Outreach
#> /tmp/Rtmp2dhMFd/Outreach/Research conference presentation
#> /tmp/Rtmp2dhMFd/Outreach/Research conference poster
#> /tmp/Rtmp2dhMFd/Outreach/Stakeholders and reference group
#> /tmp/Rtmp2dhMFd/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp2dhMFd/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp2dhMFd/Outreach/Public through mass media channels
#> /tmp/Rtmp2dhMFd/Other
```
