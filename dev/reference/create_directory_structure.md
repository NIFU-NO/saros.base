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
#> /tmp/RtmpMb8A8r/Administration
#> /tmp/RtmpMb8A8r/Administration/Application
#> /tmp/RtmpMb8A8r/Administration/Application/Call
#> /tmp/RtmpMb8A8r/Administration/Application/Formalities
#> /tmp/RtmpMb8A8r/Administration/Application/CVs
#> /tmp/RtmpMb8A8r/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpMb8A8r/Administration/Application/Application
#> /tmp/RtmpMb8A8r/Administration/Application/Pre-analysis
#> /tmp/RtmpMb8A8r/Administration/Application/For submission
#> /tmp/RtmpMb8A8r/Administration/Budget
#> /tmp/RtmpMb8A8r/Administration/Contracts and agreements
#> /tmp/RtmpMb8A8r/Administration/Invoices, accounting and receipts
#> /tmp/RtmpMb8A8r/Administration/Status reports
#> /tmp/RtmpMb8A8r/Administration/Logo and graphical materials
#> /tmp/RtmpMb8A8r/Administration/Internal meetings
#> /tmp/RtmpMb8A8r/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpMb8A8r/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpMb8A8r/Administration/Internal meetings/Minutes
#> /tmp/RtmpMb8A8r/Materials
#> /tmp/RtmpMb8A8r/Materials/Overall planning
#> /tmp/RtmpMb8A8r/Materials/Consent form
#> /tmp/RtmpMb8A8r/Materials/Ethical-GDPR approval
#> /tmp/RtmpMb8A8r/Materials/Survey questionnaires
#> /tmp/RtmpMb8A8r/Materials/Interview guides
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Staff
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Pupils
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Parents
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Researchers
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Leaders
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Teachers
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Principals
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Students
#> /tmp/RtmpMb8A8r/Materials/Interview guides/Population
#> /tmp/RtmpMb8A8r/Materials/Request of data from
#> /tmp/RtmpMb8A8r/Materials/Literature review-design
#> /tmp/RtmpMb8A8r/Materials/Intervention materials
#> /tmp/RtmpMb8A8r/Materials/Randomizing participants
#> /tmp/RtmpMb8A8r/Materials/Chapter overviews
#> /tmp/RtmpMb8A8r/Literature
#> /tmp/RtmpMb8A8r/Literature/Topic has policy relevance
#> /tmp/RtmpMb8A8r/Literature/Pure theory and framework
#> /tmp/RtmpMb8A8r/Literature/Similar empirical studies
#> /tmp/RtmpMb8A8r/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpMb8A8r/Literature/Relevant analytic methodology
#> /tmp/RtmpMb8A8r/Literature/Unprocessed (remove from here)
#> /tmp/RtmpMb8A8r/Data
#> /tmp/RtmpMb8A8r/Data/Population data
#> /tmp/RtmpMb8A8r/Data/Population data/Codebook
#> /tmp/RtmpMb8A8r/Data/Sampling frame
#> /tmp/RtmpMb8A8r/Data/Registry data
#> /tmp/RtmpMb8A8r/Data/Collected respondent lists
#> /tmp/RtmpMb8A8r/Data/Respondent list for survey system
#> /tmp/RtmpMb8A8r/Data/Downloaded response data
#> /tmp/RtmpMb8A8r/Data/Downloaded response data/Codebook
#> /tmp/RtmpMb8A8r/Data/Qualitative data
#> /tmp/RtmpMb8A8r/Data/Qualitative data/Interview recordings
#> /tmp/RtmpMb8A8r/Data/Qualitative data/Observational notes
#> /tmp/RtmpMb8A8r/Data/Text corpus
#> /tmp/RtmpMb8A8r/Data/PDF-reports
#> /tmp/RtmpMb8A8r/Data/Prepared data
#> /tmp/RtmpMb8A8r/Data/Prepared data/Codebooks
#> /tmp/RtmpMb8A8r/Saros_SSN
#> /tmp/RtmpMb8A8r/Saros_SSN/Scripts
#> /tmp/RtmpMb8A8r/Saros_SSN/Resources
#> /tmp/RtmpMb8A8r/Saros_SSN/Draft generations
#> /tmp/RtmpMb8A8r/Saros_SSN/Draft generations/main
#> /tmp/RtmpMb8A8r/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpMb8A8r/Saros_SSN/Drafts in editing
#> /tmp/RtmpMb8A8r/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpMb8A8r/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpMb8A8r/Saros_SSN/Completed drafts
#> /tmp/RtmpMb8A8r/Saros_SSN/Completed drafts/main
#> /tmp/RtmpMb8A8r/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpMb8A8r/Publications
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpMb8A8r/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpMb8A8r/Outreach
#> /tmp/RtmpMb8A8r/Outreach/Research conference presentation
#> /tmp/RtmpMb8A8r/Outreach/Research conference poster
#> /tmp/RtmpMb8A8r/Outreach/Stakeholders and reference group
#> /tmp/RtmpMb8A8r/Outreach/Stakeholders' communication channels
#> /tmp/RtmpMb8A8r/Outreach/Practitioners and special interest channels
#> /tmp/RtmpMb8A8r/Outreach/Public through mass media channels
#> /tmp/RtmpMb8A8r/Other
```
