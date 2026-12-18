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
#> /tmp/Rtmp8oA4hJ/Administration
#> /tmp/Rtmp8oA4hJ/Administration/Application
#> /tmp/Rtmp8oA4hJ/Administration/Application/Call
#> /tmp/Rtmp8oA4hJ/Administration/Application/Formalities
#> /tmp/Rtmp8oA4hJ/Administration/Application/CVs
#> /tmp/Rtmp8oA4hJ/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp8oA4hJ/Administration/Application/Application
#> /tmp/Rtmp8oA4hJ/Administration/Application/Pre-analysis
#> /tmp/Rtmp8oA4hJ/Administration/Application/For submission
#> /tmp/Rtmp8oA4hJ/Administration/Budget
#> /tmp/Rtmp8oA4hJ/Administration/Contracts and agreements
#> /tmp/Rtmp8oA4hJ/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp8oA4hJ/Administration/Status reports
#> /tmp/Rtmp8oA4hJ/Administration/Logo and graphical materials
#> /tmp/Rtmp8oA4hJ/Administration/Internal meetings
#> /tmp/Rtmp8oA4hJ/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp8oA4hJ/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp8oA4hJ/Administration/Internal meetings/Minutes
#> /tmp/Rtmp8oA4hJ/Materials
#> /tmp/Rtmp8oA4hJ/Materials/Overall planning
#> /tmp/Rtmp8oA4hJ/Materials/Consent form
#> /tmp/Rtmp8oA4hJ/Materials/Ethical-GDPR approval
#> /tmp/Rtmp8oA4hJ/Materials/Survey questionnaires
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Staff
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Pupils
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Parents
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Researchers
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Leaders
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Teachers
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Principals
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Students
#> /tmp/Rtmp8oA4hJ/Materials/Interview guides/Population
#> /tmp/Rtmp8oA4hJ/Materials/Request of data from
#> /tmp/Rtmp8oA4hJ/Materials/Literature review-design
#> /tmp/Rtmp8oA4hJ/Materials/Intervention materials
#> /tmp/Rtmp8oA4hJ/Materials/Randomizing participants
#> /tmp/Rtmp8oA4hJ/Materials/Chapter overviews
#> /tmp/Rtmp8oA4hJ/Literature
#> /tmp/Rtmp8oA4hJ/Literature/Topic has policy relevance
#> /tmp/Rtmp8oA4hJ/Literature/Pure theory and framework
#> /tmp/Rtmp8oA4hJ/Literature/Similar empirical studies
#> /tmp/Rtmp8oA4hJ/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp8oA4hJ/Literature/Relevant analytic methodology
#> /tmp/Rtmp8oA4hJ/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp8oA4hJ/Data
#> /tmp/Rtmp8oA4hJ/Data/Population data
#> /tmp/Rtmp8oA4hJ/Data/Population data/Codebook
#> /tmp/Rtmp8oA4hJ/Data/Sampling frame
#> /tmp/Rtmp8oA4hJ/Data/Registry data
#> /tmp/Rtmp8oA4hJ/Data/Collected respondent lists
#> /tmp/Rtmp8oA4hJ/Data/Respondent list for survey system
#> /tmp/Rtmp8oA4hJ/Data/Downloaded response data
#> /tmp/Rtmp8oA4hJ/Data/Downloaded response data/Codebook
#> /tmp/Rtmp8oA4hJ/Data/Qualitative data
#> /tmp/Rtmp8oA4hJ/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp8oA4hJ/Data/Qualitative data/Observational notes
#> /tmp/Rtmp8oA4hJ/Data/Text corpus
#> /tmp/Rtmp8oA4hJ/Data/PDF-reports
#> /tmp/Rtmp8oA4hJ/Data/Prepared data
#> /tmp/Rtmp8oA4hJ/Data/Prepared data/Codebooks
#> /tmp/Rtmp8oA4hJ/Saros_SSN
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Scripts
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Resources
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Draft generations
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Draft generations/main
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Drafts in editing
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Completed drafts
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp8oA4hJ/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp8oA4hJ/Publications
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp8oA4hJ/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp8oA4hJ/Outreach
#> /tmp/Rtmp8oA4hJ/Outreach/Research conference presentation
#> /tmp/Rtmp8oA4hJ/Outreach/Research conference poster
#> /tmp/Rtmp8oA4hJ/Outreach/Stakeholders and reference group
#> /tmp/Rtmp8oA4hJ/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp8oA4hJ/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp8oA4hJ/Outreach/Public through mass media channels
#> /tmp/Rtmp8oA4hJ/Other
```
