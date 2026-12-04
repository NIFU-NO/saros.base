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
#> /tmp/Rtmp6NHFRA/Administration
#> /tmp/Rtmp6NHFRA/Administration/Application
#> /tmp/Rtmp6NHFRA/Administration/Application/Call
#> /tmp/Rtmp6NHFRA/Administration/Application/Formalities
#> /tmp/Rtmp6NHFRA/Administration/Application/CVs
#> /tmp/Rtmp6NHFRA/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp6NHFRA/Administration/Application/Application
#> /tmp/Rtmp6NHFRA/Administration/Application/Pre-analysis
#> /tmp/Rtmp6NHFRA/Administration/Application/For submission
#> /tmp/Rtmp6NHFRA/Administration/Budget
#> /tmp/Rtmp6NHFRA/Administration/Contracts and agreements
#> /tmp/Rtmp6NHFRA/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp6NHFRA/Administration/Status reports
#> /tmp/Rtmp6NHFRA/Administration/Logo and graphical materials
#> /tmp/Rtmp6NHFRA/Administration/Internal meetings
#> /tmp/Rtmp6NHFRA/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp6NHFRA/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp6NHFRA/Administration/Internal meetings/Minutes
#> /tmp/Rtmp6NHFRA/Materials
#> /tmp/Rtmp6NHFRA/Materials/Overall planning
#> /tmp/Rtmp6NHFRA/Materials/Consent form
#> /tmp/Rtmp6NHFRA/Materials/Ethical-GDPR approval
#> /tmp/Rtmp6NHFRA/Materials/Survey questionnaires
#> /tmp/Rtmp6NHFRA/Materials/Interview guides
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Staff
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Pupils
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Parents
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Researchers
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Leaders
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Teachers
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Principals
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Students
#> /tmp/Rtmp6NHFRA/Materials/Interview guides/Population
#> /tmp/Rtmp6NHFRA/Materials/Request of data from
#> /tmp/Rtmp6NHFRA/Materials/Literature review-design
#> /tmp/Rtmp6NHFRA/Materials/Intervention materials
#> /tmp/Rtmp6NHFRA/Materials/Randomizing participants
#> /tmp/Rtmp6NHFRA/Materials/Chapter overviews
#> /tmp/Rtmp6NHFRA/Literature
#> /tmp/Rtmp6NHFRA/Literature/Topic has policy relevance
#> /tmp/Rtmp6NHFRA/Literature/Pure theory and framework
#> /tmp/Rtmp6NHFRA/Literature/Similar empirical studies
#> /tmp/Rtmp6NHFRA/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp6NHFRA/Literature/Relevant analytic methodology
#> /tmp/Rtmp6NHFRA/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp6NHFRA/Data
#> /tmp/Rtmp6NHFRA/Data/Population data
#> /tmp/Rtmp6NHFRA/Data/Population data/Codebook
#> /tmp/Rtmp6NHFRA/Data/Sampling frame
#> /tmp/Rtmp6NHFRA/Data/Registry data
#> /tmp/Rtmp6NHFRA/Data/Collected respondent lists
#> /tmp/Rtmp6NHFRA/Data/Respondent list for survey system
#> /tmp/Rtmp6NHFRA/Data/Downloaded response data
#> /tmp/Rtmp6NHFRA/Data/Downloaded response data/Codebook
#> /tmp/Rtmp6NHFRA/Data/Qualitative data
#> /tmp/Rtmp6NHFRA/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp6NHFRA/Data/Qualitative data/Observational notes
#> /tmp/Rtmp6NHFRA/Data/Text corpus
#> /tmp/Rtmp6NHFRA/Data/PDF-reports
#> /tmp/Rtmp6NHFRA/Data/Prepared data
#> /tmp/Rtmp6NHFRA/Data/Prepared data/Codebooks
#> /tmp/Rtmp6NHFRA/Saros_SSN
#> /tmp/Rtmp6NHFRA/Saros_SSN/Scripts
#> /tmp/Rtmp6NHFRA/Saros_SSN/Resources
#> /tmp/Rtmp6NHFRA/Saros_SSN/Draft generations
#> /tmp/Rtmp6NHFRA/Saros_SSN/Draft generations/main
#> /tmp/Rtmp6NHFRA/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp6NHFRA/Saros_SSN/Drafts in editing
#> /tmp/Rtmp6NHFRA/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp6NHFRA/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp6NHFRA/Saros_SSN/Completed drafts
#> /tmp/Rtmp6NHFRA/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp6NHFRA/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp6NHFRA/Publications
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp6NHFRA/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp6NHFRA/Outreach
#> /tmp/Rtmp6NHFRA/Outreach/Research conference presentation
#> /tmp/Rtmp6NHFRA/Outreach/Research conference poster
#> /tmp/Rtmp6NHFRA/Outreach/Stakeholders and reference group
#> /tmp/Rtmp6NHFRA/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp6NHFRA/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp6NHFRA/Outreach/Public through mass media channels
#> /tmp/Rtmp6NHFRA/Other
```
