# Alpine Linux

Alpine Linux is one of most lightweight Linux available to this days thanks to:
- MUSL Runtime library (instead of glibc)
  - for example - Alpine `/lib/ld-musl-x86_64.so.1` (linker and libc are same files) is just around 635KB long
  - openSUSE LEAP 15.6 glibc `/lib64/libc.so.6` is around 2.4MB big (not counting locales that are memory mapped)
- using OpenRC init system (no systemd)
- basic system commands are provided by BusyBox

Homepage: 
- https://www.alpinelinux.org/

This document is very early draft...

# Shell Edit keys

Shell (`/bin/sh`) is normally provided by BusyBox single binary, so some
Bash hot keys do not work (for example ESC-`.` to repeat last argument from previous
command).

You can see real list of editing keys in:
- `aports/main/busybox/src/busybox-1.36.1/libbb/lineedit.c`

There are actually 2 possible shells in BusyBox:
1. `ash`
2. `hush`

One can find used shell with:
```shell
set | grep _VERSION
BB_ASH_VERSION='1.36.1'
```
(BB is common shortcut for "busybox"). So it is basically `ash` based shell.

Keys known to work (unless you turn on VI mode!):
- Ctrl-R - backward search
- Ctrl-A - (Home) begin of line
- Ctrl-E - (End) end of line
- Ctrl-F - (Right Arrow) - one character right
- Ctrl-B - (Left Arrow)  - one character left
- Tab - completion
- Ctrl-K - kill the text till end of line
- Ctrl-L - clear/repaint screen  - useful when some weird escape sequence clobbers prompt
- Ctrl-N - (Down arrow) - next line in history
- Ctrl-P - (Up Arrow) - prev line in history
- Ctrl-U - clear line before cursor (inverse of Ctrl-K)
- Ctrl-W - remove last word
- Alt-D - delete word forward
- Alt-backspace - delete work backward
- Ctrl-Left or Alt-Left - jump one word back
- Ctrl-Right or Alt-Right - jump one word forward


Ash and unsupported bash constructions:
- curly brackets expansion:
  ```shell
  $ echo diff file.c{.orig,}

  # output under bash: diff file.c.orig file.c
  # output under ash:  diff file.c{.orig,}
  ```


