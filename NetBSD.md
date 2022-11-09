# NetBSD notes

Here are random notes on NetBSD OS - tested 9.3/amd64

NetBSD is BSD Unix where main priority is portability.
To avoid delaying release on popular platforms caused
by less active platforms - they use tiered release
management:
- https://wiki.netbsd.org/ports/

## Commands for Linux users

History command in Bourne shell:
```shell
# verify that you are using Bourne shell (/bin/sh)
$ echo $SHELL

/bin/sh

$ fc -l

# will dump your command history
```

Listing pci devices (like `lspci` in Linux):
```shell
# must be root or in group 'wheel' to access /dev/pci
pcictl pci0 list
```


## Security

I disable both Postfix and Inetd. Append to `/etc/rc.conf`:
```shell
postfix=NO
inetd=NO
```
And restart NetBSD using `init 6`

## Custom hostname

Default hostname is `localhost`. To change it to `netbsd` use this command:
```shell
echo netbsd > /etc/myname
```
And reboot using `reboot` command.
This file is picked up in `/etc/rc.d/network` startup script.

DHCP client is sensible and it overwrites local hostname from DHCP server only if
it is not set or if it is `localhost`.

## Installing binary packages

The instructions on https://www.netbsd.org/docs/pkgsrc/using.html#finding-binary-packages
are a bit incomplete - it is rather template.

> Later find proper script on: https://www.netbsd.org/docs/misc/index.html#pkgin

Here is script `install_pkg.sh` that I use:
```shell
#!/bin/sh

set -eu

[ $# -gt 0 ] || {
        echo "Usage: $0 pkg_to_install1 ..." >&2
        exit 1
}

set -x
PKG_PATH="https://cdn.NetBSD.org/pub/pkgsrc/packages"
PKG_PATH="$PKG_PATH/`uname -s`/`uname -m`/`uname -r`/All/"
export PATH PKG_PATH
pkg_add "$@"
exit 0
```
Now you can follow guide and install `pkgin` tool first:
```shell
./install_pkg.sh pkgin
```
Then you can use these commands to search and install vim:
```shell
pkgin search vim
pkgin install vim
```

# Keeping system up-to-date

Expecting that you have installed `doas` package (`sudo` replacement)


Optional: speedup with journaling:
```bash
doas mount -u -o log,noatime /
```

Note that there are too distinct guides in NetBSD manual:
1. [Chapter 33. Crosscompiling NetBSD with build.sh](https://www.netbsd.org/docs/guide/en/chap-build.html) - when binaries will be installed
   to other target machine.
1. [Chapter 35. Updating an existing system from sources](https://www.netbsd.org/docs/guide/en/chap-updating.html) - to update system where
   we build.

We will follow later option.

As non-privileged user (using `/bin/sh`) prepare sources:
```shell
cd 
rm -rf src
# follow netbsd-9 (stable branch with updates)
cvs -d anoncvs@anoncvs.netbsd.org:/cvsroot -z1 co -r netbsd-9 -P src
# recommended - backup:
tar cvzf src-netbsd-9-`date +'%Y%m%d'`.tar.gz ./src
# to see what changed between netbsd-9 (latest) and netbsd-9-3 (current system):
( cd ~/src &&  cvs diff -r netbsd-9-3-RELEASE -u ) | tee ~/netbsd-9.diff

# ALERT! Removing original (old) source
doas rm -rf /usr/src
doas mv ~/src /usr
cd /usr/src
# not documented but needed
doas mkdir /usr/obj /usr/tools
doas chown $USER:wsrc /usr/obj /usr/tools
```

Now we will follow guide:
1. Build userland:
   ```shell
   ./build.sh -O ../obj -T ../tools -U distribution
   ```
TODO:

1. Build kernel
   ```shell
   ./build.sh -O ../obj -T ../tools -U kernel=GENERIC
   ```
1. Install kernel
   ```shell
   doas mv /netbsd /netbsd.old
   doas  mv /usr/obj/sys/arch/amd64/compile/GENERIC/netbsd /
   # ALERT! Booting new kernel
   doas reboot
   ```
1. install userland (binaries, libraries)
   ```shell
   # ALERT! Overwriting / system !
   doas ./build.sh -O ../obj -T ../tools -U install=/
   ```
1. updating configuration files
   ```shell
   doas /usr/sbin/postinstall -s /usr/src check
   # ALERT! Updating configuration files including /etc/
   doas /usr/sbin/postinstall -s /usr/src fix
   doas /usr/sbin/etcupdate -s /usr/src
   ```
1. final reboot
   ```shell
   reboot
   ```


# Resources

How to install packages (both binary and source):
- https://www.pkgsrc.org/
