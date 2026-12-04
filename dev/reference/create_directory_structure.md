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
#> /tmp/RtmpP9piHk/Administration
#> /tmp/RtmpP9piHk/Administration/Application
#> /tmp/RtmpP9piHk/Administration/Application/Call
#> /tmp/RtmpP9piHk/Administration/Application/Formalities
#> /tmp/RtmpP9piHk/Administration/Application/CVs
#> /tmp/RtmpP9piHk/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpP9piHk/Administration/Application/Application
#> /tmp/RtmpP9piHk/Administration/Application/Pre-analysis
#> /tmp/RtmpP9piHk/Administration/Application/For submission
#> /tmp/RtmpP9piHk/Administration/Budget
#> /tmp/RtmpP9piHk/Administration/Contracts and agreements
#> /tmp/RtmpP9piHk/Administration/Invoices, accounting and receipts
#> /tmp/RtmpP9piHk/Administration/Status reports
#> /tmp/RtmpP9piHk/Administration/Logo and graphical materials
#> /tmp/RtmpP9piHk/Administration/Internal meetings
#> /tmp/RtmpP9piHk/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpP9piHk/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpP9piHk/Administration/Internal meetings/Minutes
#> /tmp/RtmpP9piHk/Materials
#> /tmp/RtmpP9piHk/Materials/Overall planning
#> /tmp/RtmpP9piHk/Materials/Consent form
#> /tmp/RtmpP9piHk/Materials/Ethical-GDPR approval
#> /tmp/RtmpP9piHk/Materials/Survey questionnaires
#> /tmp/RtmpP9piHk/Materials/Interview guides
#> /tmp/RtmpP9piHk/Materials/Interview guides/Staff
#> /tmp/RtmpP9piHk/Materials/Interview guides/Pupils
#> /tmp/RtmpP9piHk/Materials/Interview guides/Parents
#> /tmp/RtmpP9piHk/Materials/Interview guides/Researchers
#> /tmp/RtmpP9piHk/Materials/Interview guides/Leaders
#> /tmp/RtmpP9piHk/Materials/Interview guides/Teachers
#> /tmp/RtmpP9piHk/Materials/Interview guides/Principals
#> /tmp/RtmpP9piHk/Materials/Interview guides/Students
#> /tmp/RtmpP9piHk/Materials/Interview guides/Population
#> /tmp/RtmpP9piHk/Materials/Request of data from
#> /tmp/RtmpP9piHk/Materials/Literature review-design
#> /tmp/RtmpP9piHk/Materials/Intervention materials
#> /tmp/RtmpP9piHk/Materials/Randomizing participants
#> /tmp/RtmpP9piHk/Materials/Chapter overviews
#> /tmp/RtmpP9piHk/Literature
#> /tmp/RtmpP9piHk/Literature/Topic has policy relevance
#> /tmp/RtmpP9piHk/Literature/Pure theory and framework
#> /tmp/RtmpP9piHk/Literature/Similar empirical studies
#> /tmp/RtmpP9piHk/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpP9piHk/Literature/Relevant analytic methodology
#> /tmp/RtmpP9piHk/Literature/Unprocessed (remove from here)
#> /tmp/RtmpP9piHk/Data
#> /tmp/RtmpP9piHk/Data/Population data
#> /tmp/RtmpP9piHk/Data/Population data/Codebook
#> /tmp/RtmpP9piHk/Data/Sampling frame
#> /tmp/RtmpP9piHk/Data/Registry data
#> /tmp/RtmpP9piHk/Data/Collected respondent lists
#> /tmp/RtmpP9piHk/Data/Respondent list for survey system
#> /tmp/RtmpP9piHk/Data/Downloaded response data
#> /tmp/RtmpP9piHk/Data/Downloaded response data/Codebook
#> /tmp/RtmpP9piHk/Data/Qualitative data
#> /tmp/RtmpP9piHk/Data/Qualitative data/Interview recordings
#> /tmp/RtmpP9piHk/Data/Qualitative data/Observational notes
#> /tmp/RtmpP9piHk/Data/Text corpus
#> /tmp/RtmpP9piHk/Data/PDF-reports
#> /tmp/RtmpP9piHk/Data/Prepared data
#> /tmp/RtmpP9piHk/Data/Prepared data/Codebooks
#> /tmp/RtmpP9piHk/Saros_SSN
#> /tmp/RtmpP9piHk/Saros_SSN/Scripts
#> /tmp/RtmpP9piHk/Saros_SSN/Resources
#> /tmp/RtmpP9piHk/Saros_SSN/Draft generations
#> /tmp/RtmpP9piHk/Saros_SSN/Draft generations/main
#> /tmp/RtmpP9piHk/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpP9piHk/Saros_SSN/Drafts in editing
#> /tmp/RtmpP9piHk/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpP9piHk/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpP9piHk/Saros_SSN/Completed drafts
#> /tmp/RtmpP9piHk/Saros_SSN/Completed drafts/main
#> /tmp/RtmpP9piHk/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpP9piHk/Publications
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpP9piHk/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpP9piHk/Outreach
#> /tmp/RtmpP9piHk/Outreach/Research conference presentation
#> /tmp/RtmpP9piHk/Outreach/Research conference poster
#> /tmp/RtmpP9piHk/Outreach/Stakeholders and reference group
#> /tmp/RtmpP9piHk/Outreach/Stakeholders' communication channels
#> /tmp/RtmpP9piHk/Outreach/Practitioners and special interest channels
#> /tmp/RtmpP9piHk/Outreach/Public through mass media channels
#> /tmp/RtmpP9piHk/Other
```
