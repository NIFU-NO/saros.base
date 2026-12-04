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
#> /tmp/RtmpeDEPaU/Administration
#> /tmp/RtmpeDEPaU/Administration/Application
#> /tmp/RtmpeDEPaU/Administration/Application/Call
#> /tmp/RtmpeDEPaU/Administration/Application/Formalities
#> /tmp/RtmpeDEPaU/Administration/Application/CVs
#> /tmp/RtmpeDEPaU/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpeDEPaU/Administration/Application/Application
#> /tmp/RtmpeDEPaU/Administration/Application/Pre-analysis
#> /tmp/RtmpeDEPaU/Administration/Application/For submission
#> /tmp/RtmpeDEPaU/Administration/Budget
#> /tmp/RtmpeDEPaU/Administration/Contracts and agreements
#> /tmp/RtmpeDEPaU/Administration/Invoices, accounting and receipts
#> /tmp/RtmpeDEPaU/Administration/Status reports
#> /tmp/RtmpeDEPaU/Administration/Logo and graphical materials
#> /tmp/RtmpeDEPaU/Administration/Internal meetings
#> /tmp/RtmpeDEPaU/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpeDEPaU/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpeDEPaU/Administration/Internal meetings/Minutes
#> /tmp/RtmpeDEPaU/Materials
#> /tmp/RtmpeDEPaU/Materials/Overall planning
#> /tmp/RtmpeDEPaU/Materials/Consent form
#> /tmp/RtmpeDEPaU/Materials/Ethical-GDPR approval
#> /tmp/RtmpeDEPaU/Materials/Survey questionnaires
#> /tmp/RtmpeDEPaU/Materials/Interview guides
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Staff
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Pupils
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Parents
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Researchers
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Leaders
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Teachers
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Principals
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Students
#> /tmp/RtmpeDEPaU/Materials/Interview guides/Population
#> /tmp/RtmpeDEPaU/Materials/Request of data from
#> /tmp/RtmpeDEPaU/Materials/Literature review-design
#> /tmp/RtmpeDEPaU/Materials/Intervention materials
#> /tmp/RtmpeDEPaU/Materials/Randomizing participants
#> /tmp/RtmpeDEPaU/Materials/Chapter overviews
#> /tmp/RtmpeDEPaU/Literature
#> /tmp/RtmpeDEPaU/Literature/Topic has policy relevance
#> /tmp/RtmpeDEPaU/Literature/Pure theory and framework
#> /tmp/RtmpeDEPaU/Literature/Similar empirical studies
#> /tmp/RtmpeDEPaU/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpeDEPaU/Literature/Relevant analytic methodology
#> /tmp/RtmpeDEPaU/Literature/Unprocessed (remove from here)
#> /tmp/RtmpeDEPaU/Data
#> /tmp/RtmpeDEPaU/Data/Population data
#> /tmp/RtmpeDEPaU/Data/Population data/Codebook
#> /tmp/RtmpeDEPaU/Data/Sampling frame
#> /tmp/RtmpeDEPaU/Data/Registry data
#> /tmp/RtmpeDEPaU/Data/Collected respondent lists
#> /tmp/RtmpeDEPaU/Data/Respondent list for survey system
#> /tmp/RtmpeDEPaU/Data/Downloaded response data
#> /tmp/RtmpeDEPaU/Data/Downloaded response data/Codebook
#> /tmp/RtmpeDEPaU/Data/Qualitative data
#> /tmp/RtmpeDEPaU/Data/Qualitative data/Interview recordings
#> /tmp/RtmpeDEPaU/Data/Qualitative data/Observational notes
#> /tmp/RtmpeDEPaU/Data/Text corpus
#> /tmp/RtmpeDEPaU/Data/PDF-reports
#> /tmp/RtmpeDEPaU/Data/Prepared data
#> /tmp/RtmpeDEPaU/Data/Prepared data/Codebooks
#> /tmp/RtmpeDEPaU/Saros_SSN
#> /tmp/RtmpeDEPaU/Saros_SSN/Scripts
#> /tmp/RtmpeDEPaU/Saros_SSN/Resources
#> /tmp/RtmpeDEPaU/Saros_SSN/Draft generations
#> /tmp/RtmpeDEPaU/Saros_SSN/Draft generations/main
#> /tmp/RtmpeDEPaU/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpeDEPaU/Saros_SSN/Drafts in editing
#> /tmp/RtmpeDEPaU/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpeDEPaU/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpeDEPaU/Saros_SSN/Completed drafts
#> /tmp/RtmpeDEPaU/Saros_SSN/Completed drafts/main
#> /tmp/RtmpeDEPaU/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpeDEPaU/Publications
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpeDEPaU/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpeDEPaU/Outreach
#> /tmp/RtmpeDEPaU/Outreach/Research conference presentation
#> /tmp/RtmpeDEPaU/Outreach/Research conference poster
#> /tmp/RtmpeDEPaU/Outreach/Stakeholders and reference group
#> /tmp/RtmpeDEPaU/Outreach/Stakeholders' communication channels
#> /tmp/RtmpeDEPaU/Outreach/Practitioners and special interest channels
#> /tmp/RtmpeDEPaU/Outreach/Public through mass media channels
#> /tmp/RtmpeDEPaU/Other
```
