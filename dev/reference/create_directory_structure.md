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

  Boolean. Defaults to TRUE in initialize_saros_project(), FALSE in
  create_directory_structure().

- count_existing_folders:

  Boolean. Defaults to FALSE.

## Value

No return value, called for side effects

## Examples

``` r
struct <- create_directory_structure(path = tempdir(), create = FALSE)
#> /tmp/Rtmp6W2NOZ/Administration
#> /tmp/Rtmp6W2NOZ/Administration/Application
#> /tmp/Rtmp6W2NOZ/Administration/Application/Call
#> /tmp/Rtmp6W2NOZ/Administration/Application/Formalities
#> /tmp/Rtmp6W2NOZ/Administration/Application/CVs
#> /tmp/Rtmp6W2NOZ/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp6W2NOZ/Administration/Application/Application
#> /tmp/Rtmp6W2NOZ/Administration/Application/Pre-analysis
#> /tmp/Rtmp6W2NOZ/Administration/Application/For submission
#> /tmp/Rtmp6W2NOZ/Administration/Budget
#> /tmp/Rtmp6W2NOZ/Administration/Contracts and agreements
#> /tmp/Rtmp6W2NOZ/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp6W2NOZ/Administration/Status reports
#> /tmp/Rtmp6W2NOZ/Administration/Logo and graphical materials
#> /tmp/Rtmp6W2NOZ/Administration/Internal meetings
#> /tmp/Rtmp6W2NOZ/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp6W2NOZ/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp6W2NOZ/Administration/Internal meetings/Minutes
#> /tmp/Rtmp6W2NOZ/Materials
#> /tmp/Rtmp6W2NOZ/Materials/Overall planning
#> /tmp/Rtmp6W2NOZ/Materials/Consent form
#> /tmp/Rtmp6W2NOZ/Materials/Ethical-GDPR approval
#> /tmp/Rtmp6W2NOZ/Materials/Survey questionnaires
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Staff
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Pupils
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Parents
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Researchers
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Leaders
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Teachers
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Principals
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Students
#> /tmp/Rtmp6W2NOZ/Materials/Interview guides/Population
#> /tmp/Rtmp6W2NOZ/Materials/Request of data from
#> /tmp/Rtmp6W2NOZ/Materials/Literature review-design
#> /tmp/Rtmp6W2NOZ/Materials/Intervention materials
#> /tmp/Rtmp6W2NOZ/Materials/Randomizing participants
#> /tmp/Rtmp6W2NOZ/Materials/Chapter overviews
#> /tmp/Rtmp6W2NOZ/Literature
#> /tmp/Rtmp6W2NOZ/Literature/Topic has policy relevance
#> /tmp/Rtmp6W2NOZ/Literature/Pure theory and framework
#> /tmp/Rtmp6W2NOZ/Literature/Similar empirical studies
#> /tmp/Rtmp6W2NOZ/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp6W2NOZ/Literature/Relevant analytic methodology
#> /tmp/Rtmp6W2NOZ/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp6W2NOZ/Data
#> /tmp/Rtmp6W2NOZ/Data/Population data
#> /tmp/Rtmp6W2NOZ/Data/Population data/Codebook
#> /tmp/Rtmp6W2NOZ/Data/Sampling frame
#> /tmp/Rtmp6W2NOZ/Data/Registry data
#> /tmp/Rtmp6W2NOZ/Data/Collected respondent lists
#> /tmp/Rtmp6W2NOZ/Data/Respondent list for survey system
#> /tmp/Rtmp6W2NOZ/Data/Downloaded response data
#> /tmp/Rtmp6W2NOZ/Data/Downloaded response data/Codebook
#> /tmp/Rtmp6W2NOZ/Data/Qualitative data
#> /tmp/Rtmp6W2NOZ/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp6W2NOZ/Data/Qualitative data/Observational notes
#> /tmp/Rtmp6W2NOZ/Data/Text corpus
#> /tmp/Rtmp6W2NOZ/Data/PDF-reports
#> /tmp/Rtmp6W2NOZ/Data/Prepared data
#> /tmp/Rtmp6W2NOZ/Data/Prepared data/Codebooks
#> /tmp/Rtmp6W2NOZ/Saros_SSN
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Scripts
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Resources
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Draft generations
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Draft generations/main
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Drafts in editing
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Completed drafts
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp6W2NOZ/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp6W2NOZ/Publications
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp6W2NOZ/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp6W2NOZ/Outreach
#> /tmp/Rtmp6W2NOZ/Outreach/Research conference presentation
#> /tmp/Rtmp6W2NOZ/Outreach/Research conference poster
#> /tmp/Rtmp6W2NOZ/Outreach/Stakeholders and reference group
#> /tmp/Rtmp6W2NOZ/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp6W2NOZ/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp6W2NOZ/Outreach/Public through mass media channels
#> /tmp/Rtmp6W2NOZ/Other
```
