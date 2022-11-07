# NetBSD notes

Here are random notes on NetBSD OS - tested 9.3/amd64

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

As non-privileged user (using `/bin/sh`):
```shell
cd 
rm -rf src
# follow netbsd-9 (stable branch with updates)
cvs -d anoncvs@anoncvs.netbsd.org:/cvsroot -z1 co -r netbsd-9 -P src
# recommended - backup:
tar cvzf src-netbsd-9-`date +'%Y%m%d'`.tar.gz ./src
# to see what changed between netbsd-9 (latest) and netbsd-9-3 (current system):
( cd ~/src &&  cvs diff -r netbsd-9-3-RELEASE -u ) | tee ~/netbsd-9.diff
# NOTE: I had not luck running /usr/src/build.sh - weird host-mkdep not found
# it will take time ! Preferably run inside tmux or screen
rm -rf ~/obj
cd ~/src
./build.sh -u -U -O ~/obj tools

# TODO:
# GENERIC is here: /usr/src/sys/arch/amd64/compile/GENERIC
./build.sh -u -U -O ~/obj kernel=GENERIC
./build.sh -u -U -O ~/obj release
# NOW BACKUP YOUR SYSTEM !!! and then..
./build.sh -u -U -O ~/obj releasekernel=GENERIC
./build.sh -u -U -O ~/obj install
# reboot
```


