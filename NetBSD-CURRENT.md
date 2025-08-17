# Using NetBSD CURRENT

NetBSD CURRENT is latest development branch of NetBSD.

> Warning: Work in Progress...

We will mostly follow: https://www.netbsd.org/docs/current/index.html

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

So we can now use FFSv2 bootlbock (from guide):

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
mkdir -p /usr/src /usr/obj /usr/tools
# replace USERNAME with your username
chown USERNAME /usr/src /usr/obj /usr/tools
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

# 1. building userland
time ./build.sh -O ../obj -T ../tools -j $(getconf NPROCESSORS_ONLN) -U distribution

  (results for 6 cores):
  4025.41 real     17175.58 user      3810.21 sys
```

It will start building toolchain in `/usr/tools` using `/usr/obj` for intermediate build files.

In my case that build took around 1h 10min.

Now we have to build kernel with modules, notice added (-u) to NOT rebuild toolchain (was already build in
previous stage):

```shell
time ./build.sh -O ../obj -T ../tools -j $(getconf NPROCESSORS_ONLN) -u -U kernel=GENERIC modules

  (results for 6 cores):
  300.03 real      1256.86 user       315.40 sys
```

WARNING! Before installing kernel we should read `/usr/src/UPDATING` if there is needed any
special action (for example reinstalling new bootblocks as shown in above text).

TODO: install kernel

TODO: reboot

TODO: install world

TODO: reboot, cleanup

# TODO: Update CURRENT (from existing CURRENT)

TODO: CVS Update

TODO: Clean obj,tools

...


# Resources

* Overall instructions on using NetBSD CURRENT: https://www.netbsd.org/docs/current/index.html
* Fetching CVS sources: https://www.netbsd.org/docs/guide/en/chap-fetch.html#chap-fetch-cvs
* Updating NetBSD from sources: https://www.netbsd.org/docs/guide/en/chap-updating.html
* `netbsd-current-users` mailing list archive: https://marc.info/?l=netbsd-current-users&r=1&w=2

