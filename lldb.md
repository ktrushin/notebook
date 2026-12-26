# LLDB
## Debugging third-party software
See the [apt/apt.md](apt/apt.md#installing-debug-symbols-and-source-code) file
for instructions on installing debug symbols and source code, using the `jq`
package family as an example.

Check that the debug symbol file and the source package exist:
```fish
$ type jq
jq is /usr/bin/jq
$ file /usr/bin/jq
/usr/bin/jq: ELF 64-bit LSB pie executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, BuildID[sha1]=65c2f3b26f6c472cee08764f05ff4a19de195bfe, for GNU/Linux 3.2.0, stripped
$ ll /usr/lib/debug/.build-id/65/c2f3b26f6c472cee08764f05ff4a19de195bfe.debug
-rw-r--r-- 1 root root 36K Oct 29  2025 /usr/lib/debug/.build-id/65/c2f3b26f6c472cee08764f05ff4a19de195bfe.debug
$ ll ~/code/misc/src_pkg/
total 1.4M
drwxrwxr-x 14 ktrushin ktrushin 4.0K Dec 26 01:20 jq-1.8.1/
-rw-r--r--  1 ktrushin ktrushin  15K Oct 30  2025 jq_1.8.1-4ubuntu1.debian.tar.xz
-rw-r--r--  1 ktrushin ktrushin 2.2K Oct 30  2025 jq_1.8.1-4ubuntu1.dsc
-rw-r--r--  1 ktrushin ktrushin 1.4M Jul 21  2025 jq_1.8.1.orig.tar.gz
```

Run `jq -h` under `lldb`. To get the LLDB command prompt right after all shared
libraries have been loaded, set a breakpoint on the `main` function and run the
process:
```
$ lldb -- /usr/bin/jq -h
(lldb) target create "/usr/bin/jq"
Current executable set to '/usr/bin/jq' (x86_64).
(lldb) settings set -- target.run-args  "-h"
(lldb) breakpoint set --name main
Breakpoint 2: where = jq`main at main.c:289:34, address = 0x0000000000002900
(lldb) process launch
Process 96967 launched: '/usr/bin/jq' (x86_64)
Process 96967 stopped
* thread #1, name = 'jq', stop reason = breakpoint 2.1
    frame #0: 0x0000555555556900 jq`main(argc=2, argv=0x00007fffffffe368) at main.c:289:34
(lldb)
```
Note that LLDB has automatically found and loaded the debug symbols for both
the `jq` executable and the `libjq.so.1` shared library by looking up their
build IDs in the `/usr/lib/debug/.build-id/` directory:
```
(lldb) target modules list
[  0] 65C2F3B2-6F6C-472C-EE08-764F05FF4A19-DE195BFE 0x0000555555554000 /usr/bin/jq 
      /usr/lib/debug/.build-id/65/c2f3b26f6c472cee08764f05ff4a19de195bfe.debug
[  1] DCD012F3-42C5-57E5-80B9-C8F6F7DC5EB9-2784861F 0x00007ffff7fc0000 /usr/lib/x86_64-linux-gnu/ld-linux-x86-64.so.2 
      /usr/lib/debug/.build-id/dc/d012f342c557e580b9c8f6f7dc5eb92784861f.debug
[  2] 49EBB775-5B23-5B43-9DB0-2A97FA67062F-D32233DC 0x00007ffff7fbe000 [vdso] (0x00007ffff7fbe000)
[  3] DF006591-9E0D-3AED-A0FD-9123F2B0EB0E-523EDC21 0x00007ffff7ada000 /usr/lib/x86_64-linux-gnu/libm.so.6 
      /usr/lib/debug/.build-id/df/0065919e0d3aeda0fd9123f2b0eb0e523edc21.debug
[  4] 27C863EF-0FB7-ABAC-07C4-0C143762E042-DF6F07BA 0x00007ffff7f48000 /usr/lib/x86_64-linux-gnu/libjq.so.1 
      /usr/lib/debug/.build-id/27/c863ef0fb7abac07c40c143762e042df6f07ba.debug
[  5] C96DE875-D909-1019-5EF4-43D3F35DD3E3-78F42BDD 0x00007ffff7c00000 /usr/lib/x86_64-linux-gnu/libc.so.6 
      /usr/lib/debug/.build-id/c9/6de875d90910195ef443d3f35dd3e378f42bdd.debug
[  6] B35329F0-0D3E-5DA7-F313-A2D2F27EEAF2-6013C5D9 0x00007ffff7ead000 /usr/lib/x86_64-linux-gnu/libonig.so.5 
      /home/ktrushin/.cache/llvm-debuginfod/client/llvmcache-b35329f00d3e5da7f313a2d2f27eeaf26013c5d9-5329f00d3e5da7f313a2d2f27eeaf26013c5d9.debug
```
The symbols for `libonig.so.5`, however, come from a different source: LLDB
downloaded them via debuginfod and cached them in `~/.cache/llvm-debuginfod/`.

Look at the `LineEntry` of the `main` symbol: its source file is
`/usr/src/jq-1.8.1-4ubuntu1/src/main.c`:
```
(lldb) target modules lookup -vn main
1 match found in /usr/bin/jq:
        Address: jq[0x0000000000002900] (jq.PT_LOAD[1]..text + 0)
        Summary: jq`main at main.c:289:34
         Module: file = "/usr/bin/jq", arch = "x86_64"
    CompileUnit: id = {0x00000000}, file = "/usr/src/jq-1.8.1-4ubuntu1/<artificial>", language = "c11"
       Function: id = {0x00000acd}, name = "main", range = [0x0000555555556900-0x0000555555558471)
       FuncType: id = {0x00000acd}, byte-size = 0, decl = main.c:289:5, compiler_type = "int (int, char **)"
         Blocks: id = {0x00000acd}, range = [0x555555556900-0x555555558471)
      LineEntry: [0x0000555555556900-0x0000555555556918): /usr/src/jq-1.8.1-4ubuntu1/src/main.c:289:34
         Symbol: id = {0x000000d6}, range = [0x0000555555556900-0x0000555555558471), name="main"
       Variable: id = {0x00000ae0}, name = "argc", type = "int", valid ranges = <block>, location = [0x0000000000002900, 0x0000000000002920) -> DW_OP_reg5 RDI, decl = main.c:289:14
       Variable: id = {0x00000aed}, name = "argv", type = "char **", valid ranges = <block>, location = [0x0000000000002900, 0x000000000000292b) -> DW_OP_reg4 RSI, decl = main.c:289:26
       Variable: id = {0x00000afa}, name = "jq", type = "jq_state *", valid ranges = <block>, location = DW_OP_fbreg -96, decl = main.c:291:13
       Variable: id = {0x00000b03}, name = "input_state", type = "jq_util_input_state *", valid ranges = <block>, location = DW_OP_fbreg -104, decl = main.c:292:24
       Variable: id = {0x00000b8e}, name = "dumpopts", type = "int", valid ranges = <block>, location = DW_OP_fbreg -108, decl = main.c:337:7
```

The debug info records source paths from the build machine, so map them to the
directory where you unpacked the source package:
```
(lldb) settings set target.source-map /usr/src/jq-1.8.1-4ubuntu1 /home/ktrushin/code/misc/src_pkg/jq-1.8.1
```
Ubuntu builds often use the `-ffile-prefix-map` option, which turns the build
directory into `.`. In that case, the path recorded in the debug info is
relative (e.g. `./src/main.c`), and the map is:
```
(lldb) settings set target.source-map . /home/ktrushin/code/misc/src_pkg/jq-1.8.1
```
Use the exact prefix you saw in `target modules lookup` and an absolute path
for the destination.

Verify that LLDB now finds the source:
```
(lldb) source list -n main
File: /usr/src/jq-1.8.1-4ubuntu1/src/main.c
   284 	 return umain(argc, argv);
   285 	}
   286 	
   287 	int umain(int argc, char* argv[]) {
   288 	#else /*}*/
   289 	int main(int argc, char* argv[]) {
   290 	#endif
   291 	 jq_state *jq = NULL;
   292 	 jq_util_input_state *input_state = NULL;
   293 	 int ret = JQ_OK_NO_OUTPUT;
   294 	 int compiled = 0;
```
