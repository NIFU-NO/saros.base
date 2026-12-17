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
#> /tmp/RtmpY24bpf/Administration
#> /tmp/RtmpY24bpf/Administration/Application
#> /tmp/RtmpY24bpf/Administration/Application/Call
#> /tmp/RtmpY24bpf/Administration/Application/Formalities
#> /tmp/RtmpY24bpf/Administration/Application/CVs
#> /tmp/RtmpY24bpf/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpY24bpf/Administration/Application/Application
#> /tmp/RtmpY24bpf/Administration/Application/Pre-analysis
#> /tmp/RtmpY24bpf/Administration/Application/For submission
#> /tmp/RtmpY24bpf/Administration/Budget
#> /tmp/RtmpY24bpf/Administration/Contracts and agreements
#> /tmp/RtmpY24bpf/Administration/Invoices, accounting and receipts
#> /tmp/RtmpY24bpf/Administration/Status reports
#> /tmp/RtmpY24bpf/Administration/Logo and graphical materials
#> /tmp/RtmpY24bpf/Administration/Internal meetings
#> /tmp/RtmpY24bpf/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpY24bpf/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpY24bpf/Administration/Internal meetings/Minutes
#> /tmp/RtmpY24bpf/Materials
#> /tmp/RtmpY24bpf/Materials/Overall planning
#> /tmp/RtmpY24bpf/Materials/Consent form
#> /tmp/RtmpY24bpf/Materials/Ethical-GDPR approval
#> /tmp/RtmpY24bpf/Materials/Survey questionnaires
#> /tmp/RtmpY24bpf/Materials/Interview guides
#> /tmp/RtmpY24bpf/Materials/Interview guides/Staff
#> /tmp/RtmpY24bpf/Materials/Interview guides/Pupils
#> /tmp/RtmpY24bpf/Materials/Interview guides/Parents
#> /tmp/RtmpY24bpf/Materials/Interview guides/Researchers
#> /tmp/RtmpY24bpf/Materials/Interview guides/Leaders
#> /tmp/RtmpY24bpf/Materials/Interview guides/Teachers
#> /tmp/RtmpY24bpf/Materials/Interview guides/Principals
#> /tmp/RtmpY24bpf/Materials/Interview guides/Students
#> /tmp/RtmpY24bpf/Materials/Interview guides/Population
#> /tmp/RtmpY24bpf/Materials/Request of data from
#> /tmp/RtmpY24bpf/Materials/Literature review-design
#> /tmp/RtmpY24bpf/Materials/Intervention materials
#> /tmp/RtmpY24bpf/Materials/Randomizing participants
#> /tmp/RtmpY24bpf/Materials/Chapter overviews
#> /tmp/RtmpY24bpf/Literature
#> /tmp/RtmpY24bpf/Literature/Topic has policy relevance
#> /tmp/RtmpY24bpf/Literature/Pure theory and framework
#> /tmp/RtmpY24bpf/Literature/Similar empirical studies
#> /tmp/RtmpY24bpf/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpY24bpf/Literature/Relevant analytic methodology
#> /tmp/RtmpY24bpf/Literature/Unprocessed (remove from here)
#> /tmp/RtmpY24bpf/Data
#> /tmp/RtmpY24bpf/Data/Population data
#> /tmp/RtmpY24bpf/Data/Population data/Codebook
#> /tmp/RtmpY24bpf/Data/Sampling frame
#> /tmp/RtmpY24bpf/Data/Registry data
#> /tmp/RtmpY24bpf/Data/Collected respondent lists
#> /tmp/RtmpY24bpf/Data/Respondent list for survey system
#> /tmp/RtmpY24bpf/Data/Downloaded response data
#> /tmp/RtmpY24bpf/Data/Downloaded response data/Codebook
#> /tmp/RtmpY24bpf/Data/Qualitative data
#> /tmp/RtmpY24bpf/Data/Qualitative data/Interview recordings
#> /tmp/RtmpY24bpf/Data/Qualitative data/Observational notes
#> /tmp/RtmpY24bpf/Data/Text corpus
#> /tmp/RtmpY24bpf/Data/PDF-reports
#> /tmp/RtmpY24bpf/Data/Prepared data
#> /tmp/RtmpY24bpf/Data/Prepared data/Codebooks
#> /tmp/RtmpY24bpf/Saros_SSN
#> /tmp/RtmpY24bpf/Saros_SSN/Scripts
#> /tmp/RtmpY24bpf/Saros_SSN/Resources
#> /tmp/RtmpY24bpf/Saros_SSN/Draft generations
#> /tmp/RtmpY24bpf/Saros_SSN/Draft generations/main
#> /tmp/RtmpY24bpf/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpY24bpf/Saros_SSN/Drafts in editing
#> /tmp/RtmpY24bpf/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpY24bpf/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpY24bpf/Saros_SSN/Completed drafts
#> /tmp/RtmpY24bpf/Saros_SSN/Completed drafts/main
#> /tmp/RtmpY24bpf/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpY24bpf/Publications
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpY24bpf/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpY24bpf/Outreach
#> /tmp/RtmpY24bpf/Outreach/Research conference presentation
#> /tmp/RtmpY24bpf/Outreach/Research conference poster
#> /tmp/RtmpY24bpf/Outreach/Stakeholders and reference group
#> /tmp/RtmpY24bpf/Outreach/Stakeholders' communication channels
#> /tmp/RtmpY24bpf/Outreach/Practitioners and special interest channels
#> /tmp/RtmpY24bpf/Outreach/Public through mass media channels
#> /tmp/RtmpY24bpf/Other
```
