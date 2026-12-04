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
#> /tmp/RtmpMdSEsG/Administration
#> /tmp/RtmpMdSEsG/Administration/Application
#> /tmp/RtmpMdSEsG/Administration/Application/Call
#> /tmp/RtmpMdSEsG/Administration/Application/Formalities
#> /tmp/RtmpMdSEsG/Administration/Application/CVs
#> /tmp/RtmpMdSEsG/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpMdSEsG/Administration/Application/Application
#> /tmp/RtmpMdSEsG/Administration/Application/Pre-analysis
#> /tmp/RtmpMdSEsG/Administration/Application/For submission
#> /tmp/RtmpMdSEsG/Administration/Budget
#> /tmp/RtmpMdSEsG/Administration/Contracts and agreements
#> /tmp/RtmpMdSEsG/Administration/Invoices, accounting and receipts
#> /tmp/RtmpMdSEsG/Administration/Status reports
#> /tmp/RtmpMdSEsG/Administration/Logo and graphical materials
#> /tmp/RtmpMdSEsG/Administration/Internal meetings
#> /tmp/RtmpMdSEsG/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpMdSEsG/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpMdSEsG/Administration/Internal meetings/Minutes
#> /tmp/RtmpMdSEsG/Materials
#> /tmp/RtmpMdSEsG/Materials/Overall planning
#> /tmp/RtmpMdSEsG/Materials/Consent form
#> /tmp/RtmpMdSEsG/Materials/Ethical-GDPR approval
#> /tmp/RtmpMdSEsG/Materials/Survey questionnaires
#> /tmp/RtmpMdSEsG/Materials/Interview guides
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Staff
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Pupils
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Parents
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Researchers
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Leaders
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Teachers
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Principals
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Students
#> /tmp/RtmpMdSEsG/Materials/Interview guides/Population
#> /tmp/RtmpMdSEsG/Materials/Request of data from
#> /tmp/RtmpMdSEsG/Materials/Literature review-design
#> /tmp/RtmpMdSEsG/Materials/Intervention materials
#> /tmp/RtmpMdSEsG/Materials/Randomizing participants
#> /tmp/RtmpMdSEsG/Materials/Chapter overviews
#> /tmp/RtmpMdSEsG/Literature
#> /tmp/RtmpMdSEsG/Literature/Topic has policy relevance
#> /tmp/RtmpMdSEsG/Literature/Pure theory and framework
#> /tmp/RtmpMdSEsG/Literature/Similar empirical studies
#> /tmp/RtmpMdSEsG/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpMdSEsG/Literature/Relevant analytic methodology
#> /tmp/RtmpMdSEsG/Literature/Unprocessed (remove from here)
#> /tmp/RtmpMdSEsG/Data
#> /tmp/RtmpMdSEsG/Data/Population data
#> /tmp/RtmpMdSEsG/Data/Population data/Codebook
#> /tmp/RtmpMdSEsG/Data/Sampling frame
#> /tmp/RtmpMdSEsG/Data/Registry data
#> /tmp/RtmpMdSEsG/Data/Collected respondent lists
#> /tmp/RtmpMdSEsG/Data/Respondent list for survey system
#> /tmp/RtmpMdSEsG/Data/Downloaded response data
#> /tmp/RtmpMdSEsG/Data/Downloaded response data/Codebook
#> /tmp/RtmpMdSEsG/Data/Qualitative data
#> /tmp/RtmpMdSEsG/Data/Qualitative data/Interview recordings
#> /tmp/RtmpMdSEsG/Data/Qualitative data/Observational notes
#> /tmp/RtmpMdSEsG/Data/Text corpus
#> /tmp/RtmpMdSEsG/Data/PDF-reports
#> /tmp/RtmpMdSEsG/Data/Prepared data
#> /tmp/RtmpMdSEsG/Data/Prepared data/Codebooks
#> /tmp/RtmpMdSEsG/Saros_SSN
#> /tmp/RtmpMdSEsG/Saros_SSN/Scripts
#> /tmp/RtmpMdSEsG/Saros_SSN/Resources
#> /tmp/RtmpMdSEsG/Saros_SSN/Draft generations
#> /tmp/RtmpMdSEsG/Saros_SSN/Draft generations/main
#> /tmp/RtmpMdSEsG/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpMdSEsG/Saros_SSN/Drafts in editing
#> /tmp/RtmpMdSEsG/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpMdSEsG/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpMdSEsG/Saros_SSN/Completed drafts
#> /tmp/RtmpMdSEsG/Saros_SSN/Completed drafts/main
#> /tmp/RtmpMdSEsG/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpMdSEsG/Publications
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpMdSEsG/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpMdSEsG/Outreach
#> /tmp/RtmpMdSEsG/Outreach/Research conference presentation
#> /tmp/RtmpMdSEsG/Outreach/Research conference poster
#> /tmp/RtmpMdSEsG/Outreach/Stakeholders and reference group
#> /tmp/RtmpMdSEsG/Outreach/Stakeholders' communication channels
#> /tmp/RtmpMdSEsG/Outreach/Practitioners and special interest channels
#> /tmp/RtmpMdSEsG/Outreach/Public through mass media channels
#> /tmp/RtmpMdSEsG/Other
```
