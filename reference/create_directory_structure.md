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
#> /tmp/Rtmp5Iv1K3/Administration
#> /tmp/Rtmp5Iv1K3/Administration/Application
#> /tmp/Rtmp5Iv1K3/Administration/Application/Call
#> /tmp/Rtmp5Iv1K3/Administration/Application/Formalities
#> /tmp/Rtmp5Iv1K3/Administration/Application/CVs
#> /tmp/Rtmp5Iv1K3/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp5Iv1K3/Administration/Application/Application
#> /tmp/Rtmp5Iv1K3/Administration/Application/Pre-analysis
#> /tmp/Rtmp5Iv1K3/Administration/Application/For submission
#> /tmp/Rtmp5Iv1K3/Administration/Budget
#> /tmp/Rtmp5Iv1K3/Administration/Contracts and agreements
#> /tmp/Rtmp5Iv1K3/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp5Iv1K3/Administration/Status reports
#> /tmp/Rtmp5Iv1K3/Administration/Logo and graphical materials
#> /tmp/Rtmp5Iv1K3/Administration/Internal meetings
#> /tmp/Rtmp5Iv1K3/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp5Iv1K3/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp5Iv1K3/Administration/Internal meetings/Minutes
#> /tmp/Rtmp5Iv1K3/Materials
#> /tmp/Rtmp5Iv1K3/Materials/Overall planning
#> /tmp/Rtmp5Iv1K3/Materials/Consent form
#> /tmp/Rtmp5Iv1K3/Materials/Ethical-GDPR approval
#> /tmp/Rtmp5Iv1K3/Materials/Survey questionnaires
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Staff
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Pupils
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Parents
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Researchers
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Leaders
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Teachers
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Principals
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Students
#> /tmp/Rtmp5Iv1K3/Materials/Interview guides/Population
#> /tmp/Rtmp5Iv1K3/Materials/Request of data from
#> /tmp/Rtmp5Iv1K3/Materials/Literature review-design
#> /tmp/Rtmp5Iv1K3/Materials/Intervention materials
#> /tmp/Rtmp5Iv1K3/Materials/Randomizing participants
#> /tmp/Rtmp5Iv1K3/Materials/Chapter overviews
#> /tmp/Rtmp5Iv1K3/Literature
#> /tmp/Rtmp5Iv1K3/Literature/Topic has policy relevance
#> /tmp/Rtmp5Iv1K3/Literature/Pure theory and framework
#> /tmp/Rtmp5Iv1K3/Literature/Similar empirical studies
#> /tmp/Rtmp5Iv1K3/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp5Iv1K3/Literature/Relevant analytic methodology
#> /tmp/Rtmp5Iv1K3/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp5Iv1K3/Data
#> /tmp/Rtmp5Iv1K3/Data/Population data
#> /tmp/Rtmp5Iv1K3/Data/Population data/Codebook
#> /tmp/Rtmp5Iv1K3/Data/Sampling frame
#> /tmp/Rtmp5Iv1K3/Data/Registry data
#> /tmp/Rtmp5Iv1K3/Data/Collected respondent lists
#> /tmp/Rtmp5Iv1K3/Data/Respondent list for survey system
#> /tmp/Rtmp5Iv1K3/Data/Downloaded response data
#> /tmp/Rtmp5Iv1K3/Data/Downloaded response data/Codebook
#> /tmp/Rtmp5Iv1K3/Data/Qualitative data
#> /tmp/Rtmp5Iv1K3/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp5Iv1K3/Data/Qualitative data/Observational notes
#> /tmp/Rtmp5Iv1K3/Data/Text corpus
#> /tmp/Rtmp5Iv1K3/Data/PDF-reports
#> /tmp/Rtmp5Iv1K3/Data/Prepared data
#> /tmp/Rtmp5Iv1K3/Data/Prepared data/Codebooks
#> /tmp/Rtmp5Iv1K3/Saros_SSN
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Scripts
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Resources
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Draft generations
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Draft generations/main
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Drafts in editing
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Completed drafts
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp5Iv1K3/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp5Iv1K3/Publications
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp5Iv1K3/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp5Iv1K3/Outreach
#> /tmp/Rtmp5Iv1K3/Outreach/Research conference presentation
#> /tmp/Rtmp5Iv1K3/Outreach/Research conference poster
#> /tmp/Rtmp5Iv1K3/Outreach/Stakeholders and reference group
#> /tmp/Rtmp5Iv1K3/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp5Iv1K3/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp5Iv1K3/Outreach/Public through mass media channels
#> /tmp/Rtmp5Iv1K3/Other
```
