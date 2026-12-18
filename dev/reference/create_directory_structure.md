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
#> /tmp/RtmpyUSnXA/Administration
#> /tmp/RtmpyUSnXA/Administration/Application
#> /tmp/RtmpyUSnXA/Administration/Application/Call
#> /tmp/RtmpyUSnXA/Administration/Application/Formalities
#> /tmp/RtmpyUSnXA/Administration/Application/CVs
#> /tmp/RtmpyUSnXA/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpyUSnXA/Administration/Application/Application
#> /tmp/RtmpyUSnXA/Administration/Application/Pre-analysis
#> /tmp/RtmpyUSnXA/Administration/Application/For submission
#> /tmp/RtmpyUSnXA/Administration/Budget
#> /tmp/RtmpyUSnXA/Administration/Contracts and agreements
#> /tmp/RtmpyUSnXA/Administration/Invoices, accounting and receipts
#> /tmp/RtmpyUSnXA/Administration/Status reports
#> /tmp/RtmpyUSnXA/Administration/Logo and graphical materials
#> /tmp/RtmpyUSnXA/Administration/Internal meetings
#> /tmp/RtmpyUSnXA/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpyUSnXA/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpyUSnXA/Administration/Internal meetings/Minutes
#> /tmp/RtmpyUSnXA/Materials
#> /tmp/RtmpyUSnXA/Materials/Overall planning
#> /tmp/RtmpyUSnXA/Materials/Consent form
#> /tmp/RtmpyUSnXA/Materials/Ethical-GDPR approval
#> /tmp/RtmpyUSnXA/Materials/Survey questionnaires
#> /tmp/RtmpyUSnXA/Materials/Interview guides
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Staff
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Pupils
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Parents
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Researchers
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Leaders
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Teachers
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Principals
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Students
#> /tmp/RtmpyUSnXA/Materials/Interview guides/Population
#> /tmp/RtmpyUSnXA/Materials/Request of data from
#> /tmp/RtmpyUSnXA/Materials/Literature review-design
#> /tmp/RtmpyUSnXA/Materials/Intervention materials
#> /tmp/RtmpyUSnXA/Materials/Randomizing participants
#> /tmp/RtmpyUSnXA/Materials/Chapter overviews
#> /tmp/RtmpyUSnXA/Literature
#> /tmp/RtmpyUSnXA/Literature/Topic has policy relevance
#> /tmp/RtmpyUSnXA/Literature/Pure theory and framework
#> /tmp/RtmpyUSnXA/Literature/Similar empirical studies
#> /tmp/RtmpyUSnXA/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpyUSnXA/Literature/Relevant analytic methodology
#> /tmp/RtmpyUSnXA/Literature/Unprocessed (remove from here)
#> /tmp/RtmpyUSnXA/Data
#> /tmp/RtmpyUSnXA/Data/Population data
#> /tmp/RtmpyUSnXA/Data/Population data/Codebook
#> /tmp/RtmpyUSnXA/Data/Sampling frame
#> /tmp/RtmpyUSnXA/Data/Registry data
#> /tmp/RtmpyUSnXA/Data/Collected respondent lists
#> /tmp/RtmpyUSnXA/Data/Respondent list for survey system
#> /tmp/RtmpyUSnXA/Data/Downloaded response data
#> /tmp/RtmpyUSnXA/Data/Downloaded response data/Codebook
#> /tmp/RtmpyUSnXA/Data/Qualitative data
#> /tmp/RtmpyUSnXA/Data/Qualitative data/Interview recordings
#> /tmp/RtmpyUSnXA/Data/Qualitative data/Observational notes
#> /tmp/RtmpyUSnXA/Data/Text corpus
#> /tmp/RtmpyUSnXA/Data/PDF-reports
#> /tmp/RtmpyUSnXA/Data/Prepared data
#> /tmp/RtmpyUSnXA/Data/Prepared data/Codebooks
#> /tmp/RtmpyUSnXA/Saros_SSN
#> /tmp/RtmpyUSnXA/Saros_SSN/Scripts
#> /tmp/RtmpyUSnXA/Saros_SSN/Resources
#> /tmp/RtmpyUSnXA/Saros_SSN/Draft generations
#> /tmp/RtmpyUSnXA/Saros_SSN/Draft generations/main
#> /tmp/RtmpyUSnXA/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpyUSnXA/Saros_SSN/Drafts in editing
#> /tmp/RtmpyUSnXA/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpyUSnXA/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpyUSnXA/Saros_SSN/Completed drafts
#> /tmp/RtmpyUSnXA/Saros_SSN/Completed drafts/main
#> /tmp/RtmpyUSnXA/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpyUSnXA/Publications
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpyUSnXA/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpyUSnXA/Outreach
#> /tmp/RtmpyUSnXA/Outreach/Research conference presentation
#> /tmp/RtmpyUSnXA/Outreach/Research conference poster
#> /tmp/RtmpyUSnXA/Outreach/Stakeholders and reference group
#> /tmp/RtmpyUSnXA/Outreach/Stakeholders' communication channels
#> /tmp/RtmpyUSnXA/Outreach/Practitioners and special interest channels
#> /tmp/RtmpyUSnXA/Outreach/Public through mass media channels
#> /tmp/RtmpyUSnXA/Other
```
