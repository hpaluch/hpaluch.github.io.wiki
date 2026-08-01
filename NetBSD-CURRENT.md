# Using NetBSD CURRENT

NetBSD CURRENT is latest development branch of NetBSD.

> Warning: Work in Progress...

We will mostly follow: https://www.netbsd.org/docs/current/index.html

Note: I currently use set of scripts to configure installed CURRENT
for my needs and install few basic packages from sources (because there
are generally no binary packages for CURRENT available). Please
see https://github.com/hpaluch/netbsd-files/blob/master/README.current.md
for instructions.

# Starting with RELEASE

It is standard practice that we will install first official stable release
first as starting point.  In  my case (Aug 17, 2025) it is `NetBSD 10.1`, from:

- https://cdn.netbsd.org/pub/NetBSD/NetBSD-10.1/images/NetBSD-10.1-amd64.iso

I use VM under KVM:
- 6 CPUs
- 12GB RAM
- 60GB disk space, type: VirtIO (=BLK), IDE CD-ROM
- NIC VirtIO
- Chipset: i440fx
- Firmware: BIOS

Installation:
- I prefer MBR partition table
- option: "Use entire disk"
- use "Default sizes for NetBSD"
- next "Partition sizes OK"
- use "BIOS console"
- `(d) Custom installation`
- select: `Kernel (GENERIC)`, `Kernel modules`, `Base`, `Configuration files`,
  `Compiler tools` (not default!), optionally: `Manual pages`, `Misc`, `Revoery tools`, `Text processing tools`

After setting password do at least
- `Configure network` (if you did not install system from network)
- `Enable sshd`
- `Add a user`

Install at least following sets (these will be overwritten with SNAPSHOT):
- base
- comp

After reboot login to system and check your kernel version:
```shell
$ uname -v

NetBSD 10.1 (GENERIC) #0: Mon Dec 16 13:08:11 UTC 2024  mkrepro@mkrepro.NetBSD.org:/usr/src/sys/arch/amd64/compile/GENERIC
```

# Upgrading to SNAPSHOT

Next we will upgrade kernel (first!, because new userland may not work with old kernel)
and then userland (`base`, `comp` and in special way `etc`) to SNAPSHOT.

Now we will follow "Updating an existing system from a current snapshot"
from https://www.netbsd.org/docs/current/index.html
to upgrade to SNAPSHOT:

- start here: https://nycdn.netbsd.org/pub/NetBSD-daily/HEAD/
- get to `latest` in my case: https://nycdn.netbsd.org/pub/NetBSD-daily/HEAD/20250817020456Z/amd64/

WARNING! Safer way to upgrade is to:
- download SNAPSHOT ISO or IMG
  - example of ISO URL: https://nycdn.netbsd.org/pub/NetBSD-daily/HEAD/TIMESTAMP/amd64/installation/cdrom/boot.iso
  - example of IMG
- boot it
- select "Upgrade system"
- it eliminates risk that some critical component (sshd, tmux, shell) will crash in the middle of upgrade.
  For example PAM modules cause troubles, because they are lazy-loaded on login (and
  their installed version will be more recent and sometimes incompatible with old running binaries)

Become root and download required files (so we can use path from guide):

```shell
su - # we are
```

I created script `download-snapshot.sh` with contents:
```shell
!/bin/sh
set -xeuo pipefail
cd $(dirname $0)
ts=20250817020456Z # update to your snapshot date
echo base comp etc kern-GENERIC modules |
   xargs -n 1 -I % ftp https://nycdn.netbsd.org/pub/NetBSD-daily/HEAD/$ts/amd64/binary/sets/%.tar.xz
exit 0
```

Execute it with:

```shell
chmod +x ./download-snapshot.sh
./download-snapshot.sh
```

Now we will install kernel following manual (but updated `.tgz` to `.tar.xz`).
I created script `/root/install-kernel.sh` with contents:

```shell
#!/bin/sh
set -xeuo pipefail
cd $(dirname $0)
tar -zxpf ~/kern-GENERIC.tar.xz
ln -fh /netbsd /netbsd.old
cp netbsd /netbsd.new
ln -fh /netbsd.new /netbsd
exit 0
```

And execute it:

```shell
chmod +x install-kernel.sh
```

Verify that kernel versions are as expected:

```shell
$ file /netbsd*

/netbsd:     ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, for NetBSD 11.99.1, not stripped
/netbsd.new: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, for NetBSD 11.99.1, not stripped
/netbsd.old: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, for NetBSD 10.1, not stripped
```

Before reboot we have to update bootblocks (sometimes new kernel will simply not boot with old bootlbocks).

> WARNING! Instructions below works only with traditional disklabel on MBR partition (BIOS only mode).

First we have to find root-filesystem device on disklabel slice `a`:
```shell
$ df /

Filesystem      1K-blocks         Used        Avail %Cap Mounted on
/dev/ld0a        48795114      1252094     45103266   2% /
```

So block device is `/dev/ld0a`. Corresponding char (so called "raw") device
is with `r` prefix: `/dev/rld0a`:

```shell
$ dumpfs /dev/rld0a | sed -n 1,3p

file system: /dev/rld0a
format	FFSv2
endian	little-endian
```

So we can now use FFSv2 bootblock (from guide):

```shell
tar -C /tmp -xf ~/base.tar.xz ./usr/mdec
cp /tmp/usr/mdec/boot /
installboot -v /dev/rld0a /tmp/usr/mdec/bootxx_ffsv2

  File system:         /dev/rld0a
  Primary bootstrap:   /tmp/usr/mdec/bootxx_ffsv2
  Boot options:        timeout 5, flags 0, speed 9600, ioaddr 0, console pc
```

Finally we have to unpack modules (in my case under `/stand/amd64/11.99.1/modules`:
```shell
tar -C / -xpf ~/modules.tar.xz
ls -l /stand/amd64/

  total 4
  drwxr-xr-x  3 root  wheel  512 Dec 16  2024 10.1
  drwxr-xr-x  3 root  wheel  512 Aug 17 02:04 11.99.1
```

Finally we can reboot to new kernel with command `reboot`

After reboot login and verify that you are really running on new kernel:

```shell
$ uname -v

NetBSD 11.99.1 (GENERIC) #0: Sun Aug 17 02:04:56 UTC 2025  mkrepro@mkrepro.NetBSD.org:/usr/src/sys/arch/amd64/compile/GENERIC
```

Looks good (version `11.99.1` vs. original `10.1`).

Now we have to carefully upgrade basic userland (commands and compilers) to SNAPSHOT.

First overwrite system with new tarballs *excluding etc* - `/etc/` must be handled in  special way
to avoid overwrite of critical data (users, groups, passwords, fstab,...):

> [!WARNING]
> Right after unpacking `base.tar.xz` your system will become *unstable* until all steps (including
> next reboot will be done). For example PAM (that uses runtime loaded libraries will stop working because
> old instance of `login` or `sshd` is now trying loading latest PAM shared libraries).
>
> It is therefore advised that you have local console access and that you
> log in as root *before* updating system below.

Upgrading base and comp:
```shell
tar -xpf ~/base.tar.xz
cc --version | sed 1q

  cc (nb3 20231008) 10.5.0

tar -xpf ~/comp.tar.xz
cc --version | sed 1q

  cc (nb1 20250721) 12.5.0
```

Notice that `cc` compiler version changed.

Now we have to carefully merge `/etc` - first removing obsolete binaries:
```shell
/usr/sbin/postinstall -s ~/etc.tar.xz check

(lot of messages)

/usr/sbin/postinstall -s ~/etc.tar.xz fix
```

And finally merging files in `/etc`:

```shell
/usr/sbin/etcupdate -s ~/etc.tar.xz
```

You have to use
- `d` to keep old version
- `i` to install (overwrite) file with new version (losing old changes)
- `m` try to merge new changes

My strategy is to:
- on files that I modified use `d` or `m`
- otherwise use `i`

You should see following messages:
```
postinstall checks passed: ... long list ..
postinstall checks failed:
*** All done
```

Now you can again reboot with `reboot` to ensure that all services are running
using latest binaries and libraries.

# Upgrading SNAPSHOT to CURRENT

Now we have to checkout latest sources (CURRENT) and build and install system from them.
We have to follow: https://www.netbsd.org/docs/guide/en/chap-fetch.html#chap-fetch-cvs:

```shell
# Run as NON-privileged user
# setup directories and allow full access to current user:
su
# run as root:
mkdir -p /usr/obj /usr/tools
# replace USERNAME with your username
chown -R USERNAME /usr/src /usr/xsrc /usr/obj /usr/tools
exit # exit back to regular user
```

To fetch CVS current sources do this:
```shell
# as regular (non-root user)
cd /usr
# first checkout (will take lot of time), maybe try -z2 (?)

# later update (no need to specify -d CVSROOT, because it already exists in `/usr/src/CVS` directory)
cd /usr/src && cvs -z2 update -A -dP
```

So finally we can start building, following https://www.netbsd.org/docs/guide/en/chap-updating.html
```shell
tmux # recommended to avoid build abort on broken connection
# as non-root user:

cd /usr/src
./build -h # to get long help

# 1. building userland (-x with X11)
time ./build.sh -O ../obj -T ../tools -j 1C -x -U distribution

  (results for 6 cores):
  4025.41 real     17175.58 user      3810.21 sys
```

It will start building toolchain in `/usr/tools` using `/usr/obj` for intermediate build files.

In my case that build took around 1h 10min.

Now we have to build kernel with modules, notice added (-u) to NOT rebuild toolchain (was already build in
previous stage):

```shell
time ./build.sh -O ../obj -T ../tools -j 1C -u -U kernel=GENERIC modules

  (results for 6 cores):
  300.03 real      1256.86 user       315.40 sys
```

WARNING! Before installing kernel we should read `/usr/src/UPDATING` if there is needed any
special action (for example reinstalling new bootblocks as shown in above text).

Now install kernel (from https://www.netbsd.org/docs/guide/en/chap-updating.html):
```shell
su -
cd /usr/src
# installing modules to /stand/CPU/VERSION:
./build.sh -O ../obj -T ../tools -U installmodules=/
# backup old kernel
mv /netbsd /netbsd.old
# install new kernel
cp /usr/obj/sys/arch/amd64/compile/GENERIC/netbsd /
file /netbsd

  /netbsd: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, for NetBSD 11.99.1, not stripped
```

Please note that all development kernels for future NetBSD 11 release has
simply version `99.1` (so it is not possible to distinguish SNAPSHSOT for our
CURRENT).

Now reboot: with `reboot` command

After reboot verify that kernel has date of its build and also `user@HOST` of your computer
```shell
uname -v

  NetBSD 11.99.1 (GENERIC) #0: Sun Aug 17 17:38:54 UTC 2025 \
   ansible@nbsd-current.example.com:/usr/obj/sys/arch/amd64/compile/GENERIC
```

Now we will proceed to install Userland (World):
```shell
su -
cd /usr/src
./build.sh -O ../obj -T ../tools -U install=/
```

Before reboot we should check and fix System configuration + merge `/etc` - same way as
we upgraded to SNAPSHOT:

```shell
/usr/sbin/postinstall -s /usr/src check

  postinstall checks failed: motd mtree obsolete
  To fix, run:
      sh /usr/sbin/postinstall -s /usr/src -d / fix motd mtree obsolete

/usr/sbin/postinstall -s /usr/src -d / fix
# should report empty list of failed:

  postinstall fixes failed: (empty)
```

Now merge `/etc`:

```shell
/usr/sbin/etcupdate -s /usr/src
```
Again you have choices:
- `d` keep old file intact
- `i` overwrite old file with new file (losing old changes)
- `m` merge changes

For
- `/etc/mtree*` files I use `i` (overwrite)
- `/etc/master.passwd` `d` (keep old) unless there is new system account
- `/etc/motd` - `i`
- `/etc/rc.conf` - `d`

On `Remove /tmp/temproot?` answer `y`

Have small Oops:
```shell
...
postinstall checks failed: motd
To fix, run:
    sh /usr/sbin/postinstall -s /usr/src -d / fix motd

(there were errors anyway)

I fixed it manually with:

$ cp /usr/src/etc/motd.current /etc/motd
```

Now reboot with `reboot` to ensure that all system is using latest binaries
and libraries...

Option: Upgrading using installation media.
- it is safest option
- after all above builds (distribution, kernel, modules) you can create BOOT media
  and sets with:

  ```shell
  cd /usr/src
  # append (-x) if you you build X11 in previous steps
  time ./build.sh -O ../obj -T ../tools -U -u release

    (TODO: use more parallel jobs)
    4898.78 real      3836.82 user      1005.91 sys
  ```
- you can find `boot.iso` as:

  ```
  ../obj/releasedir/amd64/installation/cdrom/boot.iso
  ```

- to create real installation media with sets you need to use target `install-image`:

  cd /usr/src
  # append (-x) if you you build X11 in previous steps
  time ./build.sh -O ../obj -T ../tools -U -u install-image
  # see /usr/obj/releasedir/images
  ```

- to create installable ISO images (not just bootable):

  ```shell
  # -x => X11
  time ./build.sh -O ../obj -T ../tools -U -u -x release iso-image
  # or with X11 and sources utilizing all CPUs:
  time ./build.sh -O ../obj -T ../tools -U -u -x -j 1C release sourcesets iso-image-source 
  ```

Other way to build installation sets from scratch:

- to build ISO/IMG media with sets, run this (from https://www.netbsd.org/docs/guide/en/chap-inst-media.html):
- Warning! I rather rebuilding everything in home directory to ensure consistent results:
- as non-privileged user:
- I created build script `build-image.sh` with contents:

  ```shell
  #!/bin/sh
  set -xeuo pipefail
  rm -rf ~/obj
  cd /usr/src
  for i in tools release install-image; do
          time ./build.sh -U -u -j $(getconf NPROCESSORS_ONLN) -m amd64 -O ~/obj $i
  done
  exit 0
  ```
- and run it.
- found these images:
  ```shell
  $ cd && find obj/ -name '*.iso' -o -name '*.img'

  obj/distrib/amd64/cdroms/bootcd/efiboot.img
  obj/distrib/amd64/cdroms/bootcd/boot.iso
  obj/distrib/amd64/cdroms/bootcd-com/efiboot.img
  obj/distrib/amd64/cdroms/bootcd-com/boot-com.iso
  obj/distrib/amd64/installimage/NetBSD-11.99.1-amd64-install.img
  obj/distrib/amd64/installimage-bios/NetBSD-11.99.1-amd64-bios-install.img
  obj/releasedir/amd64/installation/cdrom/boot-com.iso
  obj/releasedir/amd64/installation/cdrom/boot.iso
  ```
- TODO: Sort it out (what image does what).

# Update CURRENT (from existing CURRENT)

CVS Update:
- dry run:

```shell
cd /usr/src
cvs -nqz3 update

  ? usr.sbin/certctl/etc-certs.conf
  U doc/CHANGES-11.0
  U etc/ntp.conf
  U external/bsd/ntp/bin/ntptime/ntptime.8
  U external/bsd/openresolv/dist/resolvconf.in
  U share/man/man4/options.4
  U sys/arch/evbppc/conf/WII
  U sys/arch/evbppc/conf/files.wii
  U sys/arch/evbppc/include/wii.h
  U sys/arch/evbppc/wii/mainbus.c
```

- real update (notice added `-dP` to create new folders and prune removed folders):

```shell
cd /usr/src
cvs -qz3 update -dP
```

- WARNING! Always read `/usr/src/UPDATING` after CVS update to find
  if manual steps are required to properly update CURRENT. If you encounter
  any weird system behavior it never hurts to clean all build artifacts (see `find` command below)
  and rebuild everything from sources again.

- NOTE: Repeat same steps for `/usr/xsrc` if you have installed X11

- clean `obj` and `tools` (we use `-mindepth 1` to keep parent directory but remove all contents in it):

```shell
find /usr/obj /usr/tools -mindepth 1 -delete
```

Repeat:

1. build userland (so it is ready after installing kernel)
2. build kernel
3. install kernel & reboot
4. upgrade userland (world) and  merge `/etc` - this is most dangerous step,
   sometimes it is better to create ISO media and upgrade system from them

You should also rebuild and reinstall `pkgsrc` .

# Debug symbols

For main source you have to add to your `/etc/mk.conf` (see `mk.conf(5)`):
```make
MKDEBUG := yes
MKDEBUGLIB := yes
```
And rebuild `src` and/or `xsrc`

TODO: Verify

For `pkgsrc` packages we have to follow https://www.netbsd.org/docs/pkgsrc/pkgsrc.html:
```shell
# example for www/lynx package:
cd ~/pkgsrc/www/lynx
rm -rf work
env CFLAGS=-g INSTALL_UNSTRIPPED=yes make replace
```

Now when you try `gdb lynx` you should see that debug symbols were really loaded...

# Watching pkgsrc build queue

I found following trick how to nicely see `pkgsrc` build queue with `lsof` command:

```shell
# first build and install lsof:

$ cd ~/pkgsrc/sysutils/lsof
$ make install

# next: example to show only Current Working Directory of make commands:

$ lsof -c /make/i -a -d cwd

COMMAND   PID    USER   FD   TYPE DEVICE SIZE/OFF    NODE NAME
make     1812 ansible  cwd   VDIR   19,0      512 5496310 /home/ansible/pkgsrc/emulators/qemu
make    10079 ansible  cwd   VDIR   19,0      512 3084744 /home/ansible/pkgsrc/sysutils/spice-server
```

# Shortcut build of just X11

> WARNING!  Experimental stuff (not working!):

Have following `/etc/mk.conf`:
```make
# https://github.com/oasislinux/oasis/wiki/pkgsrc
ROOT_CMD := doas sh -c
# change to number of CPU cores:
MAKE_JOBS := 1C

MKTOOLS := no
USETOOLS := no
MKGCC := no
MKLLVMRT := no
MKX11 := yes
MKDEBUG := yes
MKDEBUGLIB := yes
MKUNPRIVED := yes
MKUPDATE := no
```

Ensure that you are in group `wsrc`:
```shell
doas usermod -G wheel,wsrc $USER
# and login again
```

Now try this:
```shell
cd /usr/src
make build DESTDIR=$HOME/obj
# on error:
make -C /usr/src/external/mit/xorg/tools DESTDIR=$HOME/obj
# and rerun
make build DESTDIR=$HOME/obj

make -C external/mit/xorg/tools/makestrs CC=gcc


# build deps
make -C /usr/src/lib/libbz2
make -C /usr/src/lib/libz
make -C /usr/src/lib/libm
make -C /usr/src/lib/libpci
make -C /usr/src/lib/libarch
# build X11
make -C /usr/src/external/mit/xorg
```



Next running as root - does BOTH build AND install:
```shell
cd /usr/src

# required for parallel builds with -C:
#make -C lib depend

# do-lib required for some libraries (libz, etc...)
make do-lib do-x11

make -C /usr/src/external/mit/xorg/tools dependall install
make -C /usr/src/external/mit/xorg/lib   dependall
```

WARNING! `Makefile` right in `/usr/xsrc` is broken and unusable!

# Bugs

Warning! On NetBSD 11 Beta there was serious bug causing to generate empty
`/etc/resolv.conf` - breaking autoconfiguration of DNS servers from DHCP
server. See https://gnats.netbsd.org/59836 Probably fixed
by: https://github.com/NetBSD/src/commit/025246054c2b2ce5d47c2d8943b71d93a4a0fb19

# Using GDB on kernel crash dumps

Warning: default sysctl disables DDB on panic when system is booted.
I recommend to change in /etc/sysctl.conf:
```
ddb.onpanic?=1
```

When there is panic and DDB appears we should:
```
show panic
sync # will save crash dump to swap, it will automatically stored under /var/crash after boot
```
To have full stacktrace we need
- `netbsd.gdb` (from `/usr/src/sys/arch/amd64/compile/CONFIG_NAME/`
- `netbsd.0.core` from `/var/crash`
- we can then use:
```shell
gdb netbsd.gdb
# yes it is now "kvm" (was "kcore"):
target kvm netbsd.0.core
```

Details on: https://www.netbsd.org/docs/kernel/

# Sending BREAK to invoked DDB on frozen kernel

It is possible via QEMU Monitor command. using:
```shell
$ virsh list

 Id   Name              State
---------------------------------
 7    nb11rc6-fss-tgt   running

$ virsh qemu-monitor-command 7  --hmp "info chardev"

charchannel1: filename=spicevmc
charchannel0: filename=disconnected:unix:/run/libvirt/qemu/channel/7-nb11rc6-fss-tgt/org.qemu.guest_agent.0,server=on
charserial0: filename=pty:/dev/pts/11
charmonitor: filename=unix:/var/lib/libvirt/qemu/domain-7-nb11rc6-fss-tgt/monitor.sock,server=on

virsh qemu-monitor-command 7  --hmp "chardev-send-break charserial0"

```



# Resources

* Overall instructions on using NetBSD CURRENT: https://www.netbsd.org/docs/current/index.html
* Fetching CVS sources: https://www.netbsd.org/docs/guide/en/chap-fetch.html#chap-fetch-cvs
* Updating NetBSD from sources: https://www.netbsd.org/docs/guide/en/chap-updating.html
* `netbsd-current-users` mailing list archive: https://marc.info/?l=netbsd-current-users&r=1&w=2

