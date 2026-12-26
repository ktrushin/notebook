# dpkg

List the files in a `.deb` file or an installed package:
```shell
$ dpkg -c <package_name>.deb
$ dpkg -L <package_name>
```

Find which installed package provides a file:
```shell
$ dpkg -S /path/to/file
```

Show information about a `.deb` file:
```shell
$ dpkg --info <package_name>.deb
```

List installed packages whose names contain `foo`:
```shell
$ dpkg -l '*foo*' | grep '^ii'
```

To build binary packages with debug information from a source package and
install them, see
[Installing debug symbols and source code](apt/apt.md#installing-debug-symbols-and-source-code)
in `apt/apt.md`, which uses `jq` as an example.
