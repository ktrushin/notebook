# Apt
## GPG keys for Apt repositories
Add the GPG public key of a third-party repository, using Wine as an example:
```shell
$ wget -O - https://dl.winehq.org/wine-builds/winehq.key | \
  gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/winehq.gpg
```
Note that the key should be:
1. dearmored if required
2. placed in a file with the `.gpg` extension

Another popular place for storing repository keys is
`/usr/share/keyrings/`, e.g.
```shell
$ wget -O- https://apt.releases.hashicorp.com/gpg | \
    sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
```

## Installing debug symbols and source code
Enable debug symbol packages:
```fish
$ sudo apt-get update && sudo apt-get install -y ubuntu-dbgsym-keyring
$ # note the `ddebs.ubuntu.com` domain below, rather than `archive.ubuntu.com`
$ # or `security.ubuntu.com`, which serve binary and source packages
$ cat /etc/apt/sources.list.d/ddebs.sources
Types: deb
URIs: http://ddebs.ubuntu.com/
Suites: resolute resolute-updates resolute-proposed
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-dbgsym-keyring.gpg
$
$ sudo apt-get update
```
At the time of writing, the most recent versions of the binary and dbgsym
packages don't match: the `jq` binary package has version `1.8.1-4ubuntu2.2`
while the `jq-dbgsym` package has version `1.8.1-4ubuntu2` (note the missing
`.2` at the end).
The same issue applies to `libjq1` and `libjq1-dbgsym`:
```
$ apt-cache policy jq jq-dbgsym libjq1 libjq1-dbgsym libjq-dev
jq:
  Installed: (none)
  Candidate: 1.8.1-4ubuntu2.2
  Version table:
     1.8.1-4ubuntu2.2 500
        500 http://archive.ubuntu.com/ubuntu resolute-updates/main amd64 Packages
        500 http://security.ubuntu.com/ubuntu resolute-security/main amd64 Packages
     1.8.1-4ubuntu1 500
        500 http://archive.ubuntu.com/ubuntu resolute/main amd64 Packages
jq-dbgsym:
  Installed: (none)
  Candidate: 1.8.1-4ubuntu2
  Version table:
     1.8.1-4ubuntu2 500
        500 http://ddebs.ubuntu.com resolute-updates/main amd64 Packages
     1.8.1-4ubuntu1 500
        500 http://ddebs.ubuntu.com resolute/main amd64 Packages
libjq1:
  Installed: (none)
  Candidate: 1.8.1-4ubuntu2.2
  Version table:
     1.8.1-4ubuntu2.2 500
        500 http://archive.ubuntu.com/ubuntu resolute-updates/main amd64 Packages
        500 http://security.ubuntu.com/ubuntu resolute-security/main amd64 Packages
     1.8.1-4ubuntu1 500
        500 http://archive.ubuntu.com/ubuntu resolute/main amd64 Packages
libjq1-dbgsym:
  Installed: (none)
  Candidate: 1.8.1-4ubuntu2
  Version table:
     1.8.1-4ubuntu2 500
        500 http://ddebs.ubuntu.com resolute-updates/main amd64 Packages
     1.8.1-4ubuntu1 500
        500 http://ddebs.ubuntu.com resolute/main amd64 Packages
libjq-dev:
  Installed: (none)
  Candidate: 1.8.1-4ubuntu2.2
  Version table:
     1.8.1-4ubuntu2.2 500
        500 http://archive.ubuntu.com/ubuntu resolute-updates/main amd64 Packages
        500 http://security.ubuntu.com/ubuntu resolute-security/main amd64 Packages
     1.8.1-4ubuntu1 500
        500 http://archive.ubuntu.com/ubuntu resolute/main amd64 Packages
```
So install the common version `1.8.1-4ubuntu1` of all packages:
```fish
$ sudo apt-get install -y --allow-downgrades \
  jq=1.8.1-4ubuntu1 jq-dbgsym=1.8.1-4ubuntu1 \
  libjq1=1.8.1-4ubuntu1 libjq1-dbgsym=1.8.1-4ubuntu1 \
  libjq-dev=1.8.1-4ubuntu1
```
Enable source packages:
```fish
$ # note `deb-src`, which enables source packages
$ cat /etc/apt/sources.list.d/ubuntu.sources
Types: deb deb-src
URIs: http://archive.ubuntu.com/ubuntu
Suites: resolute resolute-updates resolute-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb deb-src
URIs: http://security.ubuntu.com/ubuntu/
Suites: resolute-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
```
Install the tools for working with source packages:
```fish
$ sudo apt-get install -y debhelper devscripts fakeroot dput
```
List the available source packages for `jq`:
```fish
$ apt-cache showsrc jq
$ # or
$ apt-cache madison jq | grep Sources
        jq | 1.8.1-4ubuntu1 | http://archive.ubuntu.com/ubuntu resolute/main Sources
        jq | 1.8.1-4ubuntu2.2 | http://archive.ubuntu.com/ubuntu resolute-updates/main Sources
        jq | 1.8.1-4ubuntu2.2 | http://security.ubuntu.com/ubuntu resolute-security/main Sources
```
Download the matching version of the `jq` source package:
```fish
$ mkdir -p ~/code/misc/src_pkg
$ pushd ~/code/misc/src_pkg
$ apt-get source jq=1.8.1-4ubuntu1
$ ll
total 1.4M
drwxrwxr-x 14 ktrushin ktrushin 4.0K Dec 26 01:14 jq-1.8.1/
-rw-r--r--  1 ktrushin ktrushin  15K Oct 30  2025 jq_1.8.1-4ubuntu1.debian.tar.xz
-rw-r--r--  1 ktrushin ktrushin 2.2K Oct 30  2025 jq_1.8.1-4ubuntu1.dsc
-rw-r--r--  1 ktrushin ktrushin 1.4M Jul 21  2025 jq_1.8.1.orig.tar.gz
```
Although it's rarely needed, here is how to build and install binary packages
with debug information from the source package:
```fish
$ pushd ~/code/misc/src_pkg/jq-1.8.1/
$ # the next command typically fails due to missing build dependencies
$ DEB_BUILD_OPTIONS="noopt nostrip parallel=16 nocheck" dpkg-buildpackage -b -us -uc
$ # install build dependencies:
$ # the `dpkg-buildpackage` command above shows which packages are missing
$ sudo apt-get install -y build-essential debhelper-compat bison flex \
    libonig-dev python3-markdown valgrind
$ DEB_BUILD_OPTIONS="noopt nostrip parallel=16 nocheck" dpkg-buildpackage -b -us -uc
$ popd
$ ll *.deb
-rw-r--r-- 1 ktrushin ktrushin  80K Dec 26 01:15 jq_1.8.1-4ubuntu1_amd64.deb
-rw-r--r-- 1 ktrushin ktrushin  15K Dec 26 01:15 libjq-dev_1.8.1-4ubuntu1_amd64.deb
-rw-r--r-- 1 ktrushin ktrushin 290K Dec 26 01:15 libjq1_1.8.1-4ubuntu1_amd64.deb
$ sudo apt-get install -y --allow-downgrades \
    ./jq_1.8.1-4ubuntu1_amd64.deb ./libjq1_1.8.1-4ubuntu1_amd64.deb \
    ./libjq-dev_1.8.1-4ubuntu1_amd64.deb
```
