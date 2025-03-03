# T2 SDE Linux

By chance - finding YT video about Wayland issues with VirGL [TESTED: Qemu VirGL - what could possibly go wrong? OpenSource Mesa 3D](https://www.youtube.com/watch?v=6VqsATmqgso)
I found T2 Linux.

Personally I see it as something between Arch (binary packages) and Gentoo
(build from source) and Buildroot (custom build system based on Bash). There
are some unique features (cross-building on other system etc...)

Homepage: https://t2sde.org/ - please read T2 description there.

Download:
- go to: https://dl.t2sde.org/binary/2025/
- in my case I downloaded:

  ```shell
  curl -fLO https://dl.t2sde.org/binary/2025/t2-25.1-x86-64-base-wayland-glibc-gcc-nocona.sha256
  curl -fLO https://dl.t2sde.org/binary/2025/t2-25.1-x86-64-base-wayland-glibc-gcc-nocona.iso
  sha256sum -c t2-25.1-x86-64-base-wayland-glibc-gcc-nocona.sha256
  ```

Installation:
- please follow Author's Video [Installing T2 SDE Linux, 5 minutes](https://www.youtube.com/watch?v=dQee4IDoUow)
- or quick install guide on: https://t2sde.org/documentation/installintro.html

# Handling i386-ieee1275 error

If you have above old medium you will encounter following error when installing GRUB in BIOS mode:
```
grub2-install: error: /usr/lib64/grub/i386-ieee1275/modinfo.sh doesn't exist. Please specify --target or --directory.
```

There are 2 ways how to fix it:

Option A (short):
- once error message appears, use Alt-F2 to switch to free console (it has advantage that while installation
  program is running there is mounted target under `/mnt` with required `/mnt{/dev,/proc,/sys}` filesystem
- and run this command:
  ```shell
  chroot /mnt /usr/sbin/grub2-install --target i386-pc /dev/vda
  ```
Option B - rebuild and reinstall fixed grub:
- GRUB was fixed in r73844, also in git: https://github.com/rxrbln/t2sde/commit/64af6b8a18f817d087c43a902ac1a6ea2adfa0b3
- once error message appears, use Alt-F2 to switch to free console
  ```shell
  chroot /mnt
  PS1="(chroot) $PS1"
  dhclient eth0  # setup network
  # checkout/updated to latest repo
  cd /usr/src/t2-src
  svn up
  svn diff -c r73844 # verify that GRUB fix is present
  t2 config # just Exit - required to create config/default/ files
  # we have to use "install -force" to also build new deps
  t2 install -force grub2
  # Ooops error:
  # less /var/adm/logs/9-grub2.err
  # ...../wrapper/x86_64-t2-linux-gnu-strip: line 9: exec: x86_64-t2-linux-gnu-strip: not found
  # workaround:
  ( cd /usr/bin &&	ln -s strip x86_64-t2-linux-gnu-strip )
  t2 build grub2 # now build will also install
  ls -l /usr/sbin/grub2-install  # check date - must be today
  # fixed: command below should finish without error
  /usr/sbin/grub2-install /dev/vda
  ```

NOTE: Installer will offer reboot using `kexec` (Kernel Exec) mechanism to
installed system, however `kexec` was never designed for that (`kexec` purpose
is to on main kernel crash just boot another "safe" kernel to dump crashed
kernel and halt).  So I recommend to answer "No" and reboot via `shutdown -r`
or `reboot` or halt system with `poweroff`.

Example creating user `user`:
```shell
useradd -m -G wheel,kvm,video,audio -s /bin/bash user
passwd user
```

Building and installing additional packages
- NOTE: I use latest packages from source - for experienced users only!
- example (SVN URLs are from page https://t2sde.org/download/continue.html):
- please see also: https://t2sde.org/kb/8/
- WARNING! It is time consuming because I update repo to latest trunk
- note: default config is in `/etc/SDE-CONFIG/config` you can use also `t2 config` to edit it with GUI

```shell
# run all commands as root
# seed prepared repo - this make also keep system wide link "t2" functional:
cd /usr/src/t2-src
svn up
# Upgrade strongly recommended otherwise there could be toolchain inconsistency after repo update to trunk(!):
t2 upgrade
# this will take lot of time and disk space!

# eample to install btop package:
./t2 find btop
./t2 inst btop
# finally try to run 'btop' command...
```

If you selected 'Full install` you can also run sway (your user must be in group `video` to proceed).
Just type `sway`. Most important commands:
- Win+ENTER - runs terminal
- Win+NUMBER - switch (or create and switch) to workspace NUMBER
- Win+Arrows - focus to other Window in arrow direction
- Win+S Win+W Win+E - will switch differnet Windows layouts
- Win+Shift+E - Exit (must confirm Yellow mesage at the top to exit)

# Upgrade T2 Linux to latest development version

Here is how I'm performing upgrade, in my case:
- installed version: 25.1 from `t2-25.1-x86-64-base-wayland-glibc-gcc-nocona.iso` (default install - desktop)
- wanted upgrade to latest SVN revision: 74586 (2025-03-03)

I did as root:
```shell
( . /etc/SDE-CONFIG/config && echo $SDECFG_PKGSEL_TMPL )
# => base-wayland   # used template

( . /etc/os-release && echo $VERSION )
# => 25.1 (2025-02-02)

cd /usr/src/t2-src/
t2 up
svn info | grep Revision:
# => Revision: 74586

t2 install perl perl-xml-parser python pip setuptools ninja meson libtool libxml autoconf

#
# !!! Please backup your system now !!!
#

t2 upgrade # listed 65 packages
# on 8 cores: build took 1h and 45minutes

# there were 26 broken packages

ls -lrt /var/adm/logs/*.err 
# filter out files from yesterday etc...

# Hmm, meson is somehow broken a lot...

# TODO TODO

# fix broken packages
t2 install xfce4-dev-tools
# rsync has broken download (content is some python instead of .tar.gz)
curl -fLo download/mirror/r/rsync-3.4.1.tar.gz https://www.samba.org/ftp/rsync/src/rsync-3.4.1.tar.gz
file download/mirror/r/rsync-3.4.1.tar.gz
rm download/mirror/r/rsync-3.4.1.tar.gz.extck-err
t2 upgrade # should fix rsync
# same for ICU
curl -fLO https://github.com/unicode-org/icu/releases/download/release-75-1/icu4c-75_1-data.zip
mv icu4c-75_1-data.zip download/mirror/i/
rm download/mirror/i/icu4c-75_1-data.zip.extck-err
t2 install zip # required by libreoffice
t2 upgrade
```


# Notes

Non-privileged user does not see processes of other users - so you have to run `top` or `btop` as root
to see all processes.

Editing run-levels: example for `acpid` service:
```shell
# run as root:
stone runlevel edit_srv acpid
```

# Installing on BTRFS sub-volume

Defult installer handles propelry only BTRFS root target, but not subvolume (I use one big BTRFS partition where
each OS is installed into subvolume - in my example T2 Linux is installed into `T2-ROOT` subvolume).

First you need to properly create and remount BTRFS *before* install (use shell on other terminal of installation CD):
```shell
mkfs.btrfs /dev/vdaX
mount /dev/vdaX /mnt
cd /mnt
btrfs su cr T2-ROOT
cd /
umount /mnt
mount -o subvol=T2-ROOT /dev/vdaX /mnt
```

Now run `install` and simply skip fdisk part (it will detect that `/mnt` is
mounted and will proceed with installation).

At grub stage you have to use above workaround to install it:
```shell
chroot /mnt /usr/sbin/grub2-install --target i386-pc /dev/vda
```

After reboot, initrd will drop into shell, because it will mount Top of BTRFS
(not subvolume).  To continue boot you need to this in initrd shell:

```shell
umount /mnt
mount -o subvol=T2-ROOT -t btrfs /dev/vdaX /mnt
mount -t none -o move {,/mnt}/dev
mount -t none -o move {,/mnt}/sys
mount -t none -o move {,/mnt}/proc
exec switch_root /mnt /sbin/init
```

System should continue boot - but we need to fix ramdisk and grub config:
To fix ramdisk do this:

# Installing on BTRFS sub-volume: fix variant A

We can now (since 2024-02-26) use latest SVN repository with enhancement -
support for `rootflags=` parameter:

- see PR for details: https://github.com/rxrbln/t2sde/pull/209

```shell
cd /root
svn co https://svn.exactcode.de/t2/trunk t2-trunk
cd t2-trunk/
svn diff -c r74424 # show fix
./t2 install -force mkinitrd
./t2 install ipconfig # Oops! missing required dependency
/sbin/mkinitrd
```

Example `/boot/grub/grub.cfg` entry:
```
# ... grub header omitted ...
menuentry "T2/Linux" {
	linux /T2-ROOT/boot/vmlinuz root=/dev/disk/by-uuid/KEEP_YOUR_ORIGINAL_DISK_UUID ro rootflags=subvol=T2-ROOT
	initrd /T2-ROOT/boot/initrd
}
```

## Installing on BTRFS sub-volume: fix variant B

Deprecated - without checkout of SVN repo:

- unpack ramdisk:
  ```shell
  cd /root
  mkdir u
  cd u
  zstdcat /boot/initrd | cpio -ivm
  ```
- now apply this patch to `/root/u/init`:

```diff
--- init.orig	2025-02-26 16:38:07.259999994 +0100
+++ init	2025-02-26 17:32:55.000459997 +0100
@@ -48,6 +48,7 @@
 
 # get the root device, init, early swap
 [ -e /proc/cmdline ] && cmdline="$(< /proc/cmdline)"
+rootflags="rootflags= $cmdline" rootflags=${rootflags##*rootflags=} rootflags=${rootflags%% *}
 root="root= $cmdline" root=${root##*root=} root=${root%% *}
 init="init= $cmdline" init=${init##*init=} init=${init%% *}
 swap="swap= $cmdline" swap=${swap##*swap=} swap=${swap%% *}
@@ -62,6 +63,8 @@
     esac
 done
 
+[ -n "$rootflags" ] && mountopt="$rootflags"
+
 # diskless network root?
 addr="${root%:*}"
 if [ "$addr" != "$root" -o "${addr%%,*}" = "/dev/nfs" ]; then
```

Basically we will allow passing `rootflags` as mount options.

Now create new ramdisk:
```shell
cd /root/u
find . | cpio -ov -H crc > ../initrd2
cd ..
zstdmt initrd2
cp initrd2.zst /boot
```

Finally you have to edit your `/boot/grub/grub.cfg` and in `menuentry` add subvolume name (in my case `T2-ROOT`)
in 3 places:
```
# ... grub header omitted ...
menuentry "T2/Linux" {
	linux /T2-ROOT/boot/vmlinuz root=/dev/disk/by-uuid/KEEP_YOUR_ORIGINAL_DISK_UUID ro rootflags=subvol=T2-ROOT
	initrd /T2-ROOT/boot/initrd2.zst
}
```
Notice that I used temporarily different path to `initrd` (ending with `initrd2.zst`).

Finally reboot - it should work.

# NCDU issues

> [!WARNING]
> Work in progress (some build errors are still unresolved
> - see https://github.com/hpaluch/t2sde/tree/hp-fix-ncdu-build

NCDU is handy full-screen disk usage utility. But it is not easy to build:
```shell
t2 inst zig
t2 inst ncdu # errors
```

Error is (from `/var/adm/logs/9-ncdu.err`):

```
/usr/src/t2-src/src.ncdu.250302.093025.5394/ncdu-2.0.1/build.zig:6:21: error: root source file struct 'std' has no member named 'build'
/usr/lib/zig/std/std.zig:1:1: note: struct declared here
Due to previous errors, no 9-ncdu.log file!
```

- similar https://github.com/hexops/mach/issues/743
- recommended: update Zig version
- in our case opposite problem: too old NCDU

Trying:

```shell
t2 update ncdu 2.7
t2 build ncdu
```

Hmm:
- https://github.com/ziglang/zig/issues/5177

```
src/main.zig:66:5: error: invalid builtin function: '@setCold'
src/ui.zig:40:5: error: invalid builtin function: '@setCold'
src/bin_reader.zig:66:5: error: invalid builtin function: '@setCold'
src/json_export.zig:76:9: error: invalid builtin function: '@setCold'
src/json_import.zig:86:9: error: invalid builtin function: '@setCold'
src/json_import.zig:136:9: error: invalid builtin function: '@setCold'
src/bin_export.zig:121:9: error: invalid builtin function: '@setCold'
```

- https://github.com/ziglang/zig/issues/21148
- https://github.com/ziglang/zig/issues/5177

Trying:

```shell
cd src.ncdu.250302.094804.13662/ncdu-2.7/
sed -e '/@setCold/d'

for i in `fgrep -rl '@setCold' src/`;do sed -i -e '/@setCold/d' $i;done
make
```

Another error:

```
/usr/lib/zig/std/atomic.zig:13:27: error: @fence is deprecated, use other atomics to establish ordering
        pub const fence = @compileError("@fence is deprecated, use other atomics to establish ordering");
                          ^~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
src/bin_export.zig:54:50: error: no field named 'Enum' in union 'builtin.Type'
const MAX_ITEM_LEN = 2 + 11 * @typeInfo(ItemKey).Enum.fields.len;
```

Another hellish inovation:
- https://ziggit.dev/t/typeinfo-error/5841

```shell
( cd /usr/src && svn co https://svn.exactcode.de/t2/trunk t2-cleanest )
```

next fix:
- from https://stackoverflow.com/questions/77604505/in-zig-what-is-the-right-way-to-iterate-over-the-fields-of-an-enum

  > we need to change `.Enum.` to `.@"enum"`

Another innovation:
- https://github.com/ziglang/zig/issues/11650

Or here:
- https://github.com/ziglang/zig/pull/21440

# Creating install ISO

> [!WARNING]
> Work in progress - finally I resolved weird 0-glibc issue (forget to install
> python and other mandatory packages to Host system).

I plan to create `minimal` version of installation ISO from latest SVN source.
- there are basic instructions on: https://t2sde.org/kb/3/
- and also on handbook, page 20:  https://t2sde.org/documentation/

First testing same version as installed system (25.1):

```shell
svn list https://svn.exactcode.de/t2/tags/
cat /etc/os-release  # 25.1 in my case
cd /usr/src
svn co https://svn.exactcode.de/t2/tags/25.1 t2-src-25-1
cd t2-src-25-1
rm -rf build/
./t2 config
# just changed: "base" -> "Base package selection" and "Print Build-Output to terminal while building"

# preview list of  required packages:
grep '^X' config/default/packages
# NOTE: I don't know why just "./t2 install -f" does not work
# WARNING! meson is broken and is commented out in: target/generic/pkgsel/10-bootstrap.in
./t2 download perl perl-xml-parser python pip setuptools ninja libtool libxml autoconf
./t2 build perl perl-xml-parser python pip setuptools ninja libtool libxml autoconf
# only then we may call:
./t2 build-target
./t2 create-iso PLACEHOLDER
````

