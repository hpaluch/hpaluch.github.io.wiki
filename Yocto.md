# Yocto

Yocto Project (YP) is set of tools to build embedded Linux.
Yocto itself provides Linux distribution called Poky.

It is basically alternative to Buildroot, however Yocto uses its own Python
based build tool called `bitbake` (shortcut "BB"), while Buildroot uses
Makefiles adapted from Linux kernel build system)

# Quickstart

We will more or less follow https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html

WARNING! Because `bitbake` is written in Python and Python 3 maintainers enjoy
breaking API - you should always use supported Host distribution.  In
my case I checked  list is on
https://docs.yoctoproject.org/ref-manual/system-requirements.html#supported-linux-distributions
and decided to use Debian 12

First we have to install required packages following above guide:
```shell
sudo apt install gawk wget git diffstat unzip texinfo \
     gcc build-essential chrpath socat cpio python3 \
     python3-pip python3-pexpect xz-utils debianutils \
     iputils-ping python3-git python3-jinja2 python3-subunit \
     zstd liblz4-tool file locales libacl1
```

Now as user that will build Poky:
```shell
cd
git clone https://git.yoctoproject.org/poky
cd poky
git checkout -t origin/scarthgap -b my-scarthgap
git branch -v

    master       39de8c6549 selftest: add test_product_match
  * my-scarthgap a39380d9c9 u-boot.inc: Refactor do_* steps into functions that can be overridden

source oe-init-build-env
```
NOTE: In my case I set `DL_DIR = "/opt/builder/downloads"` in `~/poky/build/conf/local.conf` to
have downloads outside Git directory....

I decided to fetch all downloads before build, to make easier backup of everything,
see
https://docs.yoctoproject.org/dev-manual/efficiently-fetching-sources.html#getting-source-files-and-suppressing-the-build for details:

> NOTE: Original manual uses image "core-image-sato" - but it is full GUI appliance (for mobile platform)
> which take lot of space and lot of CPU time to build. Therefore I rather use smaller
> image `core-image-minimal`.


```shell
# it will run around 540 tasks, stores 4.6G in /opt/builder/downloads
# longest one is linux-yocto-6.6.35+git-r0 do_fetch - kernel source
bitbake core-image-minimal --runall=fetch
```

Where `core-image-minimal` is name of Image I plan to build in next step.

Now it is good opportunity to backup `~/poky` before there will be many build
and state files...

And finally build individual image files (but not HDD image - for this exists
`wic` tool) suitable to run directly under QEMU. This task may take even
hours - so it is recommended to run it inside `tmux` or `screen` to avoid
interruption on connection drop.

To build image `core-image-minimal` simply run `bitbake` with its name in
`~/poky/build` directory:

```shell
# will run 4099 tasks in my case
time bitbake core-image-minimal
# warning! llvm-native may take several hours...
```

Native vs. Target:
- you can see that there will be (still) build some GUI packages - however with `native`
  suffix. Native means that it will run on build Host. In our case QEMU is normally build
  with various graphics outputs so it needs support libraries.

# TODO: Run image directly in QEMU

Following: https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html

```shell
# TODO: verify
runqemu kvm serial nographic core-image-minimal
```

WARNING! You should pass "simplified options" first - add image name as last (see `runqemu --help` output)
otherwise `runqemu` could be confused and interpret parameter name as image or filename.

# TODO: build full disk images with Wic

Following: https://docs.yoctoproject.org/dev-manual/wic.html

TODO: 

```shell
# TODO: verify
bitbake wic-tools
wic list-images
wic create qemux86-directdisk -e core-image-minimal
```

# Resources

* official Quickstart: https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html
* `runqemu` wrapper: https://docs.yoctoproject.org/dev-manual/qemu.html
* creating "Partitioned images Using Wic" - creating full disk images
  - https://docs.yoctoproject.org/dev-manual/wic.html
* Configuration syntax: https://docs.yoctoproject.org/bitbake/2.8/bitbake-user-manual/bitbake-user-manual-metadata.html
* FAQ: https://wiki.yoctoproject.org/wiki/Technical_FAQ
