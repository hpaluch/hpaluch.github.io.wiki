# Yocto

Yocto Project (YP) is set of tools to build embedded Linux.
Yocto itself provides Linux distribution called Poky.

It is basically alternative to Buildroot, however Yocto uses its own pyhon
build tool called `bitbake` (while Buildroot uses Makefiles)

# Quickstart

We may more or less follow https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html

WARNING! Because `bitbake` i written in Python and Python maintainers enjoy breaking API
and things you should always use supported Host distribution.
In my case list is on https://docs.yoctoproject.org/ref-manual/system-requirements.html#supported-linux-distributions
and I will use Debian 12

First we have to install required packages following above guide:
```shell
sudo apt install gawk wget git diffstat unzip texinfo \
     gcc build-essential chrpath socat cpio python3 \
     python3-pip python3-pexpect xz-utils debianutils \
     iputils-ping python3-git python3-jinja2 python3-subunit \
     zstd liblz4-tool file locales libacl1
```


