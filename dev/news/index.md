# Changelog

## saros.base 2.0.0.9002

Development version of the 2.x line. It is not on CRAN. The 1.x line
continues on the `v1` branch, which receives bug fixes only.

### Breaking changes

Every change that makes a call, default or configuration written for 1.x
behave differently is listed here as it lands.

- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  no longer generates the same passwords after
  [`set.seed()`](https://rdrr.io/r/base/Random.html)
  ([\#284](https://github.com/NIFU-NO/saros.base/issues/284)). A script
  that set a seed to get the same generated passwords on every run now
  gets new ones each time. Passwords already stored are read as before,
  so existing users keep theirs.
- The per-folder `.htaccess` files written by
  `setup_access_restrictions(type = "apache")` no longer end with
  `AddHandler server-parsed .html`
  ([\#286](https://github.com/NIFU-NO/saros.base/issues/286)). A site
  that uses server-side includes in its restricted folders must now turn
  them on itself.
- A mesos report drafted with the chunk templates of variant 2, 3 or 4
  now needs a saros that has `n_range(crowd = )`
  ([\#280](https://github.com/NIFU-NO/saros.base/issues/280)) and
  `hidden_note()`
  ([\#339](https://github.com/NIFU-NO/saros.base/issues/339)). That is
  saros 2.0.0.9000 or later, the development version of saros on GitHub,
  which is not on CRAN. saros 1.6.2 from CRAN has neither. saros 1.6.3
  has `n_range(crowd = )` but not `hidden_note()`, and a development
  build of saros numbered 1.6.3 from before December 2026 has neither.
  With a saros that lacks one of them, every chapter drafted with those
  variants stops at its top, with a message that names what the chapter
  needs and says what to install
  ([\#308](https://github.com/NIFU-NO/saros.base/issues/308)). Chapter
  files that are already drafted are not affected, and neither are
  reports drafted with variants 1 and 5. To keep drafting mesos reports
  for saros 1.6, stay on the 1.x line:
  `pak::pak("NIFU-NO/saros.base@v1")` installs its latest version.
- A chunk template that lists types in `.template_variable_type_indep`
  is no longer used for a variable that has no independent variable
  ([\#309](https://github.com/NIFU-NO/saros.base/issues/309)). It was,
  in a set of own templates whose lists differ in length, such as `fct`
  in one template and `fct;ord` in another: the template with the
  shorter list also took the variables on their own. A project that
  counted on that now gets one chunk less for such a variable, and the
  count in the message “Skipping … pairs of an entry and a chunk
  template whose types do not match” is the only sign of it
  ([\#310](https://github.com/NIFU-NO/saros.base/issues/310)). To keep
  the chunk, give the template a second row with `NA` in
  `.template_variable_type_indep`. The five default sets are not
  affected.
- The table of open answers in a mesos chapter drafted with the chunk
  templates of variant 2, 3 or 4 now follows the size of the target
  group ([\#311](https://github.com/NIFU-NO/saros.base/issues/311)). A
  report can set `hide_for_crowd_if_valid_n_below` with
  `saros::global_settings_set()` to protect small groups. The table is
  now shown when the group has at least that many respondents in the
  data of the chapter. Variants 2 and 4 showed it whatever the threshold
  was, so a chapter could leave out the figures of a small group and
  list its open answers further down. Variant 3 left it to
  `saros::makeme()`, which compares the threshold with the number of
  answers. Few respondents write one, so the answers of large groups
  were left out as well. In variant 3,
  `hide_for_crowd_if_category_n_below` hid open answers too, since each
  answer is a category of its own. It no longer does, as in variants 2
  and 4, so a report that relies on it has to set
  `hide_for_crowd_if_valid_n_below` as well. Nothing changes for a
  report that has set neither, and a chapter that is already drafted
  keeps its chunk until it is drafted again.
- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  now leave the pages of the mesos groups out of the search of a Quarto
  website. They write `search: false` to the `_metadata.yml` of the
  folder of each mesos variable and of each group. Set the new argument
  `search = TRUE` to keep the pages in the search. A run with `TRUE`
  also takes out what an earlier run wrote.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  and
  [`create_email_credentials()`](https://nifu-no.github.io/saros.base/dev/reference/create_email_credentials.md)
  no longer read the usernames and passwords from a plain-text file
  ([\#283](https://github.com/NIFU-NO/saros.base/issues/283)). Anyone
  who could read that file could open every restricted page. The two
  functions now read them from an encrypted store, given as the new
  argument `password_store`, and
  [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  adds new users to it.
  [`password_store_keepassxc()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
  makes a store in a KeePass database, which KeePass and KeePassXC can
  open;
  [`password_store_keyring()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
  makes one with the keyring package. A call that gives
  `local_main_password_path`, or that gives no `password_store`, as
  every call written for 1.x does, stops with a message that says what
  to do. To move a site: copy the users of its file into a store once
  with
  [`copy_passwords_to_store()`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md),
  pass the store as `password_store`, and delete the file. To keep using
  the file, stay on the 1.x line: `pak::pak("NIFU-NO/saros.base@v1")`
  installs its latest version.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  stops when a folder name in `username_folder_matching_df$folder` fits
  restricted folders under more than one parent
  ([\#334](https://github.com/NIFU-NO/saros.base/issues/334)). Each of
  those folders let in the users of all of them. `folder` can now hold
  the path of the folder from `local_basepath`, such as
  `nested/nord/syk`, which fits one folder only. The function also stops
  when a row has a missing or empty folder or username, when
  `universal_usernames` has a missing or empty value, and when a
  restricted folder would have no user at all. Each of these stops it
  before any file is written.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  no longer takes `warn`
  ([\#368](https://github.com/NIFU-NO/saros.base/issues/368)). It never
  had an effect: a folder in
  `rel_path_base_to_parent_of_user_restricted_folder` that does not
  exist always stopped the function. A call that gives `warn` now stops
  and says it was removed. The stop for a missing folder now names the
  argument and the folder, where it named an internal `x`.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  stops when `type` is empty or names a type it does not know
  ([\#371](https://github.com/NIFU-NO/saros.base/issues/371)). Before,
  such a value, such as a misspelling, wrote neither `_headers` nor
  `.htaccess`, and said nothing. `type` is `"netlify"`, `"apache"`,
  `"nginx"` ([\#285](https://github.com/NIFU-NO/saros.base/issues/285))
  or `"iis"`
  ([\#374](https://github.com/NIFU-NO/saros.base/issues/374)), and a
  call gives one of them
  ([\#375](https://github.com/NIFU-NO/saros.base/issues/375), next
  entry).
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  writes the files of one server per call, and `type` has no default
  ([\#375](https://github.com/NIFU-NO/saros.base/issues/375)). The
  default was `c("netlify", "apache")`, which put `_headers` for Netlify
  and `.htaccess` and `.htpasswd` for Apache into the same site. A site
  is served by one server, and that server treats the files of the other
  as files of the site like any other: Apache, for instance, serves
  `_headers` at `/_headers`. A call now names the server of the site,
  `"netlify"`, `"apache"`, `"nginx"`
  ([\#285](https://github.com/NIFU-NO/saros.base/issues/285)) or `"iis"`
  ([\#374](https://github.com/NIFU-NO/saros.base/issues/374)). A call
  that gives no `type`, as a 1.x call that relied on the default does,
  or that gives more than one, stops before anything is written, with a
  message that says what to do. For a site that moves to another server,
  run the function again with that type, and delete the files of the old
  one. A site that was published with both keeps them until they are
  deleted: `_headers` on Apache, `.htaccess` and `.htpasswd` on Netlify.
  To keep the default of 1.x, stay on the 1.x line:
  `pak::pak("NIFU-NO/saros.base@v1")` installs its latest version.
- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  leave out a group name that is empty or spaces alone, as they leave
  out NA and as
  [`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
  does ([\#369](https://github.com/NIFU-NO/saros.base/issues/369)).
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  made a group of such a name, and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  of a name of spaces alone: a folder `unnamed`, or the folder of its
  abbreviation, with the title `''`, whose page showed the respondents
  without a group. Such rows are now counted in the message and in
  `left_out`, with `group = NA` and the reason “no group name (NA or
  empty)”, which was “no group name (NA)” for
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md).
  A call whose groups have such a name no longer writes that folder. A
  folder that an earlier run wrote is left where it is, and has to be
  deleted by hand.
- `case = "sentence"` in
  [`create_directory_structure()`](https://nifu-no.github.io/saros.base/dev/reference/create_directory_structure.md)
  and
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  gives sentence case
  ([\#382](https://github.com/NIFU-NO/saros.base/issues/382)):
  `data Collection` becomes `Data collection`. It gave title case,
  `Data Collection`, the same as `case = "title"`. A project set up with
  `case = "sentence"` keeps its folders. Running the function again on
  it makes folders under the new names next to the old ones, on a file
  system that tells upper and lower case apart, such as that of Linux.
- [`create_r_files()`](https://nifu-no.github.io/saros.base/dev/reference/create_r_files.md)
  no longer takes `word_separator`, `case`, `numbering_prefix`,
  `numbering_inheritance`, `numbering_parent_child_separator` and
  `numbering_name_separator`
  ([\#360](https://github.com/NIFU-NO/saros.base/issues/360)). They
  never changed the names it writes: the folders and files are named as
  in `r_files_source_path`. A call that gives one of them stops, says
  so, and says how to install 1.x.
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  still takes them for the folders of `structure_path`; it did not pass
  them on to
  [`create_r_files()`](https://nifu-no.github.io/saros.base/dev/reference/create_r_files.md),
  and does not now.
- [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  saves the data once, as `data_report.rds` in `path`, and every chapter
  loads all of it
  ([\#394](https://github.com/NIFU-NO/saros.base/issues/394)). It saved
  a file for each chapter with only the columns of that chapter. A
  setting that names a variable of another chapter therefore stopped the
  chapter, such as a threshold of `saros::makeme()` named by variable
  and set with `saros::global_settings_set()`. The rendered report is
  the same. The new argument `chapter_dataset = "chapter"` keeps a file
  for each chapter, for chapters that are edited outside the project,
  each with its own data; `auxiliary_variables` applies only there. A
  chapter drafted before keeps reading its own file until it is drafted
  again, and drafting again does not remove those files.
- [`create_directory_structure()`](https://nifu-no.github.io/saros.base/dev/reference/create_directory_structure.md)
  and
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  no longer take `count_existing_folders`
  ([\#383](https://github.com/NIFU-NO/saros.base/issues/383)). It never
  had an effect: the numbering of the folders started at 1 whatever was
  in `path`, with `TRUE` as with `FALSE`. A call that gives it stops,
  says so, and says how to install 1.x.
- [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  no longer takes `data_filename_prefix`
  ([\#395](https://github.com/NIFU-NO/saros.base/issues/395)). It never
  had an effect: the data file and the data object of each chapter were
  named `data_<chapter>`, whatever it was. A call that gives it stops,
  says so, and says how to install 1.x. A YAML file written by
  [`write_default_draft_report_args()`](https://nifu-no.github.io/saros.base/dev/reference/write_default_draft_report_args.md)
  before 2.x has a line for it; delete that line before passing the file
  on to
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md).
  [`write_default_draft_report_args()`](https://nifu-no.github.io/saros.base/dev/reference/write_default_draft_report_args.md)
  no longer writes it.
- `setup_access_restrictions(create_main_htaccess = TRUE)` stops when
  `type` is not `"apache"`
  ([\#388](https://github.com/NIFU-NO/saros.base/issues/388)). The main
  `.htaccess` is a file for Apache, and with `"netlify"` or `"nginx"`
  the argument was left out without a word. The call stops before
  anything is written, as one that gives `nginx_dir` with a type other
  than `"nginx"` does, and says how to install 1.x.
- Where the pages of the mesos groups lie at different depths,
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  write the data paths from the folder of the Quarto project, and stop
  when `main_directory` is in none
  ([\#338](https://github.com/NIFU-NO/saros.base/issues/338)). The pages
  lie at different depths when `mesos_var_subfolder` gives some mesos
  variables more folders than others, or when the groups of some have
  parents ([\#338](https://github.com/NIFU-NO/saros.base/issues/338),
  under New features). The pages share the source files, so a path from
  the pages is right for the pages at one depth only. 1.x writes the
  path for the pages that are the least far down, and warns about the
  others ([\#329](https://github.com/NIFU-NO/saros.base/issues/329)).
  The default of `read_syntax_replacement` now writes
  `readRDS(fs::path(Sys.getenv("QUARTO_PROJECT_DIR", "."), "<folder>") / '`,
  which is right from every page, as Quarto gives the folder of the
  project while it renders. In the same way, the stub that leads on to a
  source file outside `main_directory`
  ([\#331](https://github.com/NIFU-NO/saros.base/issues/331)) includes
  it with a path that starts with `/`, which Quarto takes from the
  folder of the project. The functions stop before they write anything
  when there is no `_quarto.yml` in `main_directory` or a folder above
  it, when such a source file is outside the project, and when a source
  file has a data path that starts with `../`, as a run for pages at one
  depth writes: draft the chapter again, then run the function. A setup
  whose pages lie at one depth gets the same paths as before, and a
  `read_syntax_replacement` that you give is used as it is.
- An element of `mesos_df` in
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
  or of `mesos_groups` in
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md),
  with a column whose name starts with a dot now stops the function,
  unless the name is `.title` or `.level_1`, `.level_2` and so on
  ([\#338](https://github.com/NIFU-NO/saros.base/issues/338)). These
  names give the title and the parents of the groups. 1.x took the
  second column as the abbreviations of the groups, whatever its name,
  and left out the columns after it. Rename such a column.
- The files
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  writes have a resolution of 96 dpi for HTML, and 800 for the other
  formats as before
  ([\#408](https://github.com/NIFU-NO/saros.base/issues/408)). They had
  800 for HTML too, and rendering an HTML page spent most of its time on
  it: a page of a mesos report that took 74 seconds now takes 29. The
  figures of the default chunk templates are interactive in HTML and
  look the same, and the PNG files for download keep the resolution of
  `saros::ggsaver()`. A static figure that you have added to an HTML
  chapter yourself gets fewer pixels. For a sharper one, set `fig-dpi`
  in its chunk, or change the 96 at the top of the file. The front
  matter now reads `format:` with `html:` and `fig-dpi: 96` under it,
  where it read `format: html`, so a script that searches for that line
  has to be changed. Chapters that are already drafted keep their 800,
  and so do those with a YAML file of their own that sets it. To render
  them faster, add the same lines to them.

### New features

- Reports can show an index for each instrument, the average of its
  items, in place of a figure of every item.
  [`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
  has two new variants, 6 for a report on the whole data set and 7 for
  mesos reports, with one figure for each set of questions that share
  the first part of their labels.
  [`propose_indices()`](https://nifu-no.github.io/saros.base/dev/reference/propose_indices.md)
  gives the sets as a table, with the correlation of each item with the
  others and Cronbach’s alpha. Change it to name an index, reverse an
  item or leave out a set, and give it to
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  as the new argument `indices`. Such a report needs a saros that has
  `add_index()`.
- [`write_pptx_format()`](https://nifu-no.github.io/saros.base/dev/reference/write_pptx_format.md)
  adds the Quarto format `saros-pptx` to a project, which renders a
  chapter to PowerPoint with a slide for each figure
  ([\#206](https://github.com/NIFU-NO/saros.base/issues/206)). Run
  `quarto render chapter.qmd --to saros-pptx`; the chapter is not
  changed. Rendered with the format `pptx` of Quarto, a chapter from the
  default chunk templates lost all its tables, the mesos chapters of
  variants 2 and 4 lost all their figures too, and nothing said so but a
  warning in the log. Now the title of a slide is the headings above the
  figure, tabs become slides, and a chart that is too tall for a slide
  is divided over several, which needs saros 2.x. The tables are left
  out, and a message says how many; `saros-tables: true` in the YAML of
  the chapter includes them.
- A drafted chapter that needs a newer saros now says so
  ([\#308](https://github.com/NIFU-NO/saros.base/issues/308)). A chapter
  whose chunks call `saros::n_range()` with a crowd or
  `saros::hidden_note()`
  ([\#339](https://github.com/NIFU-NO/saros.base/issues/339)) opens with
  a hidden chunk that checks whether the installed saros has that
  argument and that function. If it does not, or if saros is not
  installed at all, the chapter stops there and says what the chapter
  needs, which saros is installed, how to install one that has it, and
  how to install the 1.x line of saros.base instead. Before, it stopped
  at its first table with `unused argument (crowd = ...)`. The chunk is
  the first of the chapter, ahead of the one that attaches saros. The
  check looks for the argument and the function and not for a version
  number, because 1.6.3 is carried by builds of saros that have the
  argument and by older ones that do not. Only a chapter that makes such
  a call gets the chunk: every chapter drafted with variants 2, 3 and 4
  does, and reports drafted with variants 1 and 5 do not.
  `chapter_setup_packages = NULL` does not take the chunk away. Chapter
  files that are already drafted are not changed.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  sets search default off.
- `setup_access_restrictions(type = "nginx")` writes the files for a
  site served by nginx
  ([\#285](https://github.com/NIFU-NO/saros.base/issues/285)). nginx
  reads no file in the site, so the function writes a configuration,
  `saros_access.conf`, and a password file for each restricted folder to
  the new argument `nginx_dir`, a local folder outside `local_basepath`.
  The configuration has a `location ^~` block for each folder, with the
  path of the folder from the top of the site, and reads the password
  files from the new argument `nginx_server_dir`, by default
  `/etc/nginx/saros`, where the administrator of the server puts them.
  [`?setup_access_restrictions`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  lists the steps on the server. The files are written as UTF-8, with a
  line feed at the end of each line.
- `setup_access_restrictions(type = "iis")` writes a `web.config` into
  each restricted folder for a site served by IIS
  ([\#374](https://github.com/NIFU-NO/saros.base/issues/374)). The file
  lets in the accounts of the folder and no one else, with the URL
  Authorization of IIS. IIS checks the passwords of Windows or Active
  Directory accounts, so the names of `username_folder_matching_df` and
  `universal_usernames` are accounts, no password is generated or read,
  and a call that gives a `password_store` stops. Only the names that
  the call gives count: not the default `"admin"`, and not the names of
  the folders, which could be accounts of anyone. A name that IIS would
  read as something else, such as `*` for every user, stops the function
  before anything is written, and so does a `web.config` in a restricted
  folder that saros.base did not write.
  [`?setup_access_restrictions`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  lists the steps on the server.
- Encrypted stores for the passwords of a site
  ([\#283](https://github.com/NIFU-NO/saros.base/issues/283)):
  [`password_store_keepassxc()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md),
  [`password_store_keyring()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md),
  and
  [`copy_passwords_to_store()`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md)
  to move the users of a plain-text file into one. A KeePass database is
  read and written with `keepassxc-cli`, the command-line tool of
  KeePassXC, through the processx package, and its password is asked for
  once per call and never written to a file. The processx and keyring
  packages are suggested, not required.
- The functions now say which mesos groups they leave out, and why
  ([\#211](https://github.com/NIFU-NO/saros.base/issues/211)). The new
  [`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
  makes the `mesos_df` for
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  from the data of the survey. It leaves out the groups with fewer than
  `min_n` respondents and the respondents with no group, and lists them
  in a message and in the table `left_out`.
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  leave out the group names that are NA, empty or spaces alone
  ([\#369](https://github.com/NIFU-NO/saros.base/issues/369)), and say
  how many. Before, they left out some of them without a word:
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  NA only, and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  NA and empty names. Now they say how many they left out of each mesos
  variable and return them as `left_out`.
  [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  warns about the rows of `username_folder_matching_df` that fit none of
  the restricted folders. It left those out silently before.
- A mesos chapter now says what it does not show
  ([\#339](https://github.com/NIFU-NO/saros.base/issues/339)). The chunk
  templates of variants 2, 3 and 4 ask `saros::makeme()` to record the
  questions that a `hide_for_crowd_if_*` rule hides, and put the note of
  `saros::hidden_note()` where the figure or table would have been. When
  everything in a figure or table is hidden, the note reads “Not shown,
  as too few have answered or the answers vary too little.”; when some
  questions are hidden, the same text ends with their labels, and the
  rest are shown as before. The table of open answers of a group that is
  too small ([\#311](https://github.com/NIFU-NO/saros.base/issues/311))
  gets the first note. Before, such a figure or table showed its caption
  and nothing else, and a question left out of a figure was not
  mentioned. The caption stays. The text comes from the translations
  `hidden_note`, `hidden_note_some_prefix` and `hidden_note_some_suffix`
  of saros, so a report can put it in its own language with
  `saros::global_settings_set(new = list(translations = list(...)), fn_name = "makeme")`.
  In variant 3, the line under the table of a hidden crowd no longer
  gives N and a link to the data, as the line under its figure already
  did not, and the figure or table of a hidden crowd is captioned with
  the label of its question, where the caption was empty. Without that
  caption Quarto left the float, and the note in it, out of a Word
  document. When the target group is hidden, the others are hidden with
  it, as they would give its result away by subtraction, and their
  figures and tables get the note too: in variants 2 and 4 with any
  saros that has `hidden_note()`, and in variant 3, which asks for each
  crowd on its own, with a saros that has NIFU-NO/saros#649
  ([\#312](https://github.com/NIFU-NO/saros.base/issues/312)). The note
  needs a saros that has `hidden_note()` (see Breaking changes). A
  chapter file that is already drafted keeps its chunks until it is
  drafted again.
- The display rules of a report can be kept in one YAML file
  ([\#335](https://github.com/NIFU-NO/saros.base/issues/335)). The new
  argument `display_rules` of
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  takes its path. The file holds settings of `saros::makeme()`, such as
  the thresholds of the `hide_for_crowd_if_*` rules and
  `categories_treated_as_na`, and a threshold can differ between
  questions, with `default:` and `variables:`.
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  checks the file against the data before it writes anything, and each
  chapter gets a chunk that reads the file with the new
  [`read_display_rules()`](https://nifu-no.github.io/saros.base/dev/reference/read_display_rules.md)
  when it is rendered and sets the settings with
  `saros::global_settings_set()`. To change a rule, change its value in
  the file and render again, with no change to the chapters. Under
  `profiles:`, the file can hold other values for a version of the
  report, used when Quarto renders with that profile, as with
  `quarto render --profile internal`. A key that is not an argument of
  `saros::makeme()`, also in a profile that is not used, and a question
  that is not in the data stop with a message that names them. While
  Quarto renders a project, a relative path is taken from the folder of
  the project, so that the pages of a mesos report find the file too. A
  threshold that differs between questions needs a saros that takes one
  (NIFU-NO/saros#662); a development build of saros 2.0.0.9000 made
  before that was merged does not, under the same version number.
  [`vignette("vig_03_configure_report_cycle")`](https://nifu-no.github.io/saros.base/dev/articles/vig_03_configure_report_cycle.md)
  describes the file.
- [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
  renders the versions of a report, such as a public and an internal
  one, from the same chapter files, each into a folder of its own
  ([\#336](https://github.com/NIFU-NO/saros.base/issues/336)). A version
  is a Quarto profile, so its thresholds come from the profiles of the
  display rules file
  ([\#335](https://github.com/NIFU-NO/saros.base/issues/335)), and
  `_quarto-<version>.yml` applies to it. The project is a website or a
  book, or sets `output-dir`, which is read from `_quarto-<version>.yml`
  and `_quarto.yml`
  ([\#400](https://github.com/NIFU-NO/saros.base/issues/400)). Each
  version is rendered in a fresh copy of the project, in a temporary
  folder, and only its output is copied to its folder. Rendering the
  versions one after the other in the project is not safe: Quarto shares
  its cache of results, `_freeze`, between profiles, so with
  `freeze: auto` a version showed the results of the version rendered
  before it, and the chapters write files such as the data behind the
  figures next to themselves. `leave_out` leaves folders out of a
  version, such as that of a mesos group that gets an internal report
  and no public one. The folder of a version is replaced as a whole, so
  that no page left out since an earlier render stays. A folder that
  holds something else, or another version, stops the call before
  anything is rendered, and when one version cannot be rendered, no
  folder is changed. A version shows which it is through its
  `_quarto-<version>.yml`, such as a banner, and the chapters can read
  it from `QUARTO_PROFILE`.
  [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
  warns when the folder it replaced held files of
  [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md),
  which then has to be run again.
  [`vignette("vig_31_render")`](https://nifu-no.github.io/saros.base/dev/articles/vig_31_render.md)
  describes it.
- [`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
  can also leave out a group by its response rate, and give each version
  of a report rules of its own
  ([\#337](https://github.com/NIFU-NO/saros.base/issues/337)).
  `min_rate` gives the lowest response rate by the number of
  respondents, such as 80% for a group of fewer than 20 and 50% for a
  larger one, and `population` the size of each group, as the table that
  `saros::makeme(hide_prop_denominator = )` takes. A group with
  respondents and no size, or with more respondents than its size, stops
  the call, which names it. `versions` gives each version its own
  `min_n` and `min_rate`, and `mesos_df` then holds the groups that get
  at least one version. The new table `groups` has a row for each group
  and version, with the respondents, the size and the rate, whether the
  group gets the version, and why not.
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  return the folder of each group as `folders`, and the new
  [`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
  turns both into the `leave_out` of
  [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md).
- The mesos groups can be put under the units they belong to, such as
  study programmes under their institution and campus
  ([\#338](https://github.com/NIFU-NO/saros.base/issues/338)). In an
  element of `mesos_df`, the columns `.level_1`, `.level_2` and so on
  give the parents of each group, the outermost first, and `.title` its
  title, while the first column holds a value that tells the groups
  apart, such as a code, and a second column the abbreviations, as
  before.
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  then put the pages of a group in `<name>/<parent>/<group>/`, where
  `<name>` is the name of the element, and give the folder of each
  parent an index page that lists what is below it. The `auto` sidebar
  of a website shows the tree. A folder name needs to be unique only
  among those of one parent, and one column can be set up twice under
  two names, such as programmes by institution and by subject area.
  [`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
  makes such elements with the new arguments `title_vars` and
  `parent_vars` and with names in `mesos_vars`, and stops on a group
  with no title or parent, or with more than one. `folders` gives the
  number of parents of each group in the new column `parent_levels`, and
  [`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
  leaves out the folder of a parent whose groups are all left out, in
  place of those groups. An element without the new columns is set up as
  before. The pages then lie at different depths, and their data paths
  are taken from the folder of the Quarto project (see Breaking
  changes).
- [`write_word_reference_doc()`](https://nifu-no.github.io/saros.base/dev/reference/write_word_reference_doc.md)
  writes a reference document for reports rendered to Word
  ([\#405](https://github.com/NIFU-NO/saros.base/issues/405)). Given to
  Quarto as `reference-doc`, it centres the tables of the default chunk
  templates and gives them a bold header row with a line under it and
  text of 10.5 points. Captions and callouts keep the size of the body
  text; callouts are centred as the tables are. The document is made
  from the default one of the Pandoc in Quarto, so it needs the Quarto
  command-line tool.
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  puts one into the folder `Resources` of a new project, as
  `word_reference.docx`. The new argument `word_reference_folder` names
  another folder, or none with `NULL`. A file that exists is left as it
  is, and without Quarto the project is made without the file and a
  message says so.
  [`vignette("vig_31_render")`](https://nifu-no.github.io/saros.base/dev/articles/vig_31_render.md)
  shows the lines for `_quarto.yml`, with the step
  `saros::quarto_docx_post_render()` of saros 2.x, which lets the
  columns fit their contents.
- [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
  can render several groups of a mesos report at the same time, and go
  on where it stopped
  ([\#342](https://github.com/NIFU-NO/saros.base/issues/342)).
  `workers = 4` renders four groups at once, each in a copy of the
  project, and then builds the site from their results. A group that
  fails does not stop the others. Their results are kept, so the next
  call renders only the groups that are missing, unless the data or the
  source of the chapters has changed. A table,
  `_saros_render/render_log.csv`, has the time, status and error of each
  group. `sample = 4` renders four groups only and says how long all of
  them can be expected to take. Without `workers`, the function works as
  before.
  [`vignette("vig_31_render")`](https://nifu-no.github.io/saros.base/dev/articles/vig_31_render.md)
  describes the setup for many groups.
- [`zip_reports()`](https://nifu-no.github.io/saros.base/dev/reference/zip_reports.md)
  puts the finished reports of a site into zip files
  ([\#341](https://github.com/NIFU-NO/saros.base/issues/341)): all
  reports, and all reports at each level, such as all institutions or
  all programmes, with one zip file each for HTML, PDF and Word. Each
  version of the reports gets zip files of its own. HTML pages work once
  the zip file is unpacked, with their figures, styles and data files,
  and the menus of a zip file with one level show that level only. PDF
  and Word files are named by level, group and chapter, such as
  `institution_HVL_1_Results.pdf`. The function stops when the zip files
  would be put in a site, where all its readers could fetch them.
- [`make_tables_interactive()`](https://nifu-no.github.io/saros.base/dev/reference/make_tables_interactive.md)
  changes a set of chunk templates so that the reader of an HTML report
  can sort and filter the tables
  ([\#258](https://github.com/NIFU-NO/saros.base/issues/258)). Call it
  on the result of
  [`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md),
  or on templates of your own, and pass the result to
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md).
  Other options of `gt::opt_interactive()`, such as `use_search = TRUE`,
  are given as arguments. Reports in Word, PDF and PowerPoint get the
  ordinary tables, from the same chapter files. The default templates
  are unchanged.
- The sections of a chapter can be tabs
  ([\#50](https://github.com/NIFU-NO/saros.base/issues/50)), and can be
  opened and closed by the reader
  ([\#72](https://github.com/NIFU-NO/saros.base/issues/72)). In
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md),
  `tabset_heading_for_group = ".variable_name_indep"` gives each
  question a tab for each independent variable, and
  `collapsible_heading_for_group = ".template_name"` puts each figure
  and table under a line to click on. Both take any grouping column of
  `organize_by` but the first. `all_collapsed = FALSE` shows the
  sections open at first, and `section_labels` holds the texts for
  sections without a heading of their own, such as `Figure` and `Table`.
  In Word, PDF and PowerPoint all sections are shown, one below the
  other. Without these arguments the chapters are as before.

### Bug fixes

- [`check_variable_labels()`](https://nifu-no.github.io/saros.base/dev/reference/check_variable_labels.md)
  no longer stops on R 4.2 and 4.3 with `could not find function "%||%"`
  ([\#401](https://github.com/NIFU-NO/saros.base/issues/401)). It used
  the `%||%` of base R, which came with R 4.4.0, and now imports the one
  of rlang.
- A report rendered to Word from the default chunk templates no longer
  opens with a message that the file is damaged
  ([\#391](https://github.com/NIFU-NO/saros.base/issues/391)). In Word,
  Quarto puts each table float in a one-cell table and nests the data
  table in that cell. The templates printed the table with `gt::gt()`,
  which writes its Word table as raw XML, and Pandoc adds no paragraph
  after a raw table. The cell then ended with a table, which Word does
  not allow, and Word offered to repair the file. The table templates of
  all five variants now print the table with
  [`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html) when the
  report is rendered to Word, and with `gt::gt()` otherwise, so HTML,
  PDF and other formats are unchanged. **This changes the tables of Word
  reports:** they lose gt’s formatting and take the table style of the
  Word reference document. A project with its own chunk templates that
  print gt tables in floats has the same problem in Word.
- Generated passwords now come from the operating system’s cryptographic
  random number generator
  ([\#284](https://github.com/NIFU-NO/saros.base/issues/284)). With
  `password_input = "8"`, `"10"`, `"12"` or `"16"`,
  [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  drew the characters with
  [`sample()`](https://rdrr.io/r/base/sample.html), that is, from R’s
  own generator. After
  [`set.seed()`](https://rdrr.io/r/base/Random.html), which analysis and
  report scripts routinely call, every run produced the same passwords,
  and anyone who knew the seed and the order of the users could recreate
  them. Generating passwords also advanced the session’s random stream,
  so later random draws depended on whether passwords had been generated
  first. The characters are now drawn with
  [`openssl::rand_bytes()`](https://rdrr.io/pkg/openssl/man/rand_bytes.html),
  each of the 62 letters and digits equally likely, and R’s random
  stream is left as it was. `openssl` is a new entry in `Imports`; it
  was already installed with `bcrypt`, which depends on it. **Passwords
  generated before this fix are not changed by it.** If they were
  generated in a script that sets a seed, consider them guessable:
  delete those lines from the main password file and run
  [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  again to have new ones generated.
- The per-folder `.htaccess` no longer turns on server-side includes
  ([\#286](https://github.com/NIFU-NO/saros.base/issues/286)). Each file
  written by `setup_access_restrictions(type = "apache")` ended with
  `AddHandler server-parsed .html`, which hands every `.html` file in
  the restricted folder to Apache’s `mod_include`. A static Quarto site
  has no use for that. Where the server allows includes in those
  folders, any `<!--#...-->` sequence that reaches a page is then
  processed by the web server, and a variable label is written into
  headings and captions unescaped. The file now holds the four access
  directives and nothing else. No reason for the line is recorded; it
  came with the code when it moved here from saros.utils. **Files
  already on a server keep the line** until
  [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  is run again and the result uploaded, or the line is deleted there.
- Table captions no longer read `N=N = 50`
  ([\#281](https://github.com/NIFU-NO/saros.base/issues/281)). In the
  default chunk templates of variants 1 and 5, the `cat_table_html`
  template without an independent variable built the caption text as
  `N = 50` in the chunk and then wrote a literal `N=` in front of it.
  The caption now reads `N = 50`, as it already did for the same table
  with an independent variable and for every figure. **This changes the
  caption of those tables in a report drafted anew**; a chapter file
  that is already drafted keeps the old line until it is drafted again,
  or until the `N=` in front of `` `{r} x` `` is deleted by hand.
- In a mesos report, the line under a table of a categorical variable
  now gives the N of the crowd the table shows
  ([\#280](https://github.com/NIFU-NO/saros.base/issues/280)). The
  `cat_table_html` templates of variants 2, 3 and 4 make one table for
  the target group and one for the others, but counted N on the whole
  chapter data. With 20 respondents in the group and 30 others, both
  tables said 50, while their own `Total (N)` columns said 20 and 30.
  The count is now asked for the crowd of its table. In variants 2 and
  4, where the tabs are named by the crowd labels, the crowd is found
  from the labels saros is set to use, so translated labels work. The
  figures were not affected. **This changes those lines in a report
  drafted anew, and such a report needs the development version of
  saros** (see Breaking changes); chapter files that are already drafted
  keep the old count until they are drafted again.
- Captions of tables with an independent variable now name it
  ([\#291](https://github.com/NIFU-NO/saros.base/issues/291)). Two of
  the default `cat_table_html` templates wrote a caption without it. In
  variant 3 the caption repeated the dependent variable:
  `_How much do you like living in_ by _How much do you like living in_`.
  In variant 2 it stopped after the dependent variable, so the table by
  gender had the same caption as the table without it. Both now end with
  `by _gender_`, as the figures and the tables of the other variants do.
  In variant 3, the caption of the table without an independent variable
  also gets the full stop it lacked. **This changes those captions in a
  report drafted anew**; chapter files that are already drafted keep
  theirs.
- A mesos chapter drafted with the variant 4 chunk templates now renders
  when it holds an open-text variable
  ([\#296](https://github.com/NIFU-NO/saros.base/issues/296)). The
  `chr_table` template of variant 4 asked `saros::makeme()` for the
  target group alone, which returns one table, and then looped over the
  result as if it were a list with one table per crowd. `gt::gt()` was
  handed a column of text, and Quarto stopped the chapter with
  `no applicable method for 'group_vars' applied to an object of class "character"`.
  The template had not rendered in any version: up to 1.2.0 it stopped
  earlier, with `object 'tbls' not found`
  ([\#269](https://github.com/NIFU-NO/saros.base/issues/269)). It now
  passes the table to `gt::gt()` directly and ends its caption with the
  name of the group, as the `chr_table` templates of variants 2 and 3
  do. A chapter file that is already drafted keeps the old chunk until
  it is drafted again.
- A mesos chapter drafted with the variant 2 or 4 chunk templates now
  shows the crowd that is left when `saros::makeme()` hides the other
  ([\#295](https://github.com/NIFU-NO/saros.base/issues/295)). A project
  can set a threshold such as `hide_for_crowd_if_valid_n_below` to
  protect small groups. `makeme()` leaves out a crowd that falls under
  it, and when one crowd is left it returns that crowd’s figure or table
  on its own, not a list. The templates asked for both crowds and then
  treated the result as a list with one element per crowd. With the
  others hidden, the figures of variant 4 stopped the chapter in
  `saros::crowd_plots_as_tabset()`, the tables of both variants stopped
  it in `gt::gt()`, and the figures of variant 2 were left out without a
  message. With saros 1.6.2 the same happened when the target group was
  the one hidden. The templates now pass `simplify_output = FALSE`, so
  the result stays a list, and a hidden crowd gets no tab. A chapter
  file that is already drafted keeps the old chunk until it is drafted
  again. Variant 3 asks for one crowd per chunk and has the next entry.
- A mesos chapter drafted with the variant 3 chunk templates now renders
  when a crowd is hidden by `hide_for_crowd_if_valid_n_below`, whether
  that is the target group or the others
  ([\#295](https://github.com/NIFU-NO/saros.base/issues/295)). For a
  hidden crowd `saros::makeme()` returns an empty data frame and no
  plot. The `cat_plot_html` template of variant 3 handed that to
  `saros::n_range2()`, which takes only a plot, and Quarto stopped the
  chapter. Each of its plot blocks now checks that it got a plot before
  it uses it. A hidden crowd keeps its tab, with the note of
  [\#339](https://github.com/NIFU-NO/saros.base/issues/339) in place of
  the figure and without the line of N and links; a crowd that is shown
  looks as before. A chapter file that is already drafted keeps the old
  chunks until it is drafted again.
- [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  now warns when no chunk template matches any variable of the chapter
  overview, and
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  says that such a chapter structure is empty
  ([\#299](https://github.com/NIFU-NO/saros.base/issues/299)). With a
  numeric variable and the templates of variant 3, which has none for
  numeric variables, the chapter structure came back without rows and
  with nothing but the message `Hiding 5 entries due to no type match`.
  That message counted pairs of variable and template, so it read the
  same whether the variable was still in the report or gone from it
  ([\#310](https://github.com/NIFU-NO/saros.base/issues/310) rewords
  it).
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  then stopped with a list of eleven internal columns that the structure
  was missing. The warning names the variables and their types, and
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  now checks whether the structure is empty before it checks the
  columns. A chapter that loses some of its variables this way, but not
  all, is drafted without them and without a warning, as before.
- The tabs of a mesos chapter drafted with the variant 3 chunk templates
  are now named by the crowd labels of saros
  ([\#304](https://github.com/NIFU-NO/saros.base/issues/304)). The four
  templates with one tab per crowd wrote the headings `Target` and
  `Others` into the chapter as text. A project that set labels of its
  own, with
  `saros::global_settings_set(new = list(translations = list(crowd_target = "...", crowd_others = "...")), fn_name = "makeme")`,
  got them on the tabs of variants 2 and 4 and the two English words on
  the tabs of variant 3. The headings now read the labels when the
  chapter is rendered. A report that sets no labels shows `Target` and
  `Others`, as before.
- In a mesos chapter drafted with the variant 3 chunk templates, the
  line under a table of a categorical variable now begins with `N =`
  ([\#305](https://github.com/NIFU-NO/saros.base/issues/305)). It read
  `66, download figure data`, where the line under each figure of the
  same chapter, and under the tables of variants 2 and 4, reads
  `N = 66, download figure data`.
- [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  no longer gives a variable without an independent variable a chunk
  template written for two variables
  ([\#309](https://github.com/NIFU-NO/saros.base/issues/309)). The lists
  of types in `.template_variable_type_indep` are split into one column
  per type, and a list shorter than the longest of the set was padded
  with `NA`, which is also the type of an independent variable that is
  not there. So the variable matched every template with a shorter list.
  With the default set of variant 1 and the list of its bivariate
  `cat_plot_html` shortened from `fct;ord` to `fct`,
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  stopped with `Template is invalid` and a hint about curly braces: the
  template names `.n_cats_indep`, which a chapter without an independent
  variable does not have. A template that lists independent types is now
  used only for an entry whose independent variable has one of them, and
  `NA` marks a template for variables on their own, as
  [`?get_chunk_template_defaults`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
  says.
- [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  now warns when a chapter of the chapter overview is left out because
  no chunk template matches any of its variables
  ([\#310](https://github.com/NIFU-NO/saros.base/issues/310)). With the
  templates of variant 3, which has none for numeric variables, a
  chapter of numeric variables was not drafted, and the only sign was
  the message `Hiding 8 entries due to no type match`, which named a
  factor of another chapter in the same breath. The warning names each
  chapter that is left out and its variables with their types. When no
  chapter is left at that point, the warning of
  [\#299](https://github.com/NIFU-NO/saros.base/issues/299) says so
  instead. The message is reworded as well: it used to count every pair
  of a variable and a template that did not match, and to name every
  variable in them, so a variable still drafted with other templates
  read the same as one that was gone.
  `Hiding ... entries that no chunk template matches by type` now names
  only what is gone, a variable on its own or a variable by an
  independent one, and a second message,
  `Skipping ... pairs of an entry and a chunk template whose types do not match`,
  counts the rest without naming variables. A `log_file` records both.
- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  again write include paths that Quarto can follow
  ([\#276](https://github.com/NIFU-NO/saros.base/issues/276)). In a
  mesos project set up with 1.3.0, 1.3.1 or 1.3.2, no page rendered:
  Quarto stopped with `RangeError: Maximum call stack size exceeded`.
  Quarto resolves a nested `{{< include >}}` from the folder of the page
  being rendered, not from the folder of the file that holds it. The
  page of a group therefore includes `../_chapter.qmd`, the stub in the
  folder above includes `../../_chapter.qmd`, and each folder further up
  adds one `../`. Up to 1.2.0 the stubs were written that way.
  [\#212](https://github.com/NIFU-NO/saros.base/issues/212) took the
  growing path for a fault and changed every include to
  `../_chapter.qmd`, with which a stub above the group folders includes
  itself. The rest of
  [\#212](https://github.com/NIFU-NO/saros.base/issues/212) stands: the
  chapter sources are not overwritten, and subfolders nest. **To repair
  a project set up with one of those three versions, draft the chapters
  again and then run the function again.** Drafting gives the chapters
  the line of [\#275](https://github.com/NIFU-NO/saros.base/issues/275),
  which is described below; a project that replaces `params$` by
  `parameters$` in them can leave it out. Running the function writes
  every stub anew, so text that was added to a stub is lost; to keep it,
  correct the path in the stub by hand.
- The pages of a mesos project now get their mesos variable and group
  ([\#275](https://github.com/NIFU-NO/saros.base/issues/275)). The chunk
  templates of variants 2, 3 and 4 read `params$mesos_var` and
  `params$mesos_group`.
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  writes both to the `_metadata.yml` files, so that they are neither
  written into every page nor need a copy of the chapter for every
  group, but knitr makes `params` from the YAML of the page alone. Every
  such page therefore stopped in `saros::makeme()`, unless the project
  replaced `params$` by `parameters$` in the drafted chapters. The chunk
  at the top of each drafted chapter that builds `parameters` from the
  `_metadata.yml` files now also defines `params` from it, where the
  page has no `params` of its own. The templates are unchanged, a
  chapter with the values in its own YAML renders by itself as before,
  and a project that replaces `params$` by `parameters$` can go on doing
  so. A chapter that is already drafted gets the line when it is drafted
  again.
- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  can be run again on the same source files
  ([\#324](https://github.com/NIFU-NO/saros.base/issues/324)). It puts
  `../../` in front of the data paths in them, so that a page finds its
  data from the folder of its group, and it did so on every run. After a
  second run the pages stopped with `cannot open the connection`. A path
  that starts with the replacement already is now left alone, with a
  message that says so. A project with a source file whose path began
  with `../../` before the first run has to add the second `../../` by
  hand. `read_syntax_pattern = NULL` still leaves the source files alone
  altogether.
- `setup_mesos(mesos_var_subfolder = )` now writes data paths that fit
  the depth of the pages
  ([\#329](https://github.com/NIFU-NO/saros.base/issues/329)). It put
  `../../` in front of the data paths in the source files whatever the
  depth was. That is right for a page in `<mesos_var>/<group>/`, but
  with a subfolder the page is one folder further down, and every page
  stopped with `cannot open the connection`. The default of
  `read_syntax_replacement` now has one `../` more for each folder in
  `mesos_var_subfolder`. Without a subfolder nothing changes, and
  neither does a value that you give yourself. Where
  `mesos_var_subfolder` gives the mesos variables different depths, no
  path from the pages is right for all of them, since they share the
  source files, and the path is taken from the folder of the Quarto
  project instead
  ([\#338](https://github.com/NIFU-NO/saros.base/issues/338)). A source
  file that an earlier version has changed still has the short path:
  draft the chapter again, or add the missing `../` by hand, before you
  run the function.
- [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  now adjusts the data paths in the source files, as
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  does ([\#330](https://github.com/NIFU-NO/saros.base/issues/330)).
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  writes a path that is right from the folder of the chapter, while the
  pages are rendered from the folders of the groups, so no page found
  its data unless the paths were corrected by hand. **The function
  therefore changes the files in `files_to_process`, which it did not do
  before**, and says on how many lines. It leaves alone what renders
  today: absolute paths, paths that start with `../` or `./`, and all
  paths in a project with `execute-dir: project`. Two new arguments,
  `read_syntax_pattern` and `read_syntax_replacement`, work as in
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
  and `read_syntax_pattern = NULL` leaves the source files unchanged.
- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  now work with source files that are not in `main_directory`
  ([\#331](https://github.com/NIFU-NO/saros.base/issues/331)), as in
  both examples of
  [`?setup_mesos_structure`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md).
  The stubs that they write end in `main_directory`, and nothing there
  led on to a source file kept elsewhere, so no page rendered: Quarto
  stopped with `Include directive failed`, while the functions had
  finished without a warning. `main_directory` now gets a stub that
  leads on to such a file, and the data paths are counted from the
  folder of the file. The files can be anywhere on the same drive, or in
  the Quarto project where the pages lie at different depths
  ([\#338](https://github.com/NIFU-NO/saros.base/issues/338)). Up to
  1.2.0 this worked for files one folder above `main_directory`; the fix
  for [\#212](https://github.com/NIFU-NO/saros.base/issues/212) in 1.3.0
  removed the stub that it needed. Projects from that time go on
  rendering. A source file in `main_directory` whose name does not start
  with an underscore is found as well. No file with text of your own is
  written over: one that is in `main_directory` under the same name is
  left as it is and used by the pages, with a message, and the source
  file that it takes the place of is then not changed either. A source
  file in the folder of a mesos variable, where a stub would replace it,
  now stops the function before anything is written. So do two source
  files that would give the same page, such as `_ch.qmd` in two folders.
- `setup_access_restrictions(type = "netlify")` gives the
  `universal_usernames` access to every restricted folder, as
  `type = "apache"` does.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  writes the paths in `_headers` and in the `AuthUserFile` line of each
  `.htaccess` with `/` between the folders and without `.` or empty
  segments, however `rel_path_base_to_parent_of_user_restricted_folder`
  is written, such as `"./Reports/2022/Mesos/"`. For a folder written in
  the usual way, such as `"Reports/2022/Mesos"`, nothing changes.
- `setup_access_restrictions(type = "apache")` now removes only the
  slashes at the end of `remote_basepath`
  ([\#351](https://github.com/NIFU-NO/saros.base/issues/351)). It
  removed the last `/` wherever it was, so `"/var/www/site"` became
  `"/var/wwwsite"` and `"/home"` became `"home"`, and the `AuthUserFile`
  line of each `.htaccess` named a password file that is not there. A
  path that ended in `/`, such as the default `"/home/"`, came out
  right.
- A main password file is read with every password as written
  ([\#355](https://github.com/NIFU-NO/saros.base/issues/355)). That is
  the plain-text file of 1.x, which
  [`copy_passwords_to_store()`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md)
  copies into a password store
  ([\#283](https://github.com/NIFU-NO/saros.base/issues/283)). The file
  was read with the defaults of
  [`read.table()`](https://rdrr.io/r/utils/read.table.html), so the text
  after a `#` was dropped, a `:` or a quote in any password stopped the
  reading or left users out, a password `NA` was taken as missing, and a
  file whose passwords all had digits only was read as numbers. A user
  whose password was not read got a new random password that was stored
  nowhere. A run that added a user also wrote back what had been read,
  so that `ab#cd` became `ab` in the file, and other users could lose
  their passwords to new random ones. Empty lines, lines that start with
  `#`, and a byte order mark are skipped as before. The file is read as
  UTF-8, so that a password with letters such as `å` no longer changes
  in a locale that is not UTF-8, and the `.htpasswd` files are written
  as UTF-8. In a locale that has no such letter, such as `C`, the file
  got the text `<U+00E5>` in its place, and so did a username with such
  a letter in the `.htpasswd` files.
  [`?copy_passwords_to_store`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md)
  describes the file, including its `username:password` header line.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  stops when a user has an empty password in the password store, and
  [`copy_passwords_to_store()`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md)
  when one has an empty password in the file. Before, the user got a new
  random password, which was not added to the file and so was known to
  nobody.
- [`create_r_files()`](https://nifu-no.github.io/saros.base/dev/reference/create_r_files.md)
  now writes the R files of its template
  ([\#359](https://github.com/NIFU-NO/saros.base/issues/359)). It kept
  no row of `r_files.csv`, which has no column `r_files_source_path`, so
  it wrote nothing and gave no warning, and neither did
  `initialize_saros_project(r_files_out_path = )`. Each file is now
  written into the folder of its `folder_name`, `r_optionals = FALSE`
  leaves out the files marked optional, as documented, where it kept
  only those, and the README of each folder holds the scope of that
  folder. A file or README that exists is left as it is.
- `initialize_saros_project(create = FALSE)` now writes nothing and
  lists the folders instead, as
  `create_directory_structure(create = FALSE)` does
  ([\#361](https://github.com/NIFU-NO/saros.base/issues/361)). It made
  the folders whatever `create` was.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  writes `_headers` and the `.htaccess` of each folder as UTF-8
  ([\#362](https://github.com/NIFU-NO/saros.base/issues/362)), as it
  writes the `.htpasswd` files. In a locale that is not UTF-8 they were
  written in the encoding of the locale, so a username or a path with a
  letter such as `å` was written in other bytes, and in a locale that
  has no such letter, such as `C`, as the text `<U+00E5>`.
- [`create_directory_structure()`](https://nifu-no.github.io/saros.base/dev/reference/create_directory_structure.md)
  and
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  no longer put the numbering separator in front of folder names
  ([\#381](https://github.com/NIFU-NO/saros.base/issues/381)). With a
  `numbering_parent_child_separator`, which defaults to
  `word_separator`, a call without numbering wrote
  `_ Administration/__ Application/___ Call`, one more separator at each
  level, and a numbered call put it at the start of each number, as in
  `.01 Administration/.01.01 Application`. The default call, with
  `word_separator = NULL`, was not affected. Running the function again
  on a project set up with such names makes the folders under the right
  names next to them.
- [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
  returns, invisibly, the paths of the files it writes for `type`, as
  its documentation said
  ([\#387](https://github.com/NIFU-NO/saros.base/issues/387)). It
  returned `NULL` for every type. The paths are those of `_headers` for
  `"netlify"`; of the `.htaccess` and `.htpasswd` of each restricted
  folder, and the main `.htaccess` with `create_main_htaccess = TRUE`,
  for `"apache"`; and of the password files and `saros_access.conf` in
  `nginx_dir` for `"nginx"`.

### Documentation

- [`?get_chunk_template_defaults`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
  now says what the function returns
  ([\#279](https://github.com/NIFU-NO/saros.base/issues/279)). The page
  describes the four columns of a set of chunk templates, what each of
  the five templates makes, and the five variants: which are for a
  report on the whole data set (1 and 5), which are for mesos reports
  (2, 3 and 4), and which templates for numeric variables each has.
  Until now it said only that `variant` is a positive integer and that
  the result is a “List with options”, where it is a data frame. Two
  related pages are corrected with it.
  `refine_chapter_overview(chunk_templates = )` listed the columns as
  `name`, `template`, `variable_type_dep` and `variable_type_indep`,
  which are not the names the function requires; it now gives the four
  real names and points to the new page. `vig_08_adopting_saros`
  described variants 2 and 3 without saying that they are for mesos
  reports.
- The call to
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  in `vig_02_project_setup` passed `numbering_prefix = "global_max"`,
  which stops with an error. It is `"max_global"`.
- `vig_03_configure_report_cycle` has a section on the look of the
  figures ([\#413](https://github.com/NIFU-NO/saros.base/issues/413)).
  `saros::makeme()` leaves it to the project, and until a project sets a
  ggplot2 theme the legend stands to the right of the bars and the axes
  have internal column names, such as `.proportion`, as titles. Nothing
  said so. The section gives a theme to start from, and a file for
  `chapter_qmd_start_section_filepath` that sets it in every chapter.
  [`?draft_report`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  points to it.

### Testing

- The tests that switch to a locale that is not UTF-8 set the old one
  back, also where its name has a letter outside ASCII, as
  `Norwegian Bokmål_Norway.utf8` has
  ([\#418](https://github.com/NIFU-NO/saros.base/issues/418)). On
  Windows, [`Sys.setlocale()`](https://rdrr.io/r/base/locales.html) does
  not take such a name from another character set, so the session stayed
  in C or CP1252, and later tests that open files with such a letter in
  their paths failed when the whole suite ran. A helper sets a UTF-8
  locale by an ASCII name in between, and warns if the old locale still
  cannot be set. Only the tests change.
- The render tests render with the code under test
  ([\#422](https://github.com/NIFU-NO/saros.base/issues/422)). Quarto
  renders each page in an R process of its own, which loaded the
  saros.base installed in the library, and a drafted chapter calls
  [`saros.base::aggregate_metadata_yml()`](https://nifu-no.github.io/saros.base/dev/reference/aggregate_metadata_yml.md),
  and with display rules
  [`saros.base::read_display_rules()`](https://nifu-no.github.io/saros.base/dev/reference/read_display_rules.md).
  With an older saros.base installed, the render tests checked that one:
  the two tests of
  [\#335](https://github.com/NIFU-NO/saros.base/issues/335) stopped with
  `'read_display_rules' is not an exported object`, and others could
  pass for the wrong version. The render tests now install the code
  under test into a temporary library, once per session, and put it
  first on `R_LIBS`. Under `R CMD check`, which tests the installed
  package, nothing changes.

## saros.base 1.3.0

### Documentation

- Corrected the documented default of 24 arguments across 6 functions
  ([\#251](https://github.com/NIFU-NO/saros.base/issues/251)). Every
  `@param` block in this package states the argument’s default on its
  second line, and that line is the only thing most users read before
  calling a function; it had drifted away from the signature everywhere
  it was not being actively edited. **No actual default changed** — this
  is a documentation-only fix, and every one of the package’s 618
  formals deparses identically to before. Three of the corrections
  reverse the reader’s expectation outright:
  `draft_report(combined_report = )`,
  `draft_report(attach_chapter_dataset = )` (and its counterpart in
  [`gen_qmd_chapters()`](https://nifu-no.github.io/saros.base/dev/reference/gen_qmd_chapters.md))
  and `draft_report(require_common_categories = )` were each documented
  as `FALSE`/`NULL` while defaulting to `TRUE`, so three features
  documented as off are in fact on.
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  accounted for eleven:
  `max_width_obj`/`max_width_chunk`/`max_width_file`/`max_width_folder_name`
  were documented `NULL` — unlimited — while actually truncating at
  `128`/`128`/`64`/`12`; `sep_chunk` and `sep_file` were documented
  `"_"` while defaulting to `"-"`, contradicting the prose two lines
  below them, which already said “hyphen for chunk labels and file
  names”; `label_separator`, `organize_by` and `arrange_section_by` were
  documented `NULL` while carrying real values.
  `gen_qmd_chapters(path = )` was documented
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) while defaulting
  to `NULL`, and `n_range_glue_template_2` documented a comma where the
  template uses a hyphen. Three arguments —
  `insert_chunk(grouping_structure = )`,
  `read_default_draft_report_args(path = )` and
  `write_default_draft_report_args(path = )` — were given a documented
  default despite having none at all; they now read `// Required`, the
  form this package already uses for `data` and `chapter_structure`.
  `write_default_draft_report_args(ignore_args = )` was missing `"path"`
  from its listed vector.
- `draft_report(qmd_engine = )` is deliberately **not** part of the
  above, and the check added below encodes that. Its formal is
  `c("recursion", "loop")` — the whole menu
  [`rlang::arg_match()`](https://rlang.r-lib.org/reference/arg_match.html)
  picks from — but only the first element is ever the default, so the
  documented `"recursion"` is both correct and the more useful thing to
  state. The same reasoning covers `case`, `numbering_prefix`,
  `password_input` and `engine`, the package’s four other `arg_match()`
  arguments; none of them currently states a default in this format, but
  they are exempt on the same terms if they ever do.
- Four `@param` tags that named several arguments at once have been
  split, because a tag can carry only one `*default:*` line and the
  arguments sharing it no longer agree:
  `max_width_obj,max_width_chunk,max_width_file`,
  `sep_obj,sep_chunk,sep_file`,
  `n_range_glue_template_1,n_range_glue_template_2` and
  `report_includes_prefix,report_includes_suffix`. This is what had let
  the `max_width_*` and `sep_*` errors above hide — one `NULL` and one
  `"_"` standing in for three arguments each.
  [`gen_qmd_chapters()`](https://nifu-no.github.io/saros.base/dev/reference/gen_qmd_chapters.md)
  likewise now documents `path` and `replace_heading_for_group` itself
  rather than inheriting them from
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  via `@inheritParams`, since its own defaults for both are `NULL` where
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)’s
  are [`tempdir()`](https://rdrr.io/r/base/tempfile.html) and a
  three-entry vector;
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  always passes both explicitly, so the difference is only visible to a
  direct call.
- Two smaller consistency fixes in the same blocks, both found by review
  of the above.
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)’s
  combined `@param` tag for the six `*_qmd_start/end_section_filepath`
  arguments ended in a stray comma, so the generated `.Rd` listed an
  empty seventh argument name alongside them. And
  `write_default_draft_report_args(ignore_args = )` wrote its optional
  marker as `// Optional.` where the other 40 occurrences in the package
  use `` // *default:* `x` (`optional`) ``; it now matches.
- Fixed a stray backslash in four rendered defaults.
  `report_includes_prefix`, `report_includes_suffix` and both
  `n_range_glue_template_*` values contain braces, which the roxygen
  sources escaped by hand as `\{`. roxygen2 then escaped the backslash,
  so
  [`?draft_report`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  displayed `"\{\{< include "` rather than `"{{< include "` — a value no
  user could copy. Inline code spans need no manual brace escaping; what
  they do need is *balanced* braces within the tag, which is why each of
  the two `report_includes_*` blocks now also names its counterpart’s
  value.
- Added four conceptual vignettes, porting the orientation material that
  previously existed only as Norwegian prose on the Saros website
  ([\#185](https://github.com/NIFU-NO/saros.base/issues/185)).
  `vig_00_about_saros` covers what Saros is, its goals and success
  criteria, the macro/mesos/micro levels, the three-phase production
  process and the PISVEEP pass, the technology stack, and the analysis
  of the traditional report format that motivates generating it.
  `vig_08_adopting_saros` is written for project leads: what adoption
  costs, what the package can generate, and the ethics of offering
  institution-specific reports as an incentive to participate.
  `vig_09_projects_using_saros` lists the projects the system is built
  for. `vig_10_objections_and_limitations` collects the standard
  objections with their answers, plus the limitations expected to
  persist. All four are text-only — no figures, no executed code — and
  are picked up automatically by pkgdown, which has no `articles:` key.
- The “possible element types” table is no longer accurate and has been
  rewritten rather than translated. It documented an `element_names`
  argument enumerating compound names such as `uni_cat_prop_plot` and
  `bi_catcat_freq_plot2`, in which the number of variables involved, the
  variable type, the output form and the statistic were all encoded in
  one string. No such argument exists in saros.base —
  `git log -S"element_names" -- R/` returns nothing, so it never did.
  The successor is `refine_chapter_overview(chunk_templates = )`, whose
  rows carry `.template_name` plus
  `.template_variable_type_dep`/`.template_variable_type_indep`;
  univariate is now `NA` in the indep column rather than a `uni_`
  prefix, and proportions versus frequencies moved into a
  `saros::makeme()` argument. `vig_08_adopting_saros` documents the five
  default variants as they actually are, and includes a mapping table
  for anyone arriving from the old vocabulary. Worth noting for future
  readers: `.template_name` is not a validated, fixed set of permitted
  values — `chunk_templates` accepts arbitrary names — so the only
  genuinely closed vocabulary is `saros::get_makeme_types()`.
- `inst/WORDLIST` gained the Norwegian project and process names the new
  vignettes introduce (`Kompetansebarometeret`, `Spørringene`, `Plukk`,
  `Sammenfatt`, …), the acronyms (`PISVEEP`, `AGU`, `KYU`, `SSN`), and
  the tool names (`Typst`, `Pandoc`, `renv`, `nifutypst`, …). Note that
  `tests/spelling.R` runs with `error = FALSE` and there is no spelling
  job in CI, so the check reports without failing; the pre-existing
  British spellings in `NEWS.md` (`behaviour`, `serialised`,
  `normalised`) are left as they are.

### Bug fixes

- [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)’s
  `single_y_bivariates_if_indep_cats_above` and
  `single_y_bivariates_if_deps_above` now split bivariate sections into
  one chunk per dependent variable, as documented
  ([\#277](https://github.com/NIFU-NO/saros.base/issues/277)). Both
  arguments had never had any effect.
  `split_chapter_structure_groups_if_single_y_bivariates()` computed
  `.variable_group_dep` correctly and appended it to its own local copy
  of `organize_by`, but returned only the chapter structure, and the
  caller then grouped by the original `organize_by` — so the split was
  computed and thrown away. A battery of six items crossed with a
  12-category indep came out as one chunk of 72 bars, exactly the case
  the arguments exist to prevent, and passing `.variable_group_dep` in
  `organize_by` by hand was rejected by the validator, so there was no
  workaround. **Both arguments are on by default (`3` and `20`), so
  existing reports will change**: any bivariate section whose indep has
  more than three categories, or whose battery has more than twenty
  items, now yields one chunk per dependent variable. Univariate
  sections and bivariates at or below both thresholds are grouped
  exactly as before, under any `organize_by`: rows that are not split
  now share one `.variable_group_dep` value rather than one per label
  prefix, which the default `organize_by` made no difference to but a
  custom one without `.variable_label_prefix_dep` would have.
  `single_y_bivariates_if_indep_cats_above = NA` turns the split off.

  Three defects that the discarded split had kept invisible are fixed
  with it. The `_deps_above` condition tested
  `!is.na(.variable_name_indep)` to restrict itself to bivariates, but
  that column is by then a factor with `NA` as an explicit level, for
  which [`is.na()`](https://rdrr.io/r/base/NA.html) is `FALSE`; honoured
  as-is it would also have split every *univariate* battery above twenty
  items. And `.variable_group_id`, from which `.obj_name`, `.chunk_name`
  and `.file_name` are derived, was assigned before the split, so the
  split chunks shared one id and were named by collapsing the group’s
  `.variable_group_dep` integers plus a counter
  (`...-cat-plot-html-5-7-8-9-10-11-1`, `...-2`). The id is now assigned
  after the split, and the integer `.variable_group_dep` is kept out of
  names, so a split chunk is named after its own dependent variable
  (`p-1-x3-nationality-cat-plot-html`) and an unsplit chunk keeps
  exactly the name it had before. Finally,
  `single_y_bivariates_if_deps_above = NA` made the split condition `NA`
  rather than `FALSE`, leaving `NA` in `.variable_group_dep`; it is now
  treated as off.

- Reports using `setup_mesos_structure(mesos_var_subfolder = )` could
  not be rendered at all, and now can
  ([\#272](https://github.com/NIFU-NO/saros.base/issues/272)).
  `write_subfolder_metadata()` created a `_metadata.yml` at every
  intermediate subfolder level with `cat(file = f, append = TRUE)` — a
  **zero-byte** file. Quarto validates directory metadata for the whole
  project before executing anything, and rejects a zero-byte
  `_metadata.yml` with
  `Directory metadata validation failed ... (line 1, column 1) YAML value is missing`.
  The render therefore died at project level, whichever document was
  asked for, before a line of R ran. Confirmed by rendering two
  otherwise identical website projects differing only in whether that
  helper was called: without it the project renders, with it the render
  fails.

  The intermediate files now hold a literal
  [`{}`](https://rdrr.io/r/base/Paren.html) under a comment saying why.
  Which content works is not obvious and was measured rather than
  reasoned about: no file at all is accepted, a zero-byte file is
  rejected, [`{}`](https://rdrr.io/r/base/Paren.html) is accepted, a
  comment on its own is rejected, and — the trap —
  **`yaml::write_yaml(list(), f)` emits `[]`**, a sequence rather than a
  mapping, which Quarto also rejects. The obvious one-line fix does not
  work, so the placeholder is written literally rather than serialised.

  Two behaviours are preserved deliberately. A `_metadata.yml` a project
  has filled in at an intermediate level is still left untouched, which
  is what the previous `append = TRUE` bought. A **zero-byte** one, by
  contrast, is now overwritten: it is the artifact of this bug and
  leaves the project unrenderable, so re-running
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  repairs an existing project rather than preserving the breakage. The
  reader added in
  [\#270](https://github.com/NIFU-NO/saros.base/issues/270) goes on
  tolerating zero-byte files regardless, since every project generated
  before this fix has them on disk.

- [`aggregate_metadata_yml()`](https://nifu-no.github.io/saros.base/dev/reference/aggregate_metadata_yml.md),
  as it existed outside this package, aborted on the empty
  `_metadata.yml` files this package itself wrote at the time
  ([\#270](https://github.com/NIFU-NO/saros.base/issues/270); the writer
  was fixed in
  [\#272](https://github.com/NIFU-NO/saros.base/issues/272)).
  `write_subfolder_metadata()` then created a zero-byte `_metadata.yml`
  at every intermediate level of
  `setup_mesos_structure(mesos_var_subfolder = )`.
  [`yaml::read_yaml()`](https://yaml.r-lib.org/reference/read_yaml.html)
  returns `NULL` for such a file and `utils::modifyList(x, NULL)` errors
  with `is.list(val) is not TRUE`, so the walk died partway up **before
  reaching the group’s own file**, meaning `params$mesos_group` — the
  one parameter the mesos templates exist to consume — was never merged
  either. Any report using `mesos_var_subfolder` was affected. The
  reader that now ships here treats an empty or non-mapping
  `_metadata.yml` as contributing nothing, which is what the writer
  always meant by one. `tests/testthat/test-aggregate_metadata_yml.R`
  pins this against a fixture built by the package’s own writers rather
  than by hand, with a positive control asserting the zero-byte files
  are actually present. Tolerating them in the reader is necessary but
  not sufficient: Quarto rejects a zero-byte `_metadata.yml` outright
  (`Directory metadata validation failed ... YAML value is missing`), so
  a project containing one fails before any R runs. That is a defect in
  the writer rather than the reader and is filed separately as
  [\#272](https://github.com/NIFU-NO/saros.base/issues/272).

- `parameters$save` set in a `_metadata.yml` is now honoured rather than
  discarded ([\#270](https://github.com/NIFU-NO/saros.base/issues/270),
  finding 1). The external file assigns `parameters$save <- TRUE`
  unconditionally *after* aggregating, so of all the keys the
  inheritance chain carries, `save` was the one it could not — a `save:`
  in any `_metadata.yml` was read and immediately overwritten. The chunk
  this package emits floors the value instead of assigning it
  (`if (is.null(parameters$save)) parameters$save <- TRUE`), so the
  chain wins and the default applies only when nothing set one. The
  documented project-level override, assigning `parameters$save` in the
  project’s own `general_formatting.R`, is unaffected: it runs
  afterwards and is unconditional. **Note a consequence for reports that
  supply no `parameters` at all**: `save` was previously passed to
  `saros` as an unforced promise over an undefined symbol, which
  silently behaved as “do not save”, so chapters generated by this
  package alone never wrote figure or table files. They now do, and gain
  the `[CSV]`/`[PNG]` download links that `save` exists to produce. Set
  `draft_report(chapter_setup_parameters = FALSE)`, or `save: false` in
  a `_metadata.yml`, to keep the old behaviour.

- An eleventh template site, found by review of the fix above: variant
  4’s `chr_table` emitted an inline `` `r x` `` while assigning no `x`
  ([\#269](https://github.com/NIFU-NO/saros.base/issues/269)). It is
  that variant’s `cat_table_html` with the `nrange`/`link`/`x` lines
  removed and the inline expression left behind; variants 2 and 5’s
  `chr_table` emit no `` `r x` `` at all, which settles the fix as
  removing the orphan rather than restoring the computation. In a shared
  knitr environment this is not merely `object 'x' not found`: an
  earlier chunk may still have `x` bound, in which case the table
  renders another section’s caption. Neither existing guard reached it —
  `r_chunks()` matches only fenced blocks, and an inline use is not a
  subscript — so a third check now parses inline `` `r ...` `` and
  `` `{r} ...` `` expressions and reports any variable the template
  never assigns.

- Ten more default chunk template sites emitted code that could not run
  ([\#269](https://github.com/NIFU-NO/saros.base/issues/269)). Nine
  passed a bare `data` where the chapter’s own dataset was meant — seven
  as `saros::makeme(data = data, ...)` in variant 4, two as
  `data |> saros::makeme(...)` in variant 5. A generated chapter binds
  `data_<chapter>` and never binds `data`, so `data` resolved to
  [`utils::data`](https://rdrr.io/r/utils/data.html), **the function**,
  and the chunk died with `` `x` must be a vector, not a function. ``
  The tenth is variant 4’s `chr_table`, which assigned `tbl` and then
  read `tbls` — `vapply(tbls, ...)`, `names(tbls)`, `tbls[[.x]]` —
  giving `object 'tbls' not found`; the correct spelling is the plural,
  as its own `cat_table_html` siblings use at four other sites, because
  `makeme()` returns a list of tables there. That one is worse than a
  plain error in a mixed chapter: an earlier chunk does assign `tbls`,
  and knitr shares one environment across chunks, so the chr table would
  have silently rendered the **previous, unrelated table** rather than
  failing. Found by adversarial review of
  [\#267](https://github.com/NIFU-NO/saros.base/issues/267) rather than
  by the guards that PR added, which is the point of the two below. **A
  variant 5 chapter now renders end-to-end**; before this it aborted in
  its first table chunk, which is why render coverage had never extended
  past variant 1.

- Six default chunk template rows emitted code that could not run
  ([\#266](https://github.com/NIFU-NO/saros.base/issues/266)). Four of
  them — the univariate and bivariate `cat_table_html` of variants 2 and
  4 — emitted `x <- I(paste0(c(nrange, link), collapse=', '` with the
  closing parenthesis missing, which is a **parse error** in the
  generated document. The other two, variant 3’s univariate and
  bivariate `cat_table_html`, computed `table` and `nrange` and then
  referenced `link` in `paste0(c(nrange, link), ...)` without ever
  assigning it, giving `object 'link' not found` at render. Both are
  `cat_table_html`, the most-used table template, and between them they
  affect three of the five variants. The missing assignment is restored
  in the sibling form the other variants already use — variant 1 writes
  `link <- saros::make_link(data={.obj_name})` and variant 2
  `link <- saros::make_link(data = tbls[[.x]])`, so this one is
  `link <- saros::make_link(data = table)`; per the repo’s own rule, the
  neighbours settle it rather than it being an open design question.
  Note *where* the parse error sat, and why it survived: in variants 2
  and 4 the broken line is a string inside
  `knitr::knit_child(text = c(...))`, so the parent chunk parses
  perfectly well and the fault only exists once knitr assembles the
  child document at render time.
  **`tests/testthat/_snaps/qmd_snapshots.md` had been pinning the broken
  line as correct output** since the snapshots were introduced, which is
  worth recording: a snapshot proves output has not changed, never that
  it was right to begin with.

- `draft_report(format = )` now sets the Quarto output format of every
  generated file
  ([\#264](https://github.com/NIFU-NO/saros.base/issues/264)).
  `process_yaml()` has always taken a `format` argument, defaulting to
  `"html"`, and neither of its two call sites — `gen_qmd_chapters.R` and
  `gen_qmd_file.R` — ever passed it. So every chapter, `index.qmd` and
  the combined report declared `format: html`, and no argument anywhere
  on
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  could change it; the only escape was to hand-write a complete YAML
  file. That matters more than it sounds, because non-HTML output is
  plainly in scope for the project:
  [`gen_qmd_file()`](https://nifu-no.github.io/saros.base/dev/reference/gen_qmd_file.md)
  takes `output_formats` to build download links, and
  `inst/templates/PowerShell/` ships
  `Convert_docx_to_pdf_with_msword.ps1`. The default remains `"html"`,
  so no existing caller’s output moves. A supplied
  `chapter_yaml_file`/`index_yaml_file`/`report_yaml_file` still wins,
  since that path takes the whole front matter from the file — the
  argument does not merge into it. Note that `fig-dpi` sits in the same
  hardcoded list in `process_yaml()` and remains unreachable at `800`,
  roughly eight times Quarto’s default of 96; that is left alone here
  deliberately rather than overlooked.

- `draft_report(report_filename = NULL)` no longer aborts before writing
  anything ([\#265](https://github.com/NIFU-NO/saros.base/issues/265)).
  The behaviour is documented — “If NULL, will generate a filename based
  on the report title, prefixed with `0_`” — and the validator accepts
  `NULL`, and
  [`gen_qmd_file()`](https://nifu-no.github.io/saros.base/dev/reference/gen_qmd_file.md)
  implements it correctly. The run never reached it: `output_filename`
  for the index was built with
  `stringi::stri_replace_first_regex(str = args$report_filename, ...)`,
  which returns `character(0)` for `NULL`, and
  `check_string(null.ok = TRUE)` rejects an empty character vector as
  distinct from `NULL`. So a documented, validated input was converted
  into an invalid one on the way to the check, and the abort named
  `output_filename` — an internal argument of an internal function —
  rather than the argument the caller actually set. The index’s link
  target is now taken from the file
  [`gen_qmd_file()`](https://nifu-no.github.io/saros.base/dev/reference/gen_qmd_file.md)
  wrote, rather than re-derived from the argument. That is deliberate
  rather than merely keeping `NULL` as `NULL`: when the name is
  title-derived the argument does not carry it, so the index would
  otherwise have no way to name the report that exists. The string case
  is byte-identical to before. **This is the fourth argument in this
  package found declared, documented and inert** — after the four fixed
  in [\#232](https://github.com/NIFU-NO/saros.base/issues/232),
  `log_file` in
  [\#245](https://github.com/NIFU-NO/saros.base/issues/245), and
  `process_yaml(format=)` in the entry above — which is frequent enough
  that a systematic sweep of every formal, asking whether it is read and
  whether it is reachable, would now be worth more than continuing to
  find them one at a time.

- Generated chapters now render
  ([\#119](https://github.com/NIFU-NO/saros.base/issues/119)). The five
  default `chunk_templates` variants called `saros` and `gt` functions
  unqualified — `makeme()`, `make_link()`, `n_range()`/`n_range2()`,
  `girafe()`, `ggsaver`,
  `fig_height_h_barchart()`/`fig_height_h_barchart2()`,
  `get_fig_title_suffix_from_ggplot()` and `gt()` — and **nothing
  attached either package**: not the generated `.qmd`, not this package,
  not the project templates in `inst/`. A chapter produced with the
  documented defaults therefore aborted at render with
  `could not find function "fig_height_h_barchart"`. Note *where* it
  aborted: that call sits in a chunk header (`fig.height=`), which knitr
  evaluates before the chunk body, so the chapter died before executing
  a line of its own code — the reason the failure looked unrelated to
  the template that caused it. All 130 such references are now
  namespace-qualified, and every generated chapter additionally opens
  with a setup chunk attaching `saros` and `gt`. Both, deliberately:
  qualifying fixes the defaults, while the setup chunk also covers a
  project supplying its own `chunk_templates` written the way the
  defaults used to be. That chunk is controlled by the new
  `draft_report(chapter_setup_packages = )`, defaulting to
  `c("saros", "gt")`; `NULL` or
  [`character()`](https://rdrr.io/r/base/character.html) emits no setup
  chunk at all. It is configurable rather than fixed because neither
  package is in this package’s `Imports` or `Suggests` — attaching them
  unconditionally would not merely add a dependency, it would widen the
  blast radius, taking a project whose own templates never touch `gt`
  from “chapters using a gt template fail” to “every chapter fails”.
  Note that empty means no chunk rather than an empty one: knitr
  executes an empty `r` block and renders a cell for it, so the absence
  has to be total. The setup chunk is emitted unconditionally rather
  than beside the dataset import, which `attach_chapter_dataset = FALSE`
  skips entirely. Note that `saros` and `gt` are deliberately **not**
  added to `Suggests`: this package never calls them — the references
  are text inside template strings, executed by Quarto in a separate
  process — and declaring them would oblige `R/` to guard `pkg::` uses
  with `check_installed()`, which is impossible for a string.

- [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  now reports that a combined report will be empty
  ([\#119](https://github.com/NIFU-NO/saros.base/issues/119)).
  `combined_report` defaults to `TRUE` and `report_includes_files` to
  `FALSE`, so out of the box the function always wrote a `report.qmd`
  and always left it with no chapters in it; `index.qmd` likewise. This
  is not a render failure — Quarto renders that file happily, into an
  HTML document whose entire body is the title — which is exactly why it
  went unnoticed for so long. **Neither default is changed**, since
  flipping either would alter the generated output of every existing
  caller; only the silence is fixed. It is a `cli_inform()` rather than
  a warning on purpose: the pairing that triggers it is the *default*
  pairing, so a warning would fire on essentially every call — 55 times
  across this package’s own test suite — which is the shape that trains
  people to ignore warnings. A message is also how
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  already reports a defaulted argument.

- Documented that `*_qmd_start_section_filepath` and
  `*_qmd_end_section_filepath` files are processed as `glue` templates
  ([\#119](https://github.com/NIFU-NO/saros.base/issues/119)). This was
  not stated anywhere, and it is not a detail a caller can afford to
  discover by accident: braces must be doubled, so an R chunk in a
  snippet has to open with ```` ```{{r}} ````. A perfectly ordinary
  ```` ```{r} ```` fence aborts the run with `Template is invalid` /
  `object 'r' not found`, naming glue rather than the snippet. Since
  these snippets were the only mechanism by which a caller could attach
  the packages the templates needed, the two defects compounded: the fix
  for the first bug was booby-trapped by the second.

- `validate_chunk_templates()` now checks its input
  ([\#242](https://github.com/NIFU-NO/saros.base/issues/242)). Its
  core-column loop was
  `for (col in core_columns) if (!col %in% core_columns)` — the list
  compared against itself, so the condition was `FALSE` on every
  iteration and `chunk_templates` was never inspected at all. The
  function has never rejected a malformed template set in any version of
  this package; the string dates to the first commit. **The naive repair
  would have been worse than the bug**: `core_columns` named
  `.variable_type_dep`, which no `chunk_templates` has ever had, so
  changing the condition to `!col %in% names(chunk_templates)` would
  have made
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  abort on
  [`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
  — the package’s own defaults, and the default value of the argument.
  That name is **dropped rather than renamed**, which is the third
  possibility the issue did not list: `.variable_type_dep` is a
  *`chapter_structure`* column, documented on
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md),
  consumed by `validate_chapter_structure()` and
  `remove_from_chapter_structure_if_no_type_match()`, and named in
  `draft_report(ignore_heading_for_group = )`. It was a column from the
  neighbouring schema sitting in the wrong validator, not a stale
  spelling of `.template_variable_type_dep`. The required set is now the
  four columns the defaults actually carry: `.template_name`,
  `.template`, `.template_variable_type_dep` and
  `.template_variable_type_indep`. **All four are required because all
  four already failed when absent** — the check adds no new restriction,
  it only moves an existing failure to the point where `chunk_templates`
  can be named. Dropping `.template_name` gave a
  [`tidyselect::all_of()`](https://tidyselect.r-lib.org/reference/all_of.html)
  error from inside
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md);
  either type column gave `Must select at least one item`, from a
  tidyselect call in `remove_from_chapter_structure_if_no_type_match()`
  that the caller never made. The worst was `.template`, which passed
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  outright and surfaced one function later, inside
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md),
  as `chapter_structure is missing .template` — blaming an object the
  caller may never have touched. Not one of the four mentioned
  `chunk_templates`. This also settles the issue’s second question,
  abort versus warn for a cycle: it aborts, because no caller can be
  relying on an omission that has never worked. Missing columns are
  reported together in one message rather than one abort per column,
  since a hand-built template set typically misses more than one. The
  half of the test that would have caught the original bug — every
  default variant must pass — enumerates the variants from `.saros.env`
  rather than hardcoding, as there are five; it was verified by
  reintroducing `.variable_type_dep` into the required set, which breaks
  15 tests.

- `draft_report(log_file = )` now writes the log it documents, and both
  functions’ documented default for `log_file` has been corrected from
  `"_log.txt"` to `NULL`
  ([\#245](https://github.com/NIFU-NO/saros.base/issues/245)). The
  argument was documented, declared as a formal and validated, but never
  read — `draft_report(log_file = "run.log")` produced no file and no
  error. It was not always inert: it once wrote a run-time entry, and
  c73000f (“Remove timing in draft_report as it takes short time now”)
  deleted the timing without removing the argument. Note that
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  does not call
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  — it receives an already-refined `chapter_structure` — so none of the
  removal helpers that accept a `log_file` are on its path, and there
  was nothing to thread through; a new call site was required. The entry
  it now writes is the set of columns in `data` that the report does not
  use, via the existing `log_unused_variables()`. That helper has always
  had an `auxiliary_variables` parameter which no caller ever supplied,
  and
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  has no such argument, so its own list reports auxiliary columns as
  unused even though they are deliberately carried into the chapter
  datasets;
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  is the only function able to supply it, which is what makes this entry
  worth having alongside the existing one rather than a duplicate of it.
  The call is guarded on `log_file` being a string rather than made
  unconditional, because `log_unused_variables()` also informs via cli
  irrespective of `log_file` — calling it always would add a message to
  every existing
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  call. With the default (`NULL`) behaviour is therefore byte-identical
  to before. **The default deliberately remains `NULL`**: the fix is to
  the documentation, not to the default, so no run starts writing a
  `_log.txt` into the user’s working directory. The examples for both
  functions now demonstrate `log_file` with
  [`tempfile()`](https://rdrr.io/r/base/tempfile.html) for the same
  reason — an example writing a relative path would write into the
  user’s filespace, which CRAN policy forbids.

- `log_file = ""` is no longer accepted by either
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  or
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  ([\#245](https://github.com/NIFU-NO/saros.base/issues/245)).
  `cat(file = "")` writes to stdout rather than to a file, and this
  package’s
  [`is_string()`](https://nifu-no.github.io/saros.base/dev/reference/is_string.md)
  is `is.character(x) && length(x) == 1`, so an empty string passed
  validation and the log was printed to the console while no file was
  created anywhere — the one input for which the argument silently did
  something other than what it says. Both validators now require a
  non-empty string. They report it differently, which is each function’s
  pre-existing pattern and is left alone:
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  warns and falls back to `NULL`,
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  aborts. Found by review of the fix above rather than by
  [\#245](https://github.com/NIFU-NO/saros.base/issues/245) itself; it
  predates that fix and affected
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md),
  whose `log_file` already worked, just as much.

- Two default chunk templates now open the div they close
  ([\#246](https://github.com/NIFU-NO/saros.base/issues/246)). Variant
  1’s univariate `int_table_html` and variant 5’s univariate
  `int_plot_html` both ended with a bare `:::` and never emitted an
  opening fence. Both read as a bivariate sibling copied with the opener
  dropped rather than as a spurious close: the caption line survived
  intact, and the shape is otherwise identical to the sibling. The
  unmatched close reached generated `.qmd`, where Pandoc renders it as
  literal text or silently absorbs it depending on context — the benign
  direction, which is why it went unnoticed. An unmatched *open* is the
  dangerous one: it swallows subsequent content into the div and drops
  it from the table of contents, warning only in the render log. The
  templates now open `::: {#tbl-{.chunk_name}}` and
  `::: {#fig-{.chunk_name}}` respectively, each matching what the body
  actually emits — the first is a table, the second a plot. Neither
  template is reachable without a numeric `dep`, and no snapshot fixture
  had one, which is why nothing caught this;
  `tests/testthat/test-qmd_snapshots.R` now carries a numeric fixture
  and pins both bodies.

- Variant 1’s univariate `int_table_html` now returns its summary table
  instead of calling `girafe()` on it
  ([\#246](https://github.com/NIFU-NO/saros.base/issues/246)). This is
  the same template as the missing `#tbl-` fence above and is fixed with
  it, because a table cross-reference anchor on a body emitting a
  ggiraph widget would be a knowingly-broken cross-reference. The
  template was in fact not renderable at all:
  `makeme(type = 'int_table_html')` returns a plain tibble, so
  `{.obj_name}$data` was `NULL` and the download link silently resolved
  to nothing, and the following `make_link(..., save_fn = ggsaver)`
  aborted the whole chapter with
  `no applicable method for 'grid.draw' applied to an object of class "tbl_df"`
  — reported as a misleading `Do you have write access to '.'?`. The
  render never reached the `girafe()` call. The body now takes its
  download link from the table itself and wraps the result in `gt()`,
  following the `cat_table_html` siblings
  (`make_link(data = {.obj_name})`, `gt({.obj_name})`). `gt()` matters
  here rather than returning the bare tibble: a data frame printed by
  knitr becomes a verbatim console dump inside the table float, and
  tibble’s print method drops trailing columns at the default width —
  the `Max` column vanished from the rendered report. With `gt()` the
  chapter renders a real HTML table carrying all eleven columns, and
  `@tbl-` resolves to “Table 1”. **The `[PNG]` download link is gone
  from this template**, deliberately: there is no plot to save. It is
  the only default template that called `girafe()` on a table, and there
  is no bivariate `int_table_html` anywhere — it exists once, in variant
  1, univariate.

- A mesos group whose name sanitizes to an empty string no longer
  overwrites `<mesos_var>/_metadata.yml`
  ([\#244](https://github.com/NIFU-NO/saros.base/issues/244)).
  [`filename_sanitizer()`](https://nifu-no.github.io/saros.base/dev/reference/filename_sanitizer.md)
  returned `""` for a group name in which every character was illegal —
  `"***"` became separators only, and `avoid_ending_with_specials()`
  then removed those — and
  [`fs::path()`](https://fs.r-lib.org/reference/path.html) drops an
  empty segment silently, so the group’s `_metadata.yml` was written to
  the *mesos variable’s* metadata file instead of to a folder of its
  own. That destroyed `params$mesos_var` and `params$mesos_var_pretty`
  for every sibling group, and the group’s own folder was never created;
  its stub also landed at `<mesos_var>/<file>.qmd`.
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  reported `Mesos structure created successfully` throughout. Note which
  group was hit:
  [`make.unique()`](https://rdrr.io/r/base/make.unique.html)
  disambiguated the second and later collisions into `_1`, `_2`, so the
  *first* group with an unsanitizable name got the empty name and the
  ones after it were merely renamed oddly. Same failure shape as
  [\#212](https://github.com/NIFU-NO/saros.base/issues/212) — a path
  computation that silently escapes its intended directory, with a
  success message. Two independent guards now:
  [`filename_sanitizer()`](https://nifu-no.github.io/saros.base/dev/reference/filename_sanitizer.md)
  substitutes `"unnamed"` for any element that would come back empty,
  and `extract_mesos_metadata()` aborts if any abbreviation is empty or
  duplicated. The substitute is one fixed word rather than anything
  derived from the element’s position, because the function must map
  equal inputs to equal outputs:
  `add_chapter_foldername_to_chapter_structure()` sanitizes the whole
  `chapter` column — one element per row, so a chapter repeats — with
  `make_unique = FALSE`, and a positional substitute would give a single
  chapter a different folder name in each of its rows. Two *different*
  names that both sanitize away therefore collapse onto each other,
  which is ordinary behaviour for this function (`"a b"` and `"a-b"`
  already both give `"a_b"`) and is what `make_unique` exists to
  resolve. `"unnamed"` is purely alphanumeric, so it survives
  `valid_obj`, `to_lower`, the trailing-separator trim and any `sep`; it
  is deliberately not truncated to `max_chars`, since a name a few
  characters too long is harmless where an empty one is not. `NA` is
  still passed through as `NA`, which callers distinguish from a name
  that sanitized away.

- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  now abort when two mesos groups share an abbreviation
  ([\#244](https://github.com/NIFU-NO/saros.base/issues/244)).
  [`make.unique()`](https://rdrr.io/r/base/make.unique.html) is applied
  to generated abbreviations only, never to a user-supplied abbreviation
  column, so two groups given the same explicit abbreviation collapsed
  into one folder and the last one written won — again silently, and
  again with a success message. The check is in
  `extract_mesos_metadata()`, so it covers both entry points and any
  future route to a bad abbreviation, and metadata for every mesos
  variable is now extracted before the writing loop begins, so a fault
  in the second mesos variable no longer leaves the first one
  half-written. **This turns two previously silent cases into errors**,
  which is the intended change: both destroy files that already exist,
  so continuing is worse than stopping. An all-`NA` abbreviation column
  is rejected too, by the entry immediately below
  ([\#253](https://github.com/NIFU-NO/saros.base/issues/253)); this
  check did not reach it, because such a column was filtered to length
  zero upstream and a length-zero vector has nothing empty or duplicated
  in it. One caveat on the wording of the error: reached through
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)’s
  legacy two-column path, an *empty* explicit abbreviation is reported
  as a *duplicate* one, because `handle_legacy_format()` drops the empty
  string and `[[<-.data.frame` recycles the shortened column,
  fabricating a copy of the neighbouring group’s abbreviation before the
  check ever sees it
  ([\#248](https://github.com/NIFU-NO/saros.base/issues/248)). The abort
  still happens and nothing is written, which is what matters here; the
  fabrication itself, and that mis-wording with it, is fixed by the
  entry immediately below.

- [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  no longer copies one mesos group’s value onto another when a legacy
  `mesos_groups` data frame needs cleaning
  ([\#248](https://github.com/NIFU-NO/saros.base/issues/248)).
  `handle_legacy_format()` cleaned the two columns of such a frame
  independently and in place — `df[[1]] <- clean_group_data(df[[1]])`,
  and the same for `df[[2]]`. `clean_group_data()` drops `NA` and `""`,
  so it can hand back a vector shorter than the column it replaces, and
  `[[<-.data.frame` then recycles that vector back over the original
  number of rows.
  `data.frame(Skole = c("Skole A", "Skole B"), abbr = c("SK", ""))` came
  back with `abbr` of `c("SK", "SK")`: the empty abbreviation was not
  rejected, it was replaced by the previous group’s. Where the shortened
  length did not divide evenly the conversion died instead, with the raw
  base R message `replacement has 2 rows, data has 3`, which names an
  internal assignment rather than anything the caller supplied. Rows are
  now filtered as rows, so a group name and its abbreviation stay on the
  same row. The abbreviation case had been contained since
  [\#244](https://github.com/NIFU-NO/saros.base/issues/244) — the
  fabricated duplicate collided, so `validate_mesos_groups_abbr()`
  aborted before anything was written — but only because it collided,
  and it was reported as a uniqueness fault when it was an emptiness
  one. **The shape that containment did not cover is a fabricated group
  *name***: `data.frame(Skole = c("Skole A", ""), abbr = c("A", "B"))`
  recycled `"Skole A"` onto the second row while the abbreviations
  stayed distinct and non-empty, so nothing objected — the run wrote
  `Skole/A` and `Skole/B`, both recording `params$mesos_group: Skole A`,
  and reported `Mesos structure created successfully`. One group was
  addressable under two folders, and the row that should have been
  dropped was not. An empty abbreviation is now left in the column
  rather than dropped, so `validate_mesos_groups_abbr()` rejects it by
  naming the group it belongs to; `NA` is normalised to `""` alongside
  it, which matters precisely because the column is no longer filtered —
  an `NA` left as it is would have been dropped further downstream by
  `extract_mesos_metadata()`, which filtered the group names and the
  abbreviations separately until
  [\#253](https://github.com/NIFU-NO/saros.base/issues/253) below, and
  the run would then have got as far as writing the stubs before
  aborting on the resulting length mismatch. `clean_group_data()`’s
  `Group data must be a non-empty character vector.` abort stays where
  it is and keeps serving `handle_named_list()` and
  `handle_data_frame()`, which build a data frame *from* a bare vector
  and so have no second column to fall out of step with; the legacy path
  carries its own emptiness check instead, which can say which of the
  supplied data frames was empty. Group names of only whitespace are
  unaffected — [`nzchar()`](https://rdrr.io/r/base/nchar.html) is the
  test, not [`trimws()`](https://rdrr.io/r/base/trimws.html), so `" "`
  remains a usable if odd group name, as
  [\#244](https://github.com/NIFU-NO/saros.base/issues/244) pinned.

- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  no longer pairs a mesos group with another group’s abbreviation
  ([\#253](https://github.com/NIFU-NO/saros.base/issues/253)). This is
  [\#248](https://github.com/NIFU-NO/saros.base/issues/248) at the
  second entry point. `extract_mesos_metadata()` filtered two parallel
  vectors for `NA` independently —
  `mesos_groups_pretty <- mesos_groups_pretty[!is.na(mesos_groups_pretty)]`,
  and the same for `mesos_groups_abbr` — and nothing held them in step,
  so an `NA` in one column but not the other shifted every later element
  of that vector relative to the other.
  `data.frame(Skole = c("Skole A", "Skole B"), abbr = c(NA, "B"))` came
  back with two group names and the single abbreviation `"B"`, giving
  `"Skole A"` — the group with no abbreviation — the folder belonging to
  `"Skole B"`. `validate_mesos_groups_abbr()`
  ([\#244](https://github.com/NIFU-NO/saros.base/issues/244)) did not
  catch it: a borrowed abbreviation is neither empty nor duplicated. End
  to end the misalignment did not stay silent, but it never reached a
  guard in this package either — the shortened vector was recycled into
  a [`data.frame()`](https://rdrr.io/r/base/data.frame.html) beside a
  full-length one and the run died in base R with
  `arguments imply differing number of rows: 1, 2`, which names neither
  the mesos variable, nor the group, nor the fact that an abbreviation
  was what was missing. A single `keep` mask, derived from the group
  names, now indexes both vectors, so they are aligned by construction
  rather than by coincidence; the group names are what it is derived
  from because a missing group name is what makes a row unusable, which
  is the rule `handle_legacy_format()` already applies. **An
  abbreviation column of nothing but `NA` is now an error rather than a
  silent length-zero vector**, which is the intended change and the
  reason the pinned test at `tests/testthat/test-setup_mesos.R` was
  rewritten. That length-zero vector looked like “no abbreviations
  supplied, so generate them” and was not: it made
  `create_includes_content_path_df()` skip the group-folder level and
  `create_metadata_yml()` abort on its length guard, *after*
  `<mesos_var>/_metadata.yml`, `index.qmd` and the stubs had been
  written — a failed run leaving a directory standing that a retry would
  have to overwrite, reported with a message naming
  `mesos_groups_pretty` and `mesos_groups_abbr`, two internal variables
  the caller never supplied. The legacy route had reported that same
  input properly since
  [\#248](https://github.com/NIFU-NO/saros.base/issues/248), so the two
  entry points disagreed; both now abort by naming the groups, and
  neither writes anything. Only an *absent* column still means “generate
  them”.

- [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  now keeps the label on a legacy `mesos_groups` column, so both entry
  points title the mesos variable the same way
  ([\#254](https://github.com/NIFU-NO/saros.base/issues/254)).
  `handle_legacy_format()` row-subsets with `[.data.frame`, which
  subsets each column with `[` and so keeps names/dim/dimnames and drops
  everything else — a `label` among them. `extract_mesos_metadata()`
  reads that label through `get_raw_labels(col_pos = 1)` and falls back
  to the column name
  ([\#188](https://github.com/NIFU-NO/saros.base/issues/188)), so a
  labelled data frame produced a human-readable `mesos_var_pretty`
  through
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and the bare column name through
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  — the same asymmetry between the two routes that
  [\#188](https://github.com/NIFU-NO/saros.base/issues/188) closed. Not
  a regression from
  [\#248](https://github.com/NIFU-NO/saros.base/issues/248): the
  `clean_group_data()` call the row filter replaced began with
  [`as.character()`](https://rdrr.io/r/base/character.html), which drops
  the label just as thoroughly, so the label had never survived this
  path; [\#248](https://github.com/NIFU-NO/saros.base/issues/248)
  changed the mechanism, not the outcome. Labels belong here, and the
  question did not need a judgement call — the two sibling handlers in
  the same file both set one explicitly, `handle_named_list()` assigning
  the variable name and `handle_data_frame()` carrying the source label
  through with a fallback to the column name, and
  `handle_legacy_format()` was the only one of the three that did not.
  The attribute is captured before the filter and restored after the
  abbreviation column has been rebuilt, so that replacing that column
  does not undo the restoration. Only `label` is restored, because
  nothing downstream reads any other attribute, and columns are
  addressed by position rather than by name, because a legacy data frame
  may repeat a column name. No column-name fallback is added here, since
  `extract_mesos_metadata()` already has one and duplicating it would
  put the same fallback in two places. One divergence of the same class
  is left open deliberately: `handle_legacy_format()` drops rows whose
  group name is `""` while `extract_mesos_metadata()` keeps them, and
  [`?setup_mesos`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  documents only that `NA` is ignored — closing it would renegotiate
  [\#244](https://github.com/NIFU-NO/saros.base/issues/244)’s pin that a
  whitespace-only group name stays usable.

- [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  now warns when a `.template` repeats the same `insert_text()` call
  ([\#210](https://github.com/NIFU-NO/saros.base/issues/210)). Projects
  inject auxiliary text by wrapping every template with a
  `before=TRUE`/`before=FALSE` pair, and that wrap is written out
  longhand in two places — the generation script and
  `apply_template_mutations()`. Neither knows about the other, so
  applying both wraps each template twice and every inserted passage is
  emitted twice in the generated qmd. Neither `insert_text()` nor
  `apply_template_mutations()` lives in saros.base, so nothing here can
  prevent the doubling; the package only ever sees the already-doubled
  string arriving in `chunk_templates$.template`. This is therefore a
  lint on the incoming data: it names the affected templates and the
  repeated call, and returns the templates unchanged. **This adds a
  warning to existing calls** that pass doubly-wrapped templates — which
  are already producing doubled output. The check keys on an *identical*
  repeated call rather than a count of `insert_text()` calls, because a
  template may legitimately address several insertion points; those
  calls differ in their arguments, whereas re-wrapping reproduces one
  verbatim. Whitespace is ignored when comparing, since the two copies
  of the wrap are separately authored and drift in spacing.

- A section that matches no rows no longer emits the previous sibling’s
  chunk under its own heading
  ([\#239](https://github.com/NIFU-NO/saros.base/issues/239)). `new_out`
  was threaded through the sibling loop in `gen_qmd_node()` and
  reassigned only when a section was non-empty, so an empty section kept
  whatever the sibling before it produced — a figure or table appearing
  under a heading it does not belong to, with no error and no warning,
  and looking entirely plausible in the rendered report. This was latent
  rather than live: `grouped_data` is
  [`distinct()`](https://dplyr.tidyverse.org/reference/distinct.html)
  over the grouping columns of `chapter_structure`, so every traversal
  path corresponds to at least one real row and no empty section arises
  today (instrumenting 66 deepest-level calls across five report shapes
  found none). But that is an invariant held elsewhere, not a local
  guarantee — a change to how `grouped_data` is derived, to `NA`
  handling in `prepare_chapter_structure_section()`’s filter, or a new
  grouping column whose values do not round-trip through
  [`as.character()`](https://rdrr.io/r/base/character.html) would have
  made it live. `new_out` is now local to each node, so an empty section
  contributes nothing, not even its heading. Both `qmd_engine` values
  were affected identically and both are fixed by the one change; the
  now-dead `new_out` state has been dropped from the recursion’s loop
  variable and the loop engine’s stack frame.
  `tests/testthat/test-qmd_empty_section.R` constructs the empty section
  directly, since the integration path cannot produce one.

- `draft_report(require_common_categories = TRUE)` now performs the
  check it documents
  ([\#232](https://github.com/NIFU-NO/saros.base/issues/232)). The
  argument was validated but never read, and the
  `check_category_pairs()` helper implementing it had no caller.
  Dependent variables within a section — the set that ends up in one
  figure — are now checked for at least one shared response category,
  before any files are written. Only factor columns are compared, since
  a “common category” is not meaningful for numeric or free-text
  variables. Set `require_common_categories = FALSE` to skip.

- `refine_chapter_overview(keep_dep_indep_if_no_overlap = FALSE)` now
  removes bivariate entries whose dependent and independent variables
  never co-occur
  ([\#232](https://github.com/NIFU-NO/saros.base/issues/232)). The call
  site was short-circuited with `if (FALSE && ...)`, so the argument had
  no effect. Enabling it exposed a latent crash in
  `remove_from_chapter_structure_if_no_overlap()`:
  `.variable_name_dep`/`_indep` are factors that may carry `NA` as an
  explicit level, for which [`is.na()`](https://rdrr.io/r/base/NA.html)
  on the factor is `FALSE`, so such rows reached `data[[NA]]` and
  aborted. The comparison now runs on the character form.

- `create_r_files(r_add_file_scope = FALSE)` now actually omits the
  `file_scope` column from the generated placeholder files
  ([\#232](https://github.com/NIFU-NO/saros.base/issues/232)). The flag
  was accepted and ignored, so the scope was written either way. The
  placeholder file is still created in both cases, and the default
  (`TRUE`) is unchanged.

- `create_email_credentials(ignore_missing_emails = FALSE)` now warns
  about usernames that exist in the password file but have no email
  address ([\#232](https://github.com/NIFU-NO/saros.base/issues/232)).
  This is the direction the argument documents; the function previously
  only warned about the opposite case, and never read the flag. Such
  accounts silently received no credentials. **This adds a warning to
  existing calls** where the password file contains accounts absent from
  `email_data_frame`; pass `ignore_missing_emails = TRUE` to silence it.

- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  no longer writes `.na.character` as the title of
  `<mesos_var>/index.qmd`
  ([\#188](https://github.com/NIFU-NO/saros.base/issues/188)).
  `extract_mesos_metadata()` guarded its fallback with
  [`is.null()`](https://rdrr.io/r/base/NULL.html), but
  [`get_raw_labels()`](https://nifu-no.github.io/saros.base/dev/reference/get_raw_labels.md)
  returns `NA_character_` for an unlabelled column, so the display name
  stayed `NA` and was serialised into the site.
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  was unaffected because it always attaches a label internally — which
  is what made the two entry points produce different output. They now
  agree on every generated file except the `_metadata.yml` subtitle,
  which legitimately includes the `main_directory` folder name only when
  one is supplied.

- Generated mesos stub and `index.qmd` files now end with a newline.
  Their absence made
  [`readLines()`](https://rdrr.io/r/base/readLines.html) and other text
  tools warn about an incomplete final line.

- [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  is now reproducible
  ([\#213](https://github.com/NIFU-NO/saros.base/issues/213)). Heading
  anchors carried two RNG-drawn digits, so identical inputs produced
  different `.qmd` files on every run. Quarto’s `freeze` cache keys on
  file content, so it missed on every chapter after every regeneration —
  a one-line change in data preparation forced a full re-render of the
  entire site. The suffix is now a short hash of the heading’s position
  in the grouping tree, which is stable across runs and a stronger
  disambiguator than two digits (which collided for 1% of colliding
  pairs).
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  no longer draws from the session RNG at all.

- Chapter files no longer contain two first-level headings
  ([\#207](https://github.com/NIFU-NO/saros.base/issues/207)).
  `.chapter_number` has been added to the `ignore_heading_for_group`
  default. The default listed `"chapter"`, but the column grouped on is
  `.chapter_number`, so the guard never fired and the chapter title was
  emitted both directly and by the grouping machinery. Remove
  `.chapter_number` from the argument to restore the previous
  grouping-generated heading, which carries a `{#sec-}` anchor.

- [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  and
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  no longer overwrite the authored `_*.qmd` chapter sources in
  `main_directory`
  ([\#212](https://github.com/NIFU-NO/saros.base/issues/212)). A stub
  was emitted at the top level, replacing each source file with an
  include pointing outside `main_directory`. The failure was silent and
  repeated on every run, so restoring the files from version control was
  not sufficient.

- Mesos `{{< include >}}` paths now resolve
  ([\#212](https://github.com/NIFU-NO/saros.base/issues/212)). The
  relative path scaled with the directory level
  (`rep("../", path_lvl)`), but consecutive levels always differ by
  exactly one component, so every level above the innermost skipped a
  directory and eventually escaped `main_directory`. Quarto does not
  error on an unresolvable include, so affected group pages rendered as
  empty documents with correct titles and `_metadata.yml`.

- A multi-component `mesos_var_subfolder` such as `"Rapport/Del1"` now
  nests instead of erroring
  ([\#212](https://github.com/NIFU-NO/saros.base/issues/212)).
  `write_subfolder_metadata()` vectorised over the components rather
  than nesting them, addressing a non-existent sibling directory and
  failing with `cannot open the connection` after stub files had already
  been written. This affected the documented example in
  [`?setup_mesos_structure`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md),
  which used `mesos_var_subfolder = "reports/Q1"`.

- Removed the stray `'#\newpage'` element from the tabset chunk
  templates ([\#214](https://github.com/NIFU-NO/saros.base/issues/214)).
  The single backslash was re-parsed by R as a newline escape when the
  generated qmd was rendered, so the text `ewpage` appeared above every
  tabset on every page. Affected 6 of 7 templates in
  `get_chunk_template_defaults(2)` and 3 of 7 in variant 4. A page break
  was meaningless in these HTML templates in any case.

- [`delete_freeze()`](https://nifu-no.github.io/saros.base/dev/reference/delete_freeze.md)
  is now actually exported
  ([\#219](https://github.com/NIFU-NO/saros.base/issues/219)). It was
  documented with `@export` and had a generated `man/delete_freeze.Rd`,
  but `NAMESPACE` had not been regenerated, so
  [`saros.base::delete_freeze()`](https://nifu-no.github.io/saros.base/dev/reference/delete_freeze.md)
  failed with “not an exported object”.

- `draft_report(title = )` is no longer a silent no-op
  ([\#208](https://github.com/NIFU-NO/saros.base/issues/208),
  [\#184](https://github.com/NIFU-NO/saros.base/issues/184)).
  `process_yaml()` only assigned the title when an explicit `yaml_file`
  was supplied, so `index.qmd` and `report.qmd` were written without a
  `title` field in the default case.

- Chapter qmd-files now receive their `chapter` name as the YAML `title`
  ([\#208](https://github.com/NIFU-NO/saros.base/issues/208),
  [\#184](https://github.com/NIFU-NO/saros.base/issues/184)). Previously
  [`gen_qmd_chapters()`](https://nifu-no.github.io/saros.base/dev/reference/gen_qmd_chapters.md)
  passed `title = NULL`, leaving Quarto to infer the page title from the
  first body heading — which is why titles varied across Quarto
  versions, and why projects post-processed the heading into the header
  with regexes that truncated at hyphens.

- Mesos group `_metadata.yml` files now get the `title` field that
  [`?setup_mesos`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  documents for `subtitle_separator`
  ([\#184](https://github.com/NIFU-NO/saros.base/issues/184)). The
  assignment was commented out, and referred to an out-of-scope
  variable.

- `.variable_label_suffix` is now whitespace-normalised like the prefix
  ([\#216](https://github.com/NIFU-NO/saros.base/issues/216)).
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  passed `.variable_label_prefix` to `trim_columns()` twice and never
  passed the suffix, so label suffixes kept leading/trailing spaces and
  internal runs of spaces. These suffixes become section headings, where
  leading whitespace is significant in Markdown. Only visible with a
  `label_separator` that does not itself include surrounding spaces,
  e.g. `":"`.

- [`delete_freeze()`](https://nifu-no.github.io/saros.base/dev/reference/delete_freeze.md)
  no longer warns `no non-missing arguments to max` when a `_freeze`
  entry contains no files
  ([\#220](https://github.com/NIFU-NO/saros.base/issues/220)). Such an
  entry is stale and is still deleted; only the spurious warning is
  gone. Staleness now also ignores directory mtimes, and `_freeze`
  itself is excluded when discovering `.qmd` files.

- Suggested packages are now used conditionally, per R-exts
  ([\#215](https://github.com/NIFU-NO/saros.base/issues/215)). `srvyr`
  (in `ungroup_data()`) and `writexl`/`readr`/`haven` (in
  `tabular_write()`) are guarded with
  [`rlang::check_installed()`](https://rlang.r-lib.org/reference/is_installed.html),
  which reports an actionable install prompt instead of “there is no
  package called …”. The single
  [`purrr::compact()`](https://purrr.tidyverse.org/reference/keep.html)
  call was replaced with base R.

### New features

- [`aggregate_metadata_yml()`](https://nifu-no.github.io/saros.base/dev/reference/aggregate_metadata_yml.md)
  reads the `_metadata.yml` inheritance chain this package has always
  written, and `draft_report(chapter_setup_parameters = )` makes every
  generated chapter build its `parameters` object from it
  ([\#270](https://github.com/NIFU-NO/saros.base/issues/270)). Until now
  `saros.base` emitted `_metadata.yml` files carrying `params:` at the
  mesos variable and group levels (`setup_mesos.R`) while the only
  function able to read them back lived in an organization’s
  `general_formatting.R`, outside any repository — so the two ends of
  the chain could disagree, and did. The stated reason for the split,
  avoiding a `yaml` dependency, had already lapsed: `yaml` is in
  `Imports`. The new function collects every `_metadata.yml` from the
  Quarto project root down to `path` and merges them with
  [`utils::modifyList()`](https://rdrr.io/r/utils/modifyList.html), so a
  deeper folder overrides a shallower one and `params$mesos_group` set
  beside a chapter beats a `params:` set for the whole wave. Generated
  chapters now open with a second setup chunk — separate from the
  [`library()`](https://rdrr.io/r/base/library.html) one, because
  `chapter_setup_packages = NULL` is the documented escape hatch for a
  project needing neither `saros` nor `gt` and must not silently take
  `parameters` with it — which assigns `parameters` only when nothing
  has assigned it already. That keeps it a floor rather than an
  override: a project sourcing its own `general_formatting.R` first
  keeps its object, and one sourcing it afterwards overwrites this
  exactly as before. **What this does not do is unblock the mesos
  variants**, and an earlier draft of this entry claimed otherwise.
  Counted rather than assumed: variants 4 and 5 read `parameters$` at
  four sites each, variants 2 and 3 read only Quarto’s `params`, and
  variant 1 neither. A standalone variant 4 chapter fails identically
  before and after this change, inside `saros::makeme()` with
  \``mesos_var` and `mesos_group` must be specified (as
  strings)`, because a generated chapter's YAML declares no`params:`— that is Quarto's mechanism, not this one, and reaching it needs a`\_metadata.yml`inside a project, which `[`#272`](https://github.com/NIFU-NO/saros.base/issues/272)` currently prevents. Variant 5 already rendered before this change too, since`parameters\$save`was an unforced promise over an undefined symbol; what changes for it is that`save\`
  now carries a real value and therefore actually saves.
- **Two deliberate differences from the external function that is being
  replaced**, both visible to any project that switches to this one.
  First, the walk is bounded by the Quarto project root — the nearest
  ancestor holding a `_quarto.yml` *or* a `_quarto.yaml`, both spellings
  being live in the wild — rather than by the first ancestor lacking a
  `_metadata.yml`. The original broke at the first gap, so a
  project-level `_metadata.yml` was unreachable from any chapter with an
  intervening folder that had none; the new rule reaches it. A
  `_metadata.yml` *above* the project root is not read, and when no
  project file is found at all only `path` itself is, so the walk can
  never escape into unrelated folders. Second, it takes a `path`
  (default `"."`, correct at render time because Quarto executes a
  document with the working directory set to that document’s own folder)
  instead of calling
  [`knitr::current_input()`](https://rdrr.io/pkg/knitr/man/current_input.html);
  `knitr` is in neither `Imports` nor `Suggests` here, and a function
  that only works inside a knit cannot be tested at all. Both
  `_metadata.yml` and `_metadata.yaml` are read, the latter winning if a
  folder somehow holds both.
- Added `default_chunk_templates_5`: a new simplified template set for
  single crowd reports without mesos structure. Uses cleaner helper
  functions like `get_fig_title_suffix_from_ggplot()` for more
  streamlined code generation.
- `draft_report(qmd_engine = )` selects how the grouping tree is
  traversed when assembling each chapter
  ([\#19](https://github.com/NIFU-NO/saros.base/issues/19)).
  `"recursion"` (the default, and the original implementation) makes one
  R call per node, so a deep `organize_by` is bounded by
  `options("expressions")` and the C stack. `"loop"` walks the same tree
  with an explicit stack, bounded by heap instead. The two produce
  byte-identical output; `tests/testthat/test-qmd_engines.R` asserts
  that across five report shapes, including the bundled example, and
  `tests/testthat/test-qmd_engines_ordering.R` additionally pins
  ordering, grouping and sorting across five `organize_by` shapes, three
  `arrange_section_by` directions, both `na_first_in_section` settings,
  reversed chapter declaration and a degenerate single-value tree.
  Measured on the bundled example the two are within noise of each other
  (5.3s vs 4.8s at the default depth, 18.1s vs 18.2s with one extra
  grouping level), so this is about depth headroom and having a
  fallback, not speed.
- `draft_report(glue_heading_for_group = )` rewrites the *text* of the
  headings at one level of the grouping tree, which nothing could
  previously reach. Names are grouping columns, as in
  `ignore_heading_for_group`; values are `glue` templates in which
  `{heading}` is the label that would otherwise have been written.
  `c(.variable_name_indep = "By {tolower(heading)}")` turns `### Gender`
  into `### By gender`, so a reader who sees the sub-heading and the
  figure without the parent heading above them still knows the section
  is about self-efficacy. Note the key: `.variable_name_indep` is the
  column *grouped on*, while `replace_heading_for_group` makes
  `.variable_label_suffix_indep` supply the label — the four
  `*_heading_for_group` arguments all key on the former, and this one
  follows them rather than inventing a second convention. Because each
  grouping column occupies a fixed position in `organize_by`, naming a
  column is how a heading *level* is targeted. Arbitrary R runs inside
  the braces, so `{sub("^(.)", "\\L\\1", heading, perl = TRUE)}`
  lowercases only the first letter and a template with no placeholder at
  all gives a fixed heading; a malformed template aborts through the
  package’s existing `glue_err()`, naming the argument. **The existing
  `prefix_heading_for_group`/`suffix_heading_for_group` are not this**
  and are unchanged: they emit whole lines above and below the heading —
  `stri_c(prefix, "\n", "##", ...)` — so they can add a paragraph around
  a section but cannot alter the heading itself. The two compose. The
  template is applied after `replace_heading_for_group` has chosen the
  source column and before the `{#sec-}` anchor is appended, so the
  anchor stays derived from the group’s *value*: editing a template
  moves no cross-reference and invalidates no Quarto `freeze` cache, the
  property [\#213](https://github.com/NIFU-NO/saros.base/issues/213)
  established. A group listed in `ignore_heading_for_group` emits no
  heading and is therefore unaffected. The default is `NULL` and output
  is byte-identical to before when it is not set. Both `qmd_engine`
  engines hand the argument to `gen_qmd_node()` separately, so
  `test-qmd_engines.R` pins them equal with a template in force —
  threading it into only one would otherwise have left every other test
  green, since the integration test runs the default engine alone.

### Testing

- `tests/testthat/test-setup_mesos_subfolder_metadata.R`
  ([\#272](https://github.com/NIFU-NO/saros.base/issues/272)), whose
  central guard is a **Quarto render** rather than a file-existence
  check. The previous coverage asserted only that the intermediate files
  were written, which is exactly what the defect did — the files existed
  and were fatal. The render needs only Quarto, not `saros` or `gt`,
  because the failure is Quarto refusing the project’s directory
  metadata before any R executes; that makes it substantially cheaper
  than the render tests in `test-generated_qmd_renders.R`. Verified by
  mutation: reverting to the zero-byte writer, and separately switching
  to `yaml::write_yaml(list(), f)`, each break it. The second is worth
  noting — that mutant still passes a “the file is not empty” assertion,
  so without the render guard the failing implementation would have
  looked correct.
- The `_metadata.yml` coverage in `test-aggregate_metadata_yml.R` was
  split in two rather than repointed
  ([\#272](https://github.com/NIFU-NO/saros.base/issues/272)). One test
  keeps the reader’s tolerance of a genuinely zero-byte file, now on a
  hand-built fixture, because projects generated before this fix still
  contain them and that tolerance is all that stands between such a
  project and an abort. The other asserts the writer/reader agreement
  against the package’s own writers, with a positive control that the
  intermediate file exists and is non-empty. Splitting them avoids the
  failure mode where fixing a writer quietly hollows out the test that
  was covering the reader.
- `tests/testthat/test-aggregate_metadata_yml.R` and
  `tests/testthat/test-chapter_parameters_chunk.R`
  ([\#270](https://github.com/NIFU-NO/saros.base/issues/270)). Every
  assertion in both was watched failing first, and the ones that matter
  were then verified by mutation rather than trusted: dropping
  `_quarto.yaml` from the project-root markers, dropping
  `_metadata.yaml`, merging deepest-first, removing the
  [`exists()`](https://rdrr.io/r/base/exists.html) guard, gating the
  parameters chunk on `chapter_setup_packages`, and emitting it after
  the templates instead of before — each killed exactly one test and no
  others. The three behavioural claims made against the previous
  implementation were checked against that implementation itself, run
  verbatim over the same fixtures, rather than against a synthetic
  stand-in: it loses the project-level file across a gap, aborts on the
  package’s own empty `_metadata.yml`, and merges a `_metadata.yml` from
  above the project root. The chunk tests run the emitted code rather
  than matching its text, so `save` defaulting to `TRUE`, a
  `save: false` in the chain beating that default, and a pre-existing
  `parameters` surviving untouched are all asserted on the resulting
  object.
- A guard that `parameters` is assigned above the first template that
  reads it, in a generated chapter
  ([\#270](https://github.com/NIFU-NO/saros.base/issues/270)).
  [\#270](https://github.com/NIFU-NO/saros.base/issues/270) predicted
  the `parameters` entry in `test-generated_code_parses.R`’s allowlist
  could be deleted once the package supplied the object itself. It
  cannot: that check asks whether *a template* assigns what *that
  template* subscripts, and the assignment lives in the chapter, above
  every template in the file. The entry stays with a corrected
  justification — the same one the `data_` names already carry — and the
  ordering property it cannot express is pinned end-to-end instead.
- Two broader guards in `tests/testthat/test-generated_code_parses.R`,
  alongside the narrow one added in
  [\#267](https://github.com/NIFU-NO/saros.base/issues/267) rather than
  replacing it
  ([\#269](https://github.com/NIFU-NO/saros.base/issues/269)). That
  check stays because it is not subsumed: it looks for a variable used
  as a bare value, as `link` is in `paste0(c(nrange, link), ...)`, where
  the new check below looks for subscripted variables. The first rejects
  any template that uses a bare `data`, walking the parsed chunk for
  `data` as a *value* — argument names come free, since in `f(data = x)`
  the string `"data"` is a name of the call rather than an element of
  it, and `$`/`@`/`::` right-hand sides are skipped so that
  `make_link(data = plot$data)` is not misread as a bare `data`. The
  second is the variable-agnostic form of
  [\#267](https://github.com/NIFU-NO/saros.base/issues/267)’s
  used-but-never-assigned check, which was hard-coded to `link` and
  `link_plot` — the reason it did not see `tbls`. It now flags any
  subscripted variable a template never assigns. Both were written
  before the fix and both reported exactly the defects above and nothing
  else, after two false positives in the checks themselves were removed.
- `parameters` and `params` are on an explicit allowlist in that second
  check, because they are legitimately supplied from outside the
  template: `params` by Quarto from each file’s YAML, `parameters` by an
  external formatting file sourced into every generated qmd, which
  aggregates the `_metadata.yml` inheritance chain. Two independent
  reviews have now misread `parameters$save` as an undefined symbol, so
  the allowlist carries the explanation and an anti-vacuity test asserts
  `parameters` really does appear in the templates — otherwise the
  allowlist would be inert and its coverage untested. See
  [\#270](https://github.com/NIFU-NO/saros.base/issues/270), which
  proposes moving that aggregation into this package; the allowlist
  entry for `parameters` goes when it does.
- The render tests now cover variant 5 as well as variant 1
  ([\#269](https://github.com/NIFU-NO/saros.base/issues/269)). Variant 5
  could not render before this fix, so the test is new coverage rather
  than a gap being filled. Variants 2, 3 and 4 remain out of reach: they
  are the mesos variants and need a fixture supplying both `params` and
  `parameters`
  ([\#270](https://github.com/NIFU-NO/saros.base/issues/270)). Verified
  by reverting `R/zzz.R` to its previous state, against which the new
  test fails on all three of its assertions.
- Added `tests/testthat/test-generated_code_parses.R`, which parses
  every R chunk of a chapter generated from each of the five default
  variants ([\#266](https://github.com/NIFU-NO/saros.base/issues/266)).
  This is the cheap half of the guard
  [\#263](https://github.com/NIFU-NO/saros.base/issues/263) was missing:
  it needs no Quarto, no `saros` and no `gt`, and covers all five
  variants in seconds, where the render tests are slow enough that their
  fixture reaches only variant 1. It descends into
  `knitr::knit_child(text = c(...))` rather than stopping at the parent
  chunk, which is essential rather than thorough — the parse error it
  was written for lives inside child text, so a guard that stopped at
  the parent would have reported all-clear on exactly the case that
  motivated it. The child’s string literals are read off the parse tree
  rather than evaluated, so nothing in a template is executed. Two
  anti-vacuity controls sit alongside: one asserting chunks were found
  at all, one asserting child text was found, since every other
  assertion in the file would pass trivially on an empty set.
- A companion static check that no template references `link` or
  `link_plot` without assigning it
  ([\#266](https://github.com/NIFU-NO/saros.base/issues/266)).
  Deliberately static rather than a render test, and not for speed:
  **variants 2, 3 and 4 are the mesos variants**, carrying 14 to 19
  `params$` references each, 7 to 9 of them `params$mesos_var`, so they
  cannot render standalone without a mesos fixture — and variant 3 is
  precisely where the unassigned `link` lived. A render test would not
  have covered it at any price. Verified by mutation, by removing the
  four restored assignments and confirming the check names variant 3
  rows 3 and 4.
- Added `tests/testthat/test-generated_qmd_renders.R`, which actually
  renders a generated chapter with Quarto
  ([\#119](https://github.com/NIFU-NO/saros.base/issues/119)). **Nothing
  in this package had ever done so.** The suite’s only `quarto_render()`
  call, in `test-draft_report.R`, was guarded by `if (FALSE && ...)` —
  dead from commit `72d9487`, the first commit, in July 2024.
  [\#119](https://github.com/NIFU-NO/saros.base/issues/119) was filed
  four months into that gap and stayed unreproduced for the twenty-one
  months after it. The dead block is removed and replaced by tests that
  run: a chapter generated with **no** start section must render, and
  the rendered HTML must contain the section heading and a figure div,
  the latter as a positive control so that templates silently emitting
  nothing cannot pass. The file is necessarily heavy — it shells out to
  Quarto, which executes R calling `saros` and `gt` — so it guards on
  `skip_on_cran()` plus `skip_if_not_installed()` for `quarto`, `saros`
  and `gt`, and on the Quarto CLI being present. Contributing nothing on
  CRAN is the intent rather than a defect.
- Added `tests/testthat/test-documented_defaults.R`, which reads the
  `*default:*` value out of every documented argument and compares it
  against [`formals()`](https://rdrr.io/r/base/formals.html)
  ([\#251](https://github.com/NIFU-NO/saros.base/issues/251)). Verified
  to report exactly the 24 corrections listed above, and nothing else,
  when run against the pre-fix sources. The comparison is made on R code
  rather than on text — both sides are parsed and re-deparsed — so
  `c("a" = 1)` and `c(a = 1)` count as equal. It takes the value from
  the parsed `Rd` node rather than from the raw `.Rd` bytes, so it
  compares what `?topic` actually displays, which is what makes it catch
  the stray-backslash class above. Two things are deliberately outside
  it: a block stating `*default:* see Usage` in prose rather than as a
  value states nothing to compare and is skipped, which is how
  `ignore_heading_for_group` stays as it is; and the `arg_match()`
  exemption applies only to arguments genuinely handed to
  [`rlang::arg_match()`](https://rlang.r-lib.org/reference/arg_match.html)/[`match.arg()`](https://rdrr.io/r/base/match.arg.html),
  discovered by deparsing the package’s own function bodies rather than
  listed in the test, so it cannot quietly widen to any argument that
  merely happens to default to a character vector — `organize_by` and
  `ignore_heading_for_group` are such arguments, and a second test pins
  that they do not qualify. `qmd_engine` reaches `arg_match()` under the
  name `engine`, so it is mapped across explicitly, and the mapping is
  written so the exemption lapses if `gen_qmd_structure()` ever stops
  calling `arg_match()`. The test reads the installed help and the
  installed function bodies when package sources are absent, so unlike
  the other source-scanning tests in this suite it runs under
  `R CMD check` rather than skipping there — which is where CI would
  otherwise have missed it — and it asserts a floor on how many
  arguments it matched, so a future roxygen2 that renders `*default:*`
  differently fails the test rather than silently disarming it. This
  supersedes the narrower `log_file` check added in
  [\#245](https://github.com/NIFU-NO/saros.base/issues/245), which is
  kept because it reads the roxygen in `R/` rather than the generated
  `man/`.
- Added snapshot tests of the `.qmd` text
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  writes (`tests/testthat/test-qmd_snapshots.R`). Nothing previously
  asserted anything about the generated content — the existing test
  checks file counts and file *sizes* — which is why
  [\#207](https://github.com/NIFU-NO/saros.base/issues/207),
  [\#208](https://github.com/NIFU-NO/saros.base/issues/208)/#184 and
  [\#216](https://github.com/NIFU-NO/saros.base/issues/216) all shipped.
  Each of those was re-introduced and confirmed to fail the new tests.
  Only possible now that
  [\#213](https://github.com/NIFU-NO/saros.base/issues/213) made the
  output deterministic; `test-anchor_determinism.R` pins that property
  separately.

### Code quality improvements

- The roxygen2 pin moved from 7.3.3 to 8.0.0, in `DESCRIPTION` and in
  the `roxygen-drift` workflow, which must agree or the job aborts
  before it checks anything. **No generated documentation changed**:
  [`roxygen2::roxygenise()`](https://roxygen2.r-lib.org/reference/roxygenize.html)
  under 8.0.0 reproduces the checked-in `man/` and `NAMESPACE` byte for
  byte, so the entire upgrade is the pin plus a field rename — 8.0.0
  records its version as `Config/roxygen2/version` where 7.x used
  `RoxygenNote`, and appends it at the end of the file rather than
  writing it in place. The workflow needed nothing beyond the pin,
  because it already read whichever of the two fields is present and
  already excluded `DESCRIPTION` from its diff. The pin remains
  deliberately not `latest`: 8.1.0 reflows multiple `importFrom()`
  entries from one package into a multi-line call, so it would disagree
  with the checked-in `NAMESPACE` without either version being wrong,
  which is the reason the job pins at all
  ([\#219](https://github.com/NIFU-NO/saros.base/issues/219)). This
  retires the last of the recurring working-tree artifacts
  [\#257](https://github.com/NIFU-NO/saros.base/issues/257) addressed —
  with a local roxygen2 newer than the pin, every `devtools::document()`
  rewrote `DESCRIPTION` as a side effect of documenting something else,
  and the rewrite had to be reverted by hand before staging or it rode
  along in an unrelated commit.
- Moved `tibble` from `Suggests` to `Imports`
  ([\#215](https://github.com/NIFU-NO/saros.base/issues/215)).
  `.onLoad()` builds the default chunk templates with
  [`tibble::add_row()`](https://tibble.tidyverse.org/reference/add_row.html),
  and R-exts requires a package to declare what its own code uses
  directly. This corrects the declaration; it does not change observable
  behaviour. `tibble` is a hard dependency of `dplyr`, `tidyr` and
  `forcats` — all already in `Imports` — so it has always been installed
  alongside saros.base, and no installation could have lacked it.
- CI now fails when `man/` or `NAMESPACE` differ from what
  [`roxygen2::roxygenise()`](https://roxygen2.r-lib.org/reference/roxygenize.html)
  produces from the roxygen comments in `R/`
  ([\#219](https://github.com/NIFU-NO/saros.base/issues/219)). This is
  the drift that hid
  [`delete_freeze()`](https://nifu-no.github.io/saros.base/dev/reference/delete_freeze.md):
  `R CMD check` accepts a package whose `NAMESPACE` is missing an export
  — it is simply a package without that function — and pkgdown indexes
  `.Rd` topics rather than exports, so neither caught it.
- `.saros.env` is now an actual environment
  ([\#218](https://github.com/NIFU-NO/saros.base/issues/218)). A
  package-level `.saros.env <- NULL` made `exists(".saros.env")` inside
  `.onLoad()` always true, so the
  [`new.env()`](https://rdrr.io/r/base/environment.html) branch never
  ran; the first `$<-` coerced `NULL` to a list, and each of the ~50
  subsequent assignments copied the whole accumulating list — including
  the large chunk-template tables — instead of mutating in place. The
  superassignments (`<<-`) are no longer needed and have been replaced
  with ordinary `$<-`.
- Removed the empty file `R/utils_qmd.R`
  ([\#220](https://github.com/NIFU-NO/saros.base/issues/220)), a
  leftover of the refactor that moved the QMD helpers into
  `R/qmd_utils.R`.
- Removed the unused and broken `create_text_collapse()`
  ([\#217](https://github.com/NIFU-NO/saros.base/issues/217)). It read
  `formals(draft_report)$translations`, but
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  has no `translations` argument, so the last separator resolved to
  `NULL` and `c("a", "b", "c")` collapsed to `"a, bc"` rather than
  erroring. A new test asserts that every `formals(fn)$name` reference
  in `R/` names a real argument.
- Improved code formatting and readability in `.onLoad()` function for
  better maintainability.
- Updated template references in `default_chunk_templates_4`, adding
  `save = parameters$save`. **The other half of this change was a
  regression and is corrected below.** Switching
  `data_{.chapter_foldername}` to a bare `data` was described here as
  consistency; it is not. A generated chapter binds `data_<chapter>` and
  never binds `data`, so a bare `data` resolves to
  [`utils::data`](https://rdrr.io/r/utils/data.html) — the function —
  and the chunk dies with `` `x` must be a vector, not a function. ``
  Nine sites across variants 4 and 5 are affected; tracked in
  [\#269](https://github.com/NIFU-NO/saros.base/issues/269) and not
  fixed here. The `save = parameters$save` half is correct and stays:
  `parameters` is supplied by an external formatting file sourced into
  every generated qmd, which is how one location controls settings
  across all of them — Quarto’s `params` cannot, since it resolves to
  each file’s own YAML.
- Better structured code blocks with consistent indentation and spacing.

## saros.base 1.2.1

### Bug fixes

- Fixed bug in
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  where an incorrect assignment to `files_to_process` was causing the
  search and replace functionality to fail.

## saros.base 1.2.0

CRAN release: 2025-11-12

### New features

- Added file logging for excluded/ignored variables via `log_file`
  parameter in
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md).
  All removal functions now log which variables/entries are excluded and
  why (all NA, low n, non-significant, no overlap, type mismatch).
- Added
  [`detect_malformed_quarto_project()`](https://nifu-no.github.io/saros.base/dev/reference/detect_malformed_quarto_project.md):
  exported function to diagnose malformed Quarto website projects
  (missing index.qmd, missing title in .qmd files, extensible for future
  checks).
- New function
  [`check_variable_labels()`](https://nifu-no.github.io/saros.base/dev/reference/check_variable_labels.md)
  to validate variable labels for saros compatibility.
- New function `sanitize_chr_vec` for ensuring that character vectors
  are clean:
  - Normalized Unicode strings to NFC form.
  - Removed non-printable characters.
  - Replaced common encoding artifacts (e.g., `â€™` to `'`).
- Added chunk template variant 4 (`get_chunk_template_defaults(4)`) for
  mesos reports using the new saros package functions
  `crowd_plots_as_tabset()` and `txt_from_cat_mesos_plots()`. This
  provides a more streamlined approach for generating mesos-specific
  plots and tables.

### Performance improvements

- Vectorized password lookup in `refer_main_password_file()` for better
  performance.

### Bug fixes

- Fixed critical sorting bug in
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  where output was incorrectly sorted by variable labels instead of
  variable positions when using default arguments. The fix includes:
  - Corrected `arrange_expr_producer()` to properly name arrange
    expressions with column names instead of logical values.
  - Added ungrouping before sorting in `arrange_arrangers_and_groups()`
    to prevent grouped data from interfering with global sort order.
  - Made chapter reordering stable to preserve within-chapter sorting.
- Fixed regex bugs in
  [`check_variable_labels()`](https://nifu-no.github.io/saros.base/dev/reference/check_variable_labels.md).
- Fixed tidyselect warnings in `look_for_extended()`.
- Improved robustness of
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md).
- Added validation checks for email and username columns in
  [`create_email_credentials()`](https://nifu-no.github.io/saros.base/dev/reference/create_email_credentials.md).

### Code quality improvements

- Refactored long functions by extracting helper functions:
  - `validate_refine_chapter_overview_args()`
  - `validate_draft_report_args()`
  - `create_mesos_stubs_from_main_files()`
  - [`gen_qmd_file()`](https://nifu-no.github.io/saros.base/dev/reference/gen_qmd_file.md)
  - `create_includes_content_path_df()`
  - `validate_chapter_structure()`
  - `look_for_extended()`
  - `process_yaml()`
- Removed broken and unused `create_heading()` function.
- Removed commented-out and unused code.
- Refactored `convert_mesos_groups_to_df` and its helper functions to
  ensure consistent handling of `mesos_groups`.
- Added a `clean_group_data` internal helper function to:
  - Drop unused levels for factors.
  - Remove `NA` and blank strings.

### Testing

- Added 169 comprehensive tests across multiple modules (from 331 to
  500+ tests).
- Added 16 tests for
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md).
- Added comprehensive sorting tests in `test-arrange2.R` to verify
  position-based sorting with intentionally mismatched variable names,
  labels, and positions.
- Added 27 tests for logging functionality.
- Added tests for setup_mesos helper functions, utility functions,
  access restriction setup, and directory structure helpers.

### Documentation

- Added
  [`check_variable_labels()`](https://nifu-no.github.io/saros.base/dev/reference/check_variable_labels.md)
  to pkgdown reference.
- Added Copilot instructions for testing and git workflows.

## saros.base 1.1.0

CRAN release: 2025-06-01

- [`create_directory_structure()`](https://nifu-no.github.io/saros.base/dev/reference/create_directory_structure.md)
  example does not create files and folders on disk to save time.
- Templates for mesos output now include newlines between target and
  others. Thanks to Jon Furuholt for the suggestion.
- [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  now has argument `write_qmd` to toggle the creation of qmd-files.
- Attempted fix of internal arrange2 sorting function. Very hard to get
  right.

## saros.base 1.0.0

CRAN release: 2025-01-10

### Major changes

- Total revision of the entire architecture for maximum flexibility,
  stability and performance.
- Uses glue templates for creating chunks, see
  `refine_chapter_structure()`.
- [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
- Breaking changes for mesos setup, now uses
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  as well for creating stub files referring to a smaller set of main
  files created by
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md).
- Countless bugfixes.

### Minor changes

- Helper function
  [`remove_entry_from_sidebar()`](https://nifu-no.github.io/saros.base/dev/reference/remove_entry_from_sidebar.md)
  for post-processing HTML-files
- Many more validations of arguments and better error messages.

## saros.base 0.2.2

- Added vignettes.

## saros.base 0.2.1

CRAN release: 2024-09-18

- CRAN release.
