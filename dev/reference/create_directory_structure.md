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
#> /tmp/RtmpInVrYn/Administration
#> /tmp/RtmpInVrYn/Administration/Application
#> /tmp/RtmpInVrYn/Administration/Application/Call
#> /tmp/RtmpInVrYn/Administration/Application/Formalities
#> /tmp/RtmpInVrYn/Administration/Application/CVs
#> /tmp/RtmpInVrYn/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpInVrYn/Administration/Application/Application
#> /tmp/RtmpInVrYn/Administration/Application/Pre-analysis
#> /tmp/RtmpInVrYn/Administration/Application/For submission
#> /tmp/RtmpInVrYn/Administration/Budget
#> /tmp/RtmpInVrYn/Administration/Contracts and agreements
#> /tmp/RtmpInVrYn/Administration/Invoices, accounting and receipts
#> /tmp/RtmpInVrYn/Administration/Status reports
#> /tmp/RtmpInVrYn/Administration/Logo and graphical materials
#> /tmp/RtmpInVrYn/Administration/Internal meetings
#> /tmp/RtmpInVrYn/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpInVrYn/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpInVrYn/Administration/Internal meetings/Minutes
#> /tmp/RtmpInVrYn/Materials
#> /tmp/RtmpInVrYn/Materials/Overall planning
#> /tmp/RtmpInVrYn/Materials/Consent form
#> /tmp/RtmpInVrYn/Materials/Ethical-GDPR approval
#> /tmp/RtmpInVrYn/Materials/Survey questionnaires
#> /tmp/RtmpInVrYn/Materials/Interview guides
#> /tmp/RtmpInVrYn/Materials/Interview guides/Staff
#> /tmp/RtmpInVrYn/Materials/Interview guides/Pupils
#> /tmp/RtmpInVrYn/Materials/Interview guides/Parents
#> /tmp/RtmpInVrYn/Materials/Interview guides/Researchers
#> /tmp/RtmpInVrYn/Materials/Interview guides/Leaders
#> /tmp/RtmpInVrYn/Materials/Interview guides/Teachers
#> /tmp/RtmpInVrYn/Materials/Interview guides/Principals
#> /tmp/RtmpInVrYn/Materials/Interview guides/Students
#> /tmp/RtmpInVrYn/Materials/Interview guides/Population
#> /tmp/RtmpInVrYn/Materials/Request of data from
#> /tmp/RtmpInVrYn/Materials/Literature review-design
#> /tmp/RtmpInVrYn/Materials/Intervention materials
#> /tmp/RtmpInVrYn/Materials/Randomizing participants
#> /tmp/RtmpInVrYn/Materials/Chapter overviews
#> /tmp/RtmpInVrYn/Literature
#> /tmp/RtmpInVrYn/Literature/Topic has policy relevance
#> /tmp/RtmpInVrYn/Literature/Pure theory and framework
#> /tmp/RtmpInVrYn/Literature/Similar empirical studies
#> /tmp/RtmpInVrYn/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpInVrYn/Literature/Relevant analytic methodology
#> /tmp/RtmpInVrYn/Literature/Unprocessed (remove from here)
#> /tmp/RtmpInVrYn/Data
#> /tmp/RtmpInVrYn/Data/Population data
#> /tmp/RtmpInVrYn/Data/Population data/Codebook
#> /tmp/RtmpInVrYn/Data/Sampling frame
#> /tmp/RtmpInVrYn/Data/Registry data
#> /tmp/RtmpInVrYn/Data/Collected respondent lists
#> /tmp/RtmpInVrYn/Data/Respondent list for survey system
#> /tmp/RtmpInVrYn/Data/Downloaded response data
#> /tmp/RtmpInVrYn/Data/Downloaded response data/Codebook
#> /tmp/RtmpInVrYn/Data/Qualitative data
#> /tmp/RtmpInVrYn/Data/Qualitative data/Interview recordings
#> /tmp/RtmpInVrYn/Data/Qualitative data/Observational notes
#> /tmp/RtmpInVrYn/Data/Text corpus
#> /tmp/RtmpInVrYn/Data/PDF-reports
#> /tmp/RtmpInVrYn/Data/Prepared data
#> /tmp/RtmpInVrYn/Data/Prepared data/Codebooks
#> /tmp/RtmpInVrYn/Saros_SSN
#> /tmp/RtmpInVrYn/Saros_SSN/Scripts
#> /tmp/RtmpInVrYn/Saros_SSN/Resources
#> /tmp/RtmpInVrYn/Saros_SSN/Draft generations
#> /tmp/RtmpInVrYn/Saros_SSN/Draft generations/main
#> /tmp/RtmpInVrYn/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpInVrYn/Saros_SSN/Drafts in editing
#> /tmp/RtmpInVrYn/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpInVrYn/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpInVrYn/Saros_SSN/Completed drafts
#> /tmp/RtmpInVrYn/Saros_SSN/Completed drafts/main
#> /tmp/RtmpInVrYn/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpInVrYn/Publications
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpInVrYn/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpInVrYn/Outreach
#> /tmp/RtmpInVrYn/Outreach/Research conference presentation
#> /tmp/RtmpInVrYn/Outreach/Research conference poster
#> /tmp/RtmpInVrYn/Outreach/Stakeholders and reference group
#> /tmp/RtmpInVrYn/Outreach/Stakeholders' communication channels
#> /tmp/RtmpInVrYn/Outreach/Practitioners and special interest channels
#> /tmp/RtmpInVrYn/Outreach/Public through mass media channels
#> /tmp/RtmpInVrYn/Other
```
