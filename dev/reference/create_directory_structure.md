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
#> /tmp/RtmpfTimTC/Administration
#> /tmp/RtmpfTimTC/Administration/Application
#> /tmp/RtmpfTimTC/Administration/Application/Call
#> /tmp/RtmpfTimTC/Administration/Application/Formalities
#> /tmp/RtmpfTimTC/Administration/Application/CVs
#> /tmp/RtmpfTimTC/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpfTimTC/Administration/Application/Application
#> /tmp/RtmpfTimTC/Administration/Application/Pre-analysis
#> /tmp/RtmpfTimTC/Administration/Application/For submission
#> /tmp/RtmpfTimTC/Administration/Budget
#> /tmp/RtmpfTimTC/Administration/Contracts and agreements
#> /tmp/RtmpfTimTC/Administration/Invoices, accounting and receipts
#> /tmp/RtmpfTimTC/Administration/Status reports
#> /tmp/RtmpfTimTC/Administration/Logo and graphical materials
#> /tmp/RtmpfTimTC/Administration/Internal meetings
#> /tmp/RtmpfTimTC/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpfTimTC/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpfTimTC/Administration/Internal meetings/Minutes
#> /tmp/RtmpfTimTC/Materials
#> /tmp/RtmpfTimTC/Materials/Overall planning
#> /tmp/RtmpfTimTC/Materials/Consent form
#> /tmp/RtmpfTimTC/Materials/Ethical-GDPR approval
#> /tmp/RtmpfTimTC/Materials/Survey questionnaires
#> /tmp/RtmpfTimTC/Materials/Interview guides
#> /tmp/RtmpfTimTC/Materials/Interview guides/Staff
#> /tmp/RtmpfTimTC/Materials/Interview guides/Pupils
#> /tmp/RtmpfTimTC/Materials/Interview guides/Parents
#> /tmp/RtmpfTimTC/Materials/Interview guides/Researchers
#> /tmp/RtmpfTimTC/Materials/Interview guides/Leaders
#> /tmp/RtmpfTimTC/Materials/Interview guides/Teachers
#> /tmp/RtmpfTimTC/Materials/Interview guides/Principals
#> /tmp/RtmpfTimTC/Materials/Interview guides/Students
#> /tmp/RtmpfTimTC/Materials/Interview guides/Population
#> /tmp/RtmpfTimTC/Materials/Request of data from
#> /tmp/RtmpfTimTC/Materials/Literature review-design
#> /tmp/RtmpfTimTC/Materials/Intervention materials
#> /tmp/RtmpfTimTC/Materials/Randomizing participants
#> /tmp/RtmpfTimTC/Materials/Chapter overviews
#> /tmp/RtmpfTimTC/Literature
#> /tmp/RtmpfTimTC/Literature/Topic has policy relevance
#> /tmp/RtmpfTimTC/Literature/Pure theory and framework
#> /tmp/RtmpfTimTC/Literature/Similar empirical studies
#> /tmp/RtmpfTimTC/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpfTimTC/Literature/Relevant analytic methodology
#> /tmp/RtmpfTimTC/Literature/Unprocessed (remove from here)
#> /tmp/RtmpfTimTC/Data
#> /tmp/RtmpfTimTC/Data/Population data
#> /tmp/RtmpfTimTC/Data/Population data/Codebook
#> /tmp/RtmpfTimTC/Data/Sampling frame
#> /tmp/RtmpfTimTC/Data/Registry data
#> /tmp/RtmpfTimTC/Data/Collected respondent lists
#> /tmp/RtmpfTimTC/Data/Respondent list for survey system
#> /tmp/RtmpfTimTC/Data/Downloaded response data
#> /tmp/RtmpfTimTC/Data/Downloaded response data/Codebook
#> /tmp/RtmpfTimTC/Data/Qualitative data
#> /tmp/RtmpfTimTC/Data/Qualitative data/Interview recordings
#> /tmp/RtmpfTimTC/Data/Qualitative data/Observational notes
#> /tmp/RtmpfTimTC/Data/Text corpus
#> /tmp/RtmpfTimTC/Data/PDF-reports
#> /tmp/RtmpfTimTC/Data/Prepared data
#> /tmp/RtmpfTimTC/Data/Prepared data/Codebooks
#> /tmp/RtmpfTimTC/Saros_SSN
#> /tmp/RtmpfTimTC/Saros_SSN/Scripts
#> /tmp/RtmpfTimTC/Saros_SSN/Resources
#> /tmp/RtmpfTimTC/Saros_SSN/Draft generations
#> /tmp/RtmpfTimTC/Saros_SSN/Draft generations/main
#> /tmp/RtmpfTimTC/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpfTimTC/Saros_SSN/Drafts in editing
#> /tmp/RtmpfTimTC/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpfTimTC/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpfTimTC/Saros_SSN/Completed drafts
#> /tmp/RtmpfTimTC/Saros_SSN/Completed drafts/main
#> /tmp/RtmpfTimTC/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpfTimTC/Publications
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpfTimTC/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpfTimTC/Outreach
#> /tmp/RtmpfTimTC/Outreach/Research conference presentation
#> /tmp/RtmpfTimTC/Outreach/Research conference poster
#> /tmp/RtmpfTimTC/Outreach/Stakeholders and reference group
#> /tmp/RtmpfTimTC/Outreach/Stakeholders' communication channels
#> /tmp/RtmpfTimTC/Outreach/Practitioners and special interest channels
#> /tmp/RtmpfTimTC/Outreach/Public through mass media channels
#> /tmp/RtmpfTimTC/Other
```
