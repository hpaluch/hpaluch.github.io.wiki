# Gentoo setup

Here are my terse instructions for Gentoo setup. Please note that they are
not complete, because I often use multi-boot configurations and two systems (build system
on Azure, and target bare-metal system at home)...

I always use this profile:
- OpenRC (no systemd allowed)
- Desktop (plan to play with Wayland and X is fallback)

Generally I follow:
- https://wiki.gentoo.org/wiki/Handbook:AMD64/Full/Installation

I currently use Desktop+OpenRC. Typically
I look to this mirror for Stage3 tarball:
- http://ftp.linux.cz/pub/linux/gentoo/releases/amd64/autobuilds/current-stage3-amd64-desktop-openrc/


NOTE: I use two machines:
1. Build machine: Azure VM running stock Debian 12 - I made future chroot simple as directory
   called `/srv/gentoo-intel` Using Size: `Standard_E4s_v5`. In your case ensure
   that you use same Family of CPU (Intel or AMD) as will be on Target machine.
   For AMD you can use `Standard_E4as_v5` (there has to be `a` letter for AMD)
2. Target machine: local Zotac PC, currently with external USB disk, where I have btrfs partition
   with subvolume - BTRFS mounted as `/mnt/gentoo-btrfs`, chroot path with subvolume
   is `/mnt/gentoo-btrfs/ZOTAC-WL` (`WL` is shortcut for Wayland)


I download to parent-dir of future boostrap, for example:
```shell
curl -fLO https://ftp.linux.cz/pub/linux/gentoo/releases/amd64/autobuilds/current-stage3-amd64-desktop-openrc/stage3-amd64-desktop-openrc-20231224T164659Z.tar.xz
```

Inside future chroot I use standard command to unpack:
```shell
# CWD is in future chroot
tar xpvf ../stage3-*.tar.xz --xattrs-include='*.*' --numeric-owner
```
Required copies:
```shell
# CWD in future chroot
mkdir -p etc/portage/repos.conf
cp usr/share/portage/config/repos.conf etc/portage/repos.conf/gentoo.conf
cp -d /etc/resolv.conf etc
```

Now here is my `etc/portage/package.use/custom` common for all deployments
where I plan to use Wayland with Sway:
```
# /etc/portage/package.use/custom

# Custom USE flags per app
app-text/ghostscript-gpl -dbus 
app-arch/cpio  -nls                                         
app-editors/vim -X -acl -crypt -sound

# required to install sway/wayland
>=gui-apps/swaybg-1.2.0 gdk-pixbuf
# required for Wayland
sys-auth/seatd server
# ensure that Firefox really uses Wayland
www-client/firefox -X pulseaudio openh264
# required to build firefox
>=media-libs/libvpx-1.13.1 postproc
>=media-plugins/alsa-plugins-1.2.7.1-r1 pulseaudio
```

And here is common part (for both Azure build host and Target)
of `etc/portage/make.conf`
```
# Temporarily we don't use specific CPU flags
COMMON_FLAGS="-O2 -fno-strict-aliasing"
# other flags keep "as is"

MAKEOPTS="-j4"
USE="vaapi vdpau brotli webp -kde -accessibility -openmp -fortran \
     -qmanifest -imap -pop3 -qtegrity -tftp compress-zstd zstd \
     logrotate wayland kms gles2 vim-syntax lvm lm-sensors contrib \
     layers tray wallpapers -bluetooth -joystick alsa"
VIDEO_CARDS="nouveau intel qxl"
ACCEPT_LICENSE="@FREE @BINARY-REDISTRIBUTABLE"

# It is closest mirror for me - you may need to change it
GENTOO_MIRRORS="http://ftp.fi.muni.cz/pub/linux/gentoo/"

# always build binary packages (useful for example if compiler gets corrupted, etc...)
FEATURES="buildpkg"
# which Binary packages to NOT build:
EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --buildpkg-exclude  'acct-*/* sys-kernel/*-sources virtual/*'"
```

We need to first build 2 cpu utils to later use proper CPU flags for compilers.
- in your chroot prepare script `bind_mounts.sh` with contents:
  ```shell
  #!/bin/bash
  set -xeuo pipefail
  cd `dirname $0`
  mount --types proc /proc `pwd`/proc
  mount --rbind /sys `pwd`/sys
  mount --rbind /dev `pwd`/dev
  mount --bind  /run `pwd`/run
  exit 0
  ```
- and also prepare environment script `init_shell.sh`
  ```shell
  source /etc/profile 
  # change ZOTAC-WL (ZOTAC PC with Wayland) to your environment name
  export PS1="(ZOTAC-WL) ${PS1}"
  ```
- now OUTSIDE chroot run `/PATH_TO_CHROOT/bind_mounts.sh`
- enter chroot: `cd /PATH_TO_CHROOT && chroot `pwd` bash`
- inside chroot run `source /init_shell.sh`

Now fetch portage archives
```shell
# inside chroot
emerge-webrsync
```

Now we have to build 2 CPU feature utilities to prepare intersection of
build flags (common build flags for both Build server and Deploy target).
```shell
# inside chroot
emerge -an app-portage/cpuid2cpuflags app-misc/resolve-march-native
```

Now on both (or all planned servers) run these commands to gather CPU information:

Example for Gentoo target (ZOTAC PC with Celeron):
```shell
# grep  'model name' /proc/cpuinfo | sort -u

model name      : Intel(R) Celeron(R) CPU N3450 @ 1.10GHz

# resolve-march-native

-march=goldmont --param=l1-cache-line-size=64 --param=l1-cache-size=24 --param=l2-cache-size=1024

# cpuid2cpuflags

CPU_FLAGS_X86: aes mmx mmxext pclmul popcnt rdrand sha sse sse2 sse3 sse4_1 sse4_2 ssse3
```

Example for Gentoo Build server (Azure Size `Standard_E4s_v5` - you have to use E series without `a` because
that is AMD!):
```shell
# grep  'model name' /proc/cpuinfo | sort -u

model name      : Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz

# resolve-march-native

march=icelake-server -mabm -mno-pconfig -mno-pku -mno-sgx -mno-wbnoinvd -mrtm --param=l1-cache-line-size=64 --param=l1-cache-size=48 --param=l2-cache-size=49152

# cpuid2cpuflags

CPU_FLAGS_X86: aes avx avx2 avx512f avx512dq avx512cd avx512bw avx512vl avx512vbmi f16c fma3 mmx mmxext pclmul popcnt rdrand sha sse sse2 sse3 sse4_1 sse4_2 ssse3
```

Now we have to make intersection - in this case it was easy becasue Celeron
is just Subset of Intel Xeon. So in my case I have to add
to `/etc/portage/make.conf` on both machines:
```
COMMON_FLAGS="-O2 -fno-strict-aliasing -march=goldmont -mtune=goldmont"
CPU_FLAGS_X86="aes mmx mmxext pclmul popcnt rdrand sha sse sse2 sse3 sse4_1 sse4_2 ssse3"
```

Here is complete `/etc/portage/make.conf` from Azure build server chroot:
```
# COMMON_FLAGS we intersect Azure intel and ZOTAC
COMMON_FLAGS="-O2 -fno-strict-aliasing -march=goldmont -mtune=goldmont"
CFLAGS="${COMMON_FLAGS}"
CXXFLAGS="${COMMON_FLAGS}"
FCFLAGS="${COMMON_FLAGS}"
FFLAGS="${COMMON_FLAGS}"
CPU_FLAGS_X86="aes mmx mmxext pclmul popcnt rdrand sha sse sse2 sse3 sse4_1 sse4_2 ssse3"

MAKEOPTS="-j4"
USE="vaapi vdpau brotli webp -kde -accessibility -openmp -fortran \
     -qmanifest -imap -pop3 -qtegrity -tftp compress-zstd zstd \
     logrotate wayland kms gles2 vim-syntax lvm lm-sensors contrib \
     layers tray wallpapers -bluetooth -joystick alsa"
VIDEO_CARDS="nouveau intel qxl"
GENTOO_MIRRORS="http://ftp.fi.muni.cz/pub/linux/gentoo/"
ACCEPT_LICENSE="@FREE @BINARY-REDISTRIBUTABLE"
FEATURES="buildpkg"
# Server: which Binary packages to NOT build:
EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --buildpkg-exclude  'acct-*/* sys-kernel/*-sources virtual/*'"
# This sets the language of build output to English.
# Please keep this setting intact when reporting bugs.
LC_MESSAGES=C.utf8
```

Now on build-server we can rebuild world using:
```shell
# in chroot of build server
# around 50 packages will be rebuild
emerge --ask --verbose --update --deep --newuse @world
```

Now we need to publish binary packages on build server
- following https://wiki.gentoo.org/wiki/Binary_package_guide
- on build server install lighttpd:
  ```shell
  # in chroot of build server
  emerge -an www-servers/lighttpd
  ```
- append to `/etc/lighttpd/lighttpd.conf`
  ```
  # in chroot of build server
  # listen to IPv4
  server.bind = "0.0.0.0"
  server.port = "80"
  # enable listing for binary packages...
  server.dir-listing = "enable"
  server.modules += ( "mod_alias" )
  alias.url = ( "/packages" => "/var/cache/binpkgs/" )
  ```
- finally run in chroot of build server:
  ```shell
  /usr/sbin/lighttpd -f /etc/lighttpd/lighttpd.conf
  ```

Now on client Machine do this:
- verify that your Build server is accessible:
  ```shell
  # run on client machine
  curl -fv http://FQDN_OF_BUILD_SERVER/packages/
  ```
- now edit `/etc/portage/binrepos.conf/gentoobinhost.conf` on client
  Chroot and REPLACE `sync-url` with above URL:
  ```
  [gentoobinhost]
  priority = 1
  #sync-uri = https://gentoo.osuosl.org/releases/amd64/binpackages/17.1/x86-64
  sync-uri = http://FQDN_OF_BUILD_SERVER/packages
  ```
- finally append on Client `/etc/portage/make.conf` Client excludes:
  ```
  # Client: do not fetch specified binary packages (use always source)
  EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --usepkg-exclude 'acct-*/* sys-kernel/*-sources virtual/*'"
  ```

- now conditionally rebuild world on Client Chroot
  - notice added `-gk` which will prefer to fetch binary packages if available
  ```shell
  emerge --ask --verbose --update --deep --newuse -gk @world
  ```
- all packages (with exception of those excluded) should be in magenta color with prefix `binary`
- if it looks correctly press Enter to reinstall these packages from build server.



