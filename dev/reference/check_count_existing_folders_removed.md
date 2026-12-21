# Stop a call that gives `count_existing_folders`

The argument was taken by
[`create_directory_structure()`](https://nifu-no.github.io/saros.base/dev/reference/create_directory_structure.md)
and
[`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
and never read (GH \#383): the numbering of the folders started at 1
whatever was in `path`.

## Usage

``` r
check_count_existing_folders_removed(given, fn, call = rlang::caller_env())
```

## Arguments

- given:

  Flag. Whether the call gave the argument.

- fn:

  String. The name of the function that was called.

- call:

  The environment of that function, for the error.

## Value

`NULL`, invisibly, when `given` is `FALSE`.
