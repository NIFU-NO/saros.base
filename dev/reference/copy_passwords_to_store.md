# Copy the users of a plain-text password file into a password store

saros.base 1.x kept the usernames and passwords of a site in a
plain-text file, one `username:password` per line. Since 2.x,
[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
and
[`create_email_credentials()`](https://nifu-no.github.io/saros.base/dev/reference/create_email_credentials.md)
read them from an encrypted store instead. This copies the users of such
a file into a store, once, so that the site keeps its passwords.

## Usage

``` r
copy_passwords_to_store(file, password_store)
```

## Arguments

- file:

  String. Path to the plain-text password file.

- password_store:

  The store to copy the users into, made with
  [`password_store_keepassxc()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
  or
  [`password_store_keyring()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md).

## Value

The usernames that were copied, invisibly.

## Details

The file is read as 1.x read it: the first line is the header
`username:password`, each line is split at its first colon, so that a
password can hold any character, and empty lines and lines that start
with `#` are skipped. A user with an empty password, or a user on more
than one line, stops the function before anything is copied.

A user who is in the store already is not copied: the store keeps the
password it has, and a warning names the users, and says which of them
have another password in the file.

The file is left as it is. Delete it once you have checked that the
store holds every user, and remove it from any backups and shared
folders: as long as it exists, anyone who can read it can open every
restricted page.

## See also

[`password_store_keepassxc()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
for the stores.

## Examples

``` r
if (FALSE) { # \dontrun{
store <- password_store_keepassxc("site_users.kdbx", group = "saros")
copy_passwords_to_store(".main_htpasswd_public", password_store = store)

# Then, in place of local_main_password_path:
setup_access_restrictions(
  local_basepath = "_site",
  password_store = store,
  type = "apache"
)
} # }
```
