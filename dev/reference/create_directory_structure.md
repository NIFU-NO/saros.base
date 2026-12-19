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
#> /tmp/Rtmp8sHGEp/Administration
#> /tmp/Rtmp8sHGEp/Administration/Application
#> /tmp/Rtmp8sHGEp/Administration/Application/Call
#> /tmp/Rtmp8sHGEp/Administration/Application/Formalities
#> /tmp/Rtmp8sHGEp/Administration/Application/CVs
#> /tmp/Rtmp8sHGEp/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp8sHGEp/Administration/Application/Application
#> /tmp/Rtmp8sHGEp/Administration/Application/Pre-analysis
#> /tmp/Rtmp8sHGEp/Administration/Application/For submission
#> /tmp/Rtmp8sHGEp/Administration/Budget
#> /tmp/Rtmp8sHGEp/Administration/Contracts and agreements
#> /tmp/Rtmp8sHGEp/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp8sHGEp/Administration/Status reports
#> /tmp/Rtmp8sHGEp/Administration/Logo and graphical materials
#> /tmp/Rtmp8sHGEp/Administration/Internal meetings
#> /tmp/Rtmp8sHGEp/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp8sHGEp/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp8sHGEp/Administration/Internal meetings/Minutes
#> /tmp/Rtmp8sHGEp/Materials
#> /tmp/Rtmp8sHGEp/Materials/Overall planning
#> /tmp/Rtmp8sHGEp/Materials/Consent form
#> /tmp/Rtmp8sHGEp/Materials/Ethical-GDPR approval
#> /tmp/Rtmp8sHGEp/Materials/Survey questionnaires
#> /tmp/Rtmp8sHGEp/Materials/Interview guides
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Staff
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Pupils
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Parents
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Researchers
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Leaders
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Teachers
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Principals
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Students
#> /tmp/Rtmp8sHGEp/Materials/Interview guides/Population
#> /tmp/Rtmp8sHGEp/Materials/Request of data from
#> /tmp/Rtmp8sHGEp/Materials/Literature review-design
#> /tmp/Rtmp8sHGEp/Materials/Intervention materials
#> /tmp/Rtmp8sHGEp/Materials/Randomizing participants
#> /tmp/Rtmp8sHGEp/Materials/Chapter overviews
#> /tmp/Rtmp8sHGEp/Literature
#> /tmp/Rtmp8sHGEp/Literature/Topic has policy relevance
#> /tmp/Rtmp8sHGEp/Literature/Pure theory and framework
#> /tmp/Rtmp8sHGEp/Literature/Similar empirical studies
#> /tmp/Rtmp8sHGEp/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp8sHGEp/Literature/Relevant analytic methodology
#> /tmp/Rtmp8sHGEp/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp8sHGEp/Data
#> /tmp/Rtmp8sHGEp/Data/Population data
#> /tmp/Rtmp8sHGEp/Data/Population data/Codebook
#> /tmp/Rtmp8sHGEp/Data/Sampling frame
#> /tmp/Rtmp8sHGEp/Data/Registry data
#> /tmp/Rtmp8sHGEp/Data/Collected respondent lists
#> /tmp/Rtmp8sHGEp/Data/Respondent list for survey system
#> /tmp/Rtmp8sHGEp/Data/Downloaded response data
#> /tmp/Rtmp8sHGEp/Data/Downloaded response data/Codebook
#> /tmp/Rtmp8sHGEp/Data/Qualitative data
#> /tmp/Rtmp8sHGEp/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp8sHGEp/Data/Qualitative data/Observational notes
#> /tmp/Rtmp8sHGEp/Data/Text corpus
#> /tmp/Rtmp8sHGEp/Data/PDF-reports
#> /tmp/Rtmp8sHGEp/Data/Prepared data
#> /tmp/Rtmp8sHGEp/Data/Prepared data/Codebooks
#> /tmp/Rtmp8sHGEp/Saros_SSN
#> /tmp/Rtmp8sHGEp/Saros_SSN/Scripts
#> /tmp/Rtmp8sHGEp/Saros_SSN/Resources
#> /tmp/Rtmp8sHGEp/Saros_SSN/Draft generations
#> /tmp/Rtmp8sHGEp/Saros_SSN/Draft generations/main
#> /tmp/Rtmp8sHGEp/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp8sHGEp/Saros_SSN/Drafts in editing
#> /tmp/Rtmp8sHGEp/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp8sHGEp/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp8sHGEp/Saros_SSN/Completed drafts
#> /tmp/Rtmp8sHGEp/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp8sHGEp/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp8sHGEp/Publications
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp8sHGEp/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp8sHGEp/Outreach
#> /tmp/Rtmp8sHGEp/Outreach/Research conference presentation
#> /tmp/Rtmp8sHGEp/Outreach/Research conference poster
#> /tmp/Rtmp8sHGEp/Outreach/Stakeholders and reference group
#> /tmp/Rtmp8sHGEp/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp8sHGEp/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp8sHGEp/Outreach/Public through mass media channels
#> /tmp/Rtmp8sHGEp/Other
```
