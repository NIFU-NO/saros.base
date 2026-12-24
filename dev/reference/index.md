# Package index

## Preparing data

- [`check_variable_labels()`](https://nifu-no.github.io/saros.base/dev/reference/check_variable_labels.md)
  : Check Variable Labels for Saros Use

- [`sanitize_chr_vec()`](https://nifu-no.github.io/saros.base/dev/reference/sanitize_chr_vec.md)
  :

  Sanitize character vector, for instance useful for variable label in
  [`labelled::update_variable_labels_with()`](https://larmarange.github.io/labelled/reference/update_variable_labels_with.html)

## Used to create the structure of your report(s)

- [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  : Processes A 'chapter_overview' Data Frame

## Main use

The only functions you will probably use, in the order listed

- [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  : Automatically Draft a Quarto Report
- [`read_display_rules()`](https://nifu-no.github.io/saros.base/dev/reference/read_display_rules.md)
  : Read the Display Rules of a Report
- [`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
  : Mesos groups from the data, by the number of respondents and the
  response rate
- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  : Simply create qmd-files and yml-files for mesos reports
- [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  : Create directory structure for mesos reports (improved version)
- [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
  : Render the Versions of a Report
- [`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
  : Folders to leave out of each version of a report
- [`zip_reports()`](https://nifu-no.github.io/saros.base/dev/reference/zip_reports.md)
  : Make Zip Files of Finished Reports

## Post-processing tools (possibly movin to a Quarto extension at a later stage)

- [`remove_entry_from_sidebar()`](https://nifu-no.github.io/saros.base/dev/reference/remove_entry_from_sidebar.md)
  : Removes entries in sidebar if containing a filename regex pattern.
- [`delete_freeze()`](https://nifu-no.github.io/saros.base/dev/reference/delete_freeze.md)
  : Delete Quarto \_freeze Cache for Updated QMD Files

## Auxiliary functions to obtain defaults

- [`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
  : Get a Set of Default Chunk Templates

- [`propose_indices()`](https://nifu-no.github.io/saros.base/dev/reference/propose_indices.md)
  : Propose Indices of Related Questions

- [`make_tables_interactive()`](https://nifu-no.github.io/saros.base/dev/reference/make_tables_interactive.md)
  : Make the Tables of the Chunk Templates Interactive

- [`get_organize_by_opts()`](https://nifu-no.github.io/saros.base/dev/reference/get_organize_by_opts.md)
  : Get Core Chapter Structure Column Names

- [`aggregate_metadata_yml()`](https://nifu-no.github.io/saros.base/dev/reference/aggregate_metadata_yml.md)
  :

  Aggregate the `_metadata.yml` Inheritance Chain

## Example data and metadata

You would need to create these two types of data frames.

- [`ex_survey`](https://nifu-no.github.io/saros.base/dev/reference/ex_survey.md)
  : ex_survey: Mockup dataset of a survey.
- [`ex_survey_ch_overview`](https://nifu-no.github.io/saros.base/dev/reference/ex_survey_ch_overview.md)
  : ex_survey_ch_overview: Mock overview of chapter structure

## Read and write draft_report arguments as YAML for sharing across projects

- [`read_default_draft_report_args()`](https://nifu-no.github.io/saros.base/dev/reference/read_default_draft_report_args.md)
  :

  Read Default Arguments for
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  from YAML-file

- [`write_default_draft_report_args()`](https://nifu-no.github.io/saros.base/dev/reference/write_default_draft_report_args.md)
  :

  Write Default Arguments for
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  to YAML-file

## Website management tools

Share reports to various recipients with password access and automatic
sending of emails

- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  : Setup files needed for basic password-based access restriction for
  website
- [`create_email_credentials()`](https://nifu-no.github.io/saros.base/dev/reference/create_email_credentials.md)
  : Create Data Frame Containing Email Drafts with User Credentials
- [`password_store_keepassxc()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
  [`password_store_keyring()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
  : Encrypted stores for the passwords of a restricted site
- [`copy_passwords_to_store()`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md)
  : Copy the users of a plain-text password file into a password store
- [`detect_malformed_quarto_project()`](https://nifu-no.github.io/saros.base/dev/reference/detect_malformed_quarto_project.md)
  : Detect malformed Quarto website projects generated by saros.base

## Project startup tools - main wrapper functions

For project templates (might be dropped in favour of 3rd party packages
focusing on this)

- [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  : Initialize Folder Structure
- [`write_word_reference_doc()`](https://nifu-no.github.io/saros.base/dev/reference/write_word_reference_doc.md)
  : Write a Word Reference Document for Reports
- [`write_pptx_format()`](https://nifu-no.github.io/saros.base/dev/reference/write_pptx_format.md)
  : Add a Quarto Format for Slides to a Project
- [`download_zip_to_folder()`](https://nifu-no.github.io/saros.base/dev/reference/download_zip_to_folder.md)
  : Wrapper to Download and Unzip a Github Repository to A Folder

## Project startup tools - underlying functions

For project templates (might be dropped in favour of 3rd party packages
focusing on this)

- [`generate_yaml_from_directory()`](https://nifu-no.github.io/saros.base/dev/reference/generate_yaml_from_directory.md)
  : Generate YAML File from Directory Structure
- [`copy_folder_contents_to_dir()`](https://nifu-no.github.io/saros.base/dev/reference/copy_folder_contents_to_dir.md)
  : Convenience Function to Copy Only the Contents of A Folder to
  Another Folder
- [`create_directory_structure()`](https://nifu-no.github.io/saros.base/dev/reference/create_directory_structure.md)
  : Create a Pre-defined Directory Hierarchy on Disk
- [`create_r_files()`](https://nifu-no.github.io/saros.base/dev/reference/create_r_files.md)
  : Create Folder with Placeholder R-files Based on Structure in
  CSV-file

## Internal functions used by other packages

- [`filename_sanitizer()`](https://nifu-no.github.io/saros.base/dev/reference/filename_sanitizer.md)
  : File/folder name sanitizer replacing space and punctuation with
  underscore
- [`get_raw_labels()`](https://nifu-no.github.io/saros.base/dev/reference/get_raw_labels.md)
  : Helper function to extract raw variable labels from the data
- [`is_string()`](https://nifu-no.github.io/saros.base/dev/reference/is_string.md)
  : Is x A String?
