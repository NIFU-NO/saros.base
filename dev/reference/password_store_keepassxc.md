# Encrypted stores for the passwords of a restricted site

[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
and
[`create_email_credentials()`](https://nifu-no.github.io/saros.base/dev/reference/create_email_credentials.md)
read the usernames and passwords of a site from an encrypted store, and
[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
adds new users to it. These functions say which store, and where.
Nothing is read when the store is made: the store is opened when one of
the functions needs it, once per call.

## Usage

``` r
password_store_keepassxc(path, key_file = NULL, group = NULL, cli = NULL)

password_store_keyring(service = "saros.base", keyring = NULL, backend = NULL)
```

## Arguments

- path:

  String. Path to the KeePass database (`.kdbx`).

- key_file:

  String, or `NULL` (default). Path to the key file of the database, for
  a database that has one.

- group:

  String, or `NULL` (default). The group of the database that holds the
  users, such as `"saros"` or `"Sites/2026"`. `NULL` means the top of
  the database.

- cli:

  String, or `NULL` (default). Path to `keepassxc-cli`. `NULL` looks for
  it on the `PATH` and where KeePassXC installs it on Windows and macOS.

- service:

  String. The service of the keys, which keeps the users of a site apart
  from other keys. Defaults to `"saros.base"`; use one service per site
  to keep several sites apart.

- keyring:

  String, or `NULL` (default). The named keyring that holds the keys.
  `NULL` means the default keyring of the backend.

- backend:

  A keyring backend, such as `keyring::backend_file$new()`, or `NULL`
  (default), which means
  [`keyring::default_backend()`](https://keyring.r-lib.org/reference/backends.html).

## Value

A password store, to pass as `password_store`.

## KeePassXC

`password_store_keepassxc()` keeps the passwords in a KeePass database
(`.kdbx`), which KeePass and KeePassXC can open, so that the passwords
can be looked up there too. The database is read and written with
`keepassxc-cli`, the command-line tool that comes with KeePassXC
(<https://keepassxc.org>), and the processx package. The password of the
database is asked for once per call, and is passed to `keepassxc-cli`
through a pipe, not through a file.

Each user is an entry whose username is the username of the site and
whose password is the password of the site. Only the entries directly in
`group` count, so the database can hold other entries elsewhere, and
entries in the recycle bin are left out. A new user is added to `group`
as an entry with the username as its title. Create the database, and the
group, in KeePassXC first.

## keyring

`password_store_keyring()` keeps the passwords with the keyring package:
in the credential store of the operating system (Windows Credential
Manager, macOS Keychain, Secret Service on Linux), or in an encrypted
file of the keyring package. Each user is a key of `service`. The
credential store of the operating system belongs to one user on one
computer; to share the passwords with others, use the file backend of
keyring, or KeePassXC. The environment-variable backend of keyring
cannot list its keys, and so cannot be used.

## See also

[`copy_passwords_to_store()`](https://nifu-no.github.io/saros.base/dev/reference/copy_passwords_to_store.md)
to copy the users of a plain-text password file into a store.

## Examples

``` r
if (FALSE) { # \dontrun{
store <- password_store_keepassxc("site_users.kdbx", group = "saros")
setup_access_restrictions(
  local_basepath = "_site",
  password_store = store,
  password_input = "12",
  type = "netlify"
)

store <- password_store_keyring(service = "saros.base: my site")
} # }
```
