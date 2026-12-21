# Setup files needed for basic password-based access restriction for website

Create a \_headers file for 'Netlify' publishing, a set of .htaccess and
.htpasswd files (FTP) placed in the specific subfolders, a configuration
and password files for 'nginx', or a web.config in each restricted
folder for 'IIS'.

## Usage

``` r
setup_access_restrictions(
  remote_basepath = "/home/",
  local_basepath,
  rel_path_base_to_parent_of_user_restricted_folder = file.path("Reports", "2022",
    "Mesos"),
  warn = NULL,
  password_store,
  username_folder_matching_df = NULL,
  universal_usernames = c("admin"),
  log_rounds = 12,
  append_users = TRUE,
  password_input = "prompt",
  type,
  create_main_htaccess = FALSE,
  nginx_dir = NULL,
  nginx_server_dir = "/etc/nginx/saros",
  local_main_password_path = NULL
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

  Removed in saros.base 2.x. It never had an effect: a folder in
  `rel_path_base_to_parent_of_user_restricted_folder` that does not
  exist stops the function. A call that gives it stops, and says so.

- password_store:

  The encrypted store that holds the usernames and passwords, made with
  [`password_store_keepassxc()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
  or
  [`password_store_keyring()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md).
  It is read once per call, when the first password is needed, and new
  users are added to it (see `append_users`). A user with an empty
  password stops the function.
  [`copy_passwords_to_store()`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md)
  copies the users of a plain-text password file into a store. Not used
  with `type = "iis"`, where giving one stops the function.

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
  A missing or empty value stops the function. A row that fits none of
  the restricted folders is left out, with a warning that lists it. With
  `type = "iis"` the usernames are Windows or Active Directory accounts,
  such as `"DOMAIN\\user"`, and with `NULL` a folder gets only the
  `universal_usernames`: its name is not taken as an account.

- universal_usernames:

  Character vector. Usernames in `password_store` who have access to
  every restricted folder. A restricted folder that would have no user
  at all stops the function. With `type = "iis"` they are Windows or
  Active Directory accounts, and the default `"admin"` is not used: only
  the names that the call gives count.

- log_rounds:

  Integer, number of rounds in the bcrypt algorithm. The higher the more
  time consuming and harder to brute-force. Not used with
  `type = "iis"`.

- append_users:

  Boolean, if TRUE (default) will create new users and add them to
  `password_store`. See also password_input. Not used with
  `type = "iis"`.

- password_input:

  String, either "prompt" which asks the user for input. Alternatively,
  a number stored as string for a generated random password of said
  length: "8", "10", "12", "16". Generated passwords come from the
  operating system's cryptographic random number generator, so they do
  not depend on [`set.seed()`](https://rdrr.io/r/base/Random.html) and
  differ on every run. Not used with `type = "iis"`.

- type:

  String, the server of the site, which has to be given. "netlify" will
  create \_headers file used for Netlify. "apache" will create .htaccess
  and .htpasswd files used for general FTP-servers. "nginx" will create
  `saros_access.conf` and a password file for each restricted folder in
  `nginx_dir`, outside the site (see the section on nginx below). "iis"
  will create a `web.config` in each restricted folder, which lets in
  the Windows or Active Directory accounts of the folder (see the
  section on IIS below). No password is generated or read. A call names
  one of them: a site is served by one server, and the files of another
  would be files of the site like any other. For a site that moves to
  another server, run the function again with that type, and delete the
  files of the old one. Any other value, more than one, or none, stops
  the function before anything is written.

- create_main_htaccess:

  Logical. If TRUE, creates a main .htaccess file in local_basepath with
  security headers (HSTS, X-Content-Type-Options, X-Frame-Options,
  etc.). Only applicable when type is "apache": with another type,
  `TRUE` stops the function before anything is written. Default is
  FALSE.

- nginx_dir:

  String, a local folder for the files of `type = "nginx"`, which it
  needs: `saros_access.conf`, and the password file of each restricted
  folder at its path from `local_basepath`, such as
  `Reports/2022/Mesos/unit_a.htpasswd`. It has to be outside
  `local_basepath`, as everything in the site is published with it.
  Given with another type, it stops the function.

- nginx_server_dir:

  String, the folder on the server where the files of `nginx_dir` are
  put. `saros_access.conf` reads the password files from there. Only
  used with `type = "nginx"`.

- local_main_password_path:

  Removed in saros.base 2.x, which no longer reads the passwords from a
  plain-text file. A call that gives it stops, and says how to copy the
  users of the file into a `password_store` and how to install the 1.x
  line instead.

## Value

Invisibly, a character vector with the paths of the files written for
`type`: `_headers` for `"netlify"`; the `.htaccess` and `.htpasswd` of
each restricted folder for `"apache"`, and the main `.htaccess` with
`create_main_htaccess = TRUE`; the password file of each restricted
folder and `saros_access.conf`, in `nginx_dir`, for `"nginx"`; the
`web.config` of each restricted folder for `"iis"`.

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

## nginx

nginx reads no file in the site, so `type = "nginx"` writes its files to
`nginx_dir`, and the administrator of the server sets them up:

1.  Copy the files of `nginx_dir` to `nginx_server_dir` on the server,
    such as `/etc/nginx/saros`, outside the root of the site and
    readable by nginx.

2.  Include the configuration in the `server` block of the site, with
    the line `include /etc/nginx/saros/saros_access.conf;`.

3.  Check the configuration with `nginx -t`, and reload nginx.

Each restricted folder gets a `location ^~` block with the path of the
folder from the top of the site, such as
`location ^~ "/Reports/2022/Mesos/unit_a/"`. So the site has to be
served from the top of its server, and the `root` of the site set in the
`server` block, which the blocks take over. The `^~` keeps nginx from
going on to the regular-expression locations of the server, such as one
for images, for an address in a restricted folder. A location of the
server's own that nginx picks before it, an exact one (`location =`) or
a longer prefix within a restricted folder, has to ask for the password
itself. The password files hold bcrypt hashes, which nginx reads with
the `crypt()` of the system; on Linux that reads them. The files are
written with a line feed at the end of each line, as on the server.

## IIS

IIS reads no password file. Its URL Authorization lets in the Windows or
Active Directory accounts that the `web.config` of a folder names, once
the server has checked their password. So `type = "iis"` writes a
`web.config` into each restricted folder, which lets in the accounts of
the folder and no one else, and no password is generated or read. IIS
does not serve a file named `web.config`. The administrator of the
server sets up the site:

1.  Add the role services URL Authorization, and Windows Authentication
    or Basic Authentication, to the Web Server (IIS) role.

2.  Turn on Windows Authentication for the site, or Basic Authentication
    over HTTPS only, as it sends the password as plain text. IIS locks
    these settings at the level of the server, so a `web.config` in the
    site cannot turn them on. Anonymous Authentication can stay on: the
    pages outside the restricted folders stay open, and in a restricted
    folder IIS asks for an account.

3.  Give the accounts read access to the files of the site in Windows.
    IIS reads a file as the account that logged on, so an account that
    the `web.config` lets in, but that cannot read the file, is still
    refused.

A `web.config` that saros.base wrote is written again on the next run. A
restricted folder that holds a `web.config` of the site's own stops the
function before anything is written, as that file may hold other
settings for the folder.
