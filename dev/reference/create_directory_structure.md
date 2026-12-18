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
#> /tmp/RtmpzKLycL/Administration
#> /tmp/RtmpzKLycL/Administration/Application
#> /tmp/RtmpzKLycL/Administration/Application/Call
#> /tmp/RtmpzKLycL/Administration/Application/Formalities
#> /tmp/RtmpzKLycL/Administration/Application/CVs
#> /tmp/RtmpzKLycL/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpzKLycL/Administration/Application/Application
#> /tmp/RtmpzKLycL/Administration/Application/Pre-analysis
#> /tmp/RtmpzKLycL/Administration/Application/For submission
#> /tmp/RtmpzKLycL/Administration/Budget
#> /tmp/RtmpzKLycL/Administration/Contracts and agreements
#> /tmp/RtmpzKLycL/Administration/Invoices, accounting and receipts
#> /tmp/RtmpzKLycL/Administration/Status reports
#> /tmp/RtmpzKLycL/Administration/Logo and graphical materials
#> /tmp/RtmpzKLycL/Administration/Internal meetings
#> /tmp/RtmpzKLycL/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpzKLycL/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpzKLycL/Administration/Internal meetings/Minutes
#> /tmp/RtmpzKLycL/Materials
#> /tmp/RtmpzKLycL/Materials/Overall planning
#> /tmp/RtmpzKLycL/Materials/Consent form
#> /tmp/RtmpzKLycL/Materials/Ethical-GDPR approval
#> /tmp/RtmpzKLycL/Materials/Survey questionnaires
#> /tmp/RtmpzKLycL/Materials/Interview guides
#> /tmp/RtmpzKLycL/Materials/Interview guides/Staff
#> /tmp/RtmpzKLycL/Materials/Interview guides/Pupils
#> /tmp/RtmpzKLycL/Materials/Interview guides/Parents
#> /tmp/RtmpzKLycL/Materials/Interview guides/Researchers
#> /tmp/RtmpzKLycL/Materials/Interview guides/Leaders
#> /tmp/RtmpzKLycL/Materials/Interview guides/Teachers
#> /tmp/RtmpzKLycL/Materials/Interview guides/Principals
#> /tmp/RtmpzKLycL/Materials/Interview guides/Students
#> /tmp/RtmpzKLycL/Materials/Interview guides/Population
#> /tmp/RtmpzKLycL/Materials/Request of data from
#> /tmp/RtmpzKLycL/Materials/Literature review-design
#> /tmp/RtmpzKLycL/Materials/Intervention materials
#> /tmp/RtmpzKLycL/Materials/Randomizing participants
#> /tmp/RtmpzKLycL/Materials/Chapter overviews
#> /tmp/RtmpzKLycL/Literature
#> /tmp/RtmpzKLycL/Literature/Topic has policy relevance
#> /tmp/RtmpzKLycL/Literature/Pure theory and framework
#> /tmp/RtmpzKLycL/Literature/Similar empirical studies
#> /tmp/RtmpzKLycL/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpzKLycL/Literature/Relevant analytic methodology
#> /tmp/RtmpzKLycL/Literature/Unprocessed (remove from here)
#> /tmp/RtmpzKLycL/Data
#> /tmp/RtmpzKLycL/Data/Population data
#> /tmp/RtmpzKLycL/Data/Population data/Codebook
#> /tmp/RtmpzKLycL/Data/Sampling frame
#> /tmp/RtmpzKLycL/Data/Registry data
#> /tmp/RtmpzKLycL/Data/Collected respondent lists
#> /tmp/RtmpzKLycL/Data/Respondent list for survey system
#> /tmp/RtmpzKLycL/Data/Downloaded response data
#> /tmp/RtmpzKLycL/Data/Downloaded response data/Codebook
#> /tmp/RtmpzKLycL/Data/Qualitative data
#> /tmp/RtmpzKLycL/Data/Qualitative data/Interview recordings
#> /tmp/RtmpzKLycL/Data/Qualitative data/Observational notes
#> /tmp/RtmpzKLycL/Data/Text corpus
#> /tmp/RtmpzKLycL/Data/PDF-reports
#> /tmp/RtmpzKLycL/Data/Prepared data
#> /tmp/RtmpzKLycL/Data/Prepared data/Codebooks
#> /tmp/RtmpzKLycL/Saros_SSN
#> /tmp/RtmpzKLycL/Saros_SSN/Scripts
#> /tmp/RtmpzKLycL/Saros_SSN/Resources
#> /tmp/RtmpzKLycL/Saros_SSN/Draft generations
#> /tmp/RtmpzKLycL/Saros_SSN/Draft generations/main
#> /tmp/RtmpzKLycL/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpzKLycL/Saros_SSN/Drafts in editing
#> /tmp/RtmpzKLycL/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpzKLycL/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpzKLycL/Saros_SSN/Completed drafts
#> /tmp/RtmpzKLycL/Saros_SSN/Completed drafts/main
#> /tmp/RtmpzKLycL/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpzKLycL/Publications
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpzKLycL/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpzKLycL/Outreach
#> /tmp/RtmpzKLycL/Outreach/Research conference presentation
#> /tmp/RtmpzKLycL/Outreach/Research conference poster
#> /tmp/RtmpzKLycL/Outreach/Stakeholders and reference group
#> /tmp/RtmpzKLycL/Outreach/Stakeholders' communication channels
#> /tmp/RtmpzKLycL/Outreach/Practitioners and special interest channels
#> /tmp/RtmpzKLycL/Outreach/Public through mass media channels
#> /tmp/RtmpzKLycL/Other
```
