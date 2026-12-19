# Setup files needed for basic password-based access restriction for website

Create a \_headers file for 'Netlify' publishing or a set of .htaccess
and .htpasswd files (FTP) placed in the specific subfolders.

## Usage

``` r
setup_access_restrictions(
  remote_basepath = "/home/",
  local_basepath,
  rel_path_base_to_parent_of_user_restricted_folder = file.path("Reports", "2022",
    "Mesos"),
  warn = TRUE,
  local_main_password_path = ".main_htpasswd_public",
  username_folder_matching_df = NULL,
  universal_usernames = c("admin"),
  log_rounds = 12,
  append_users = TRUE,
  password_input = "prompt",
  type = c("netlify", "apache"),
  create_main_htaccess = FALSE
)
```

## Arguments

- remote_basepath:

  String. Folder where site will be located if using FTP-server. Needed
  for .htaccess-files.

- local_basepath:

  String. Local folder for website, typically "\_site".

- rel_path_base_to_parent_of_user_restricted_folder:

  String, relative path from basepath to the folder where the restricted
  folders are located. (E.g. the "mesos"-folder)

- warn:

  Flag. Whether to provide warning or error if paths do not exist.

- local_main_password_path:

  String. Path to main file containing all usernames and passwords
  formatted with a colon between username and password. The first line
  is the header `username:password`. Each line is split at its first
  colon, so a password can hold any character, a colon included. Empty
  lines and lines that start with `#` are skipped. A user with an empty
  password stops the function.

- username_folder_matching_df:

  Data frame. If NULL (default), will use folder names as usernames.
  Otherwise, a data frame with two columns: "folder" and "username",
  where "username" is a user who gets that folder. "folder" is the path
  of the folder from `local_basepath`, such as
  `"Reports/2022/Mesos/unit_a"`, or the name of the folder alone, such
  as `"unit_a"`. A name alone must fit only one of the restricted
  folders: where several parents have a folder of that name, the
  function stops, and the path tells them apart. A folder can have
  several rows, one for each user, and a user can have several folders.
  A missing or empty value stops the function.

- universal_usernames:

  Character vector. Usernames in local_main_htpasswd_path who have
  access to every restricted folder. A restricted folder that would have
  no user at all stops the function.

- log_rounds:

  Integer, number of rounds in the bcrypt algorithm. The higher the more
  time consuming and harder to brute-force.

- append_users:

  Boolean, if TRUE (default) will create new users and add them to
  local_main_password_path. See also password_input.

- password_input:

  String, either "prompt" which asks the user for input. Alternatively,
  a number stored as string for a generated random password of said
  length: "8", "10", "12", "16". Generated passwords come from the
  operating system's cryptographic random number generator, so they do
  not depend on [`set.seed()`](https://rdrr.io/r/base/Random.html) and
  differ on every run.

- type:

  Character vector. "netlify" will create \_headers file used for
  Netlify. "apache" will create .htaccess and .htpasswd files used for
  general FTP-servers.

- create_main_htaccess:

  Logical. If TRUE, creates a main .htaccess file in local_basepath with
  security headers (HSTS, X-Content-Type-Options, X-Frame-Options,
  etc.). Only applicable when type includes "apache". Default is FALSE.

## Value

String, the path to the newly created \_headers-file or .htaccess files.

## Details

The pages in the restricted folders are also taken out of the site
search, `search.json` in `local_basepath`, with a warning that says how
many.
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
and
[`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
leave the pages of the mesos groups out of the search from the start.
This takes the jsonlite package. Without it, the function warns when the
search lists such pages, and leaves the file as it is.
