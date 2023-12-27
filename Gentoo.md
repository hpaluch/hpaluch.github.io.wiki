# Gentoo notes

Gentoo is legendary Linux where it is possible to easily build (and rebuild) complete
system from sources with fine tunings.

Example scenarios:
- real freedom: you may use OpenRC instead of SystemD
- build binaries without X and/or without IPv6 (or any other significant options)
- good playground for emerging technologies (Wayland)

Installation guide is on:
- https://wiki.gentoo.org/wiki/Special:MyLanguage/Handbook:X86

# Emerge basics

Emerge is central tool (using "Portage" virtual packase) to build and manage packages.

Typical workflow:
- search for package
  ```shell
  emerge -s ncdu
  ```
- pretend install (dry-run)
  ```shell
  emerge -p sys-fs/ncdu
  ```
- now really build with Ask (-a) and do not rebuild (-n) already installed package:
  ```shell
  # must be run as root
  emerge -an sys-fs/ncdu
  ```

It is recommende dot install gentoolkit that contains many advanced commands:
```shell
# run as root
emerge -an app-portage/gentoolkit
```

Now there are several useful commands:
```shell
# find to what package file belongs:
equery -b /usr/bin/ncdu
# list installed packages matching ncdu
equery l ncdu
# list all files belonging to package sys-fs/ncdu
equery f sys-fs/ncdu

# find meaning of USE flags cdda
euse -i cdda
```

# Installation notes

Although there is no PDF version of installation manual, there is
"single HTML page" version on: 
- https://wiki.gentoo.org/wiki/Handbook:AMD64/Full/Installation
- tip provided here: https://forums.gentoo.org/viewtopic-t-1086112-start-0.html

# How to make Gentoo manageable

There two important ways how to speed builds or create reusable binary packages (!)

1. To just speed builds you can use `distcc`, see
   - https://wiki.gentoo.org/wiki/Special:MyLanguage/Distcc
   - https://wiki.gentoo.org/wiki/Distcc/Cross-Compiling

2. To be able to build time-consuming package once (for example gcc), you may
   use _binary packages_. For details please see:

   - https://wiki.gentoo.org/wiki/Binary_package_guide

Please note that there are significant constraints when combining both distcc and/or binary
packages from different hosts - thery are described on above guides.

Note: I'm working on setup guide in dedicated wiki page: [[Gentoo setup]].

# Intersecting architectures

I want to make build compatible with these 2 distinct processors from same (AMD) vendor:
1. AMD Athlon(tm) 64 X2 Dual Core Processor 3800+ (my old bare-metal machine)
2. AMD EPYC 7763 64-Core Processor (VM in Azure "Size": `Standard E4as v5 (4 vcpus, 32 GiB memory)` or
   "CLI" Size:  `Standard_E4as_v5`) - If I understand it properly the series with `a` letter
   are using AMD CPUs - so E4as uses AMD 
   EPYC - see https://azure.microsoft.com/en-us/pricing/details/virtual-machines/series/

It may sound easy (saying that K8 is simply subset of EPYC), but there is an catch:
- AMD EPYC dropped 3DNow support (!)

How to get CPU capabilities:
- right after `chroot` (before REBUILD!) install these 2 packages:
  ```shell
  emerge -a app-portage/cpuid2cpuflags app-misc/resolve-march-native
  ```
- and then run 2 commands on each machine:

1. `resolve-march-native`
   - X2: `-march=k8-sse3 -mtune=k8 -mcx16 -mno-tune=k8-sse3 -msahf --param=l1-cache-line-size=64 --param=l1-cache-size=64 --param=l2-cache-size=512`
  - EPYC: `-march=znver3 -mno-mwaitx -mno-pku -mno-wbnoinvd -mshstk --param=l1-cache-line-size=64 --param=l1-cache-size=32 --param=l2-cache-size=512`

2.  `cpuid2cpuflags`
    - X2:   `CPU_FLAGS_X86: 3dnow 3dnowext mmx mmxext sse sse2 sse3`
    - EPYC: `CPU_FLAGS_X86: aes avx avx2 f16c fma3 mmx mmxext pclmul popcnt rdrand sha sse sse2 sse3 sse4_1 sse4_2 sse4a ssse3`

NOTE1: On AMD K8, the `sse3` is called `pni` (to resolve surprise that there is no sse3 in /proc/cpuinfo)

NOTE2: There is no `-mno-=3dnowext` so I did not use it...

Here are my merged flags in `/etc/portage/make.conf`:
```
# COMMON_FLAGS we intersect K8 and EPYC
COMMON_FLAGS="-O2 -pipe -fno-strict-aliasing -march=k8-sse3 -mtune=k8-sse3 -mno-3dnow"

# CPU_FLAGS_X86 we intersect K8 and EPYC - EPYC dropped 3DNow(!) sets...
CPU_FLAGS_X86="mmx mmxext sse sse2 sse3"

# Here are my other options:
AKEOPTS="-j5"
USE="vaapi vdpau brotli webp -kde -accessibility -openmp -fortran -qmanifest -imap -pop3 -qtegrity -tftp -multilib compress-zstd zstd logrotate wayland kms gles2 vim-syntax lvm lm-sensors contrib layers tray wallpapers -bluetooth -joystick"VIDEO_CARDS="nouveau intel qxl"
GENTOO_MIRRORS="http://ftp.fi.muni.cz/pub/linux/gentoo/"
ACCEPT_LICENSE="@FREE @BINARY-REDISTRIBUTABLE"
FEATURES="buildpkg"
# Server: which Binary packages to NOT build:
EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --buildpkg-exclude  'acct-*/* sys-kernel/*-sources virtual/*'"
```

Now you can happily rebuild world with:
```shell
emerge --ask --verbose --update --deep --newuse @world
```

Important resources:

- https://wiki.gentoo.org/wiki/GCC_optimization - list of valid march/mtune options
- https://gcc.gnu.org/onlinedocs/gcc/x86-Options.html
- https://wiki.gentoo.org/wiki/Safe_CFLAGS (contains bird-eye overview of major CPU series)
- https://wiki.gentoo.org/wiki/GCC_optimization
- https://forums.gentoo.org/viewtopic-t-995716-start-0.html


# Favorite packages

Here are my favorite packages:

* app-editors/vim - best editor ever
* app-misc/mc - mature Norton Commander clone
* app-admin/sudo - I get used to it (Debian in the past pushed everyone to use it and
  suddenly they removed it from detail install...)
* app-misc/tmux - virtual consoles (similar to older `screen`)
* sys-fs/ncdu - full-screen disk-usage application with easy navigation and
  delete. NOTE: Use `-x` options to NOT descend into other filesystems (`/proc`, etc...)
* app-admin/sysstat - provides important tools `iostat` and `pidstat`
* sys-apps/smartmontools (for bare-metal to quickly SSDs wear...)


# NVidia support

I have following NVidia card:
```shell
lspci | fgrep VGA

06:00.0 VGA compatible controller: NVIDIA Corporation GT218 [GeForce 210] (rev a2)
```

According to this table https://nouveau.freedesktop.org/CodeNames.html
I need firmware: `NVA8 (GT218)`

In my case I plan to use nouveau (open-source) driver for NVidia.
- following https://wiki.gentoo.org/wiki/Nouveau
- setup proper variables in `/etc/portage/make.conf`:
  ```make
  VIDEO_CARDS="nouveau"
  ACCEPT_LICENSE="@FREE @BINARY-REDISTRIBUTABLE"
  ```
- you may need to rebuild world to build Mesa and other base libraries:
  ```shell
  emerge --ask --changed-use --deep @world
  ```
- install firmware:
  ```shell
  # CHANGED! Guide incorrectly uses sys-firmware/nvidia-firmware which is MASKED!
  emerge --ask sys-kernel/linux-firmware
  ```

WARNING! To properly initialize Console with DRM note this:
- These options must be DISABLED:
  - `CONFIG_DRM_SIMPLEDRM`
  - `CONFIG_SYSFB_SIMPLEFB`
- These options must by ENABLED:
  - `CONFIG_FB`
  - `CONFIG_FB_MODE_HELPERS`
  - `CONFIG_FB_SIMPLE`
Otherwise text console will just freeze without any progress...

# Binary packages

Described here:
- https://wiki.gentoo.org/wiki/Binary_package_guide#Setting_up_a_binary_package_host

To build binary package from already installed package use `quickpkg`, for example:
```shell
quickpkg --include-config y app-misc/mc
ls -l /var/cache/binpkgs/app-misc/mc
```
WARNING! `quickpkg` create packages with wrong permissions. After run
relax permissions using:
```shell
chmod a+rX -R /var/cache/binpkgs
```

To build binary package with every new source simply add to `/etc/portage/make.conf`:
```make
# Server: enable building Binary packages in /var/cache/binpkgs
FEATURES="buildpkg"
# Server: which Binary packages to NOT build:
EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --buildpkg-exclude  'acct-*/* sys-kernel/*-sources virtual/*'"
```

NOTE: Packages are already compressed with `zstd` as default so there is not real need to use
variable `BINPKG_COMPRESS`

Build packages are stored in `/var/cache/binpkgs/`

To make them available to clients we can again follow guide and:
- install web server:
  ```shell
  emerge -an www-servers/lighttpd
  ```
- append to `/etc/lighttpd/lighttpd.conf`
  ```
  # listen to IPv4
  server.bind = "0.0.0.0"
  server.port = "80"
  # enable listing for binary packages...
  server.dir-listing = "enable"
  server.modules += ( "mod_alias" )
  alias.url = ( "/packages" => "/var/cache/binpkgs/" )
  ```
- and start it manually or add it to rc-default...
- if you are using Gentoo in chroot the init script will not work, but you can
  start it manually just by using:
  ```shell
  /usr/sbin/lighttpd -f /etc/lighttpd/lighttpd.conf
  ```

We have to _replace_ `sync-url` instead of using `make.conf`, otherwise emerge
will attempt to sometimes fetch binaries from Official Gentoo server - which 
WILL clash (because they expect systemd).

So in this case edit `/etc/portage/binrepos.conf/gentoobinhost.conf` this way
```ini
[gentoobinhost]
priority = 1
#sync-uri = https://gentoo.osuosl.org/releases/amd64/binpackages/17.1/x86-64
sync-uri = http://YOUR_BINHOST_SERVER/packages
```

Finally we should make exclude list for CLIENT - add this line
to your `/etc/portage/make.conf`:
```
# Client: do not fetch specified binary packages (use always source)
EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --usepkg-exclude  'sys-kernel/gentoo-sources virtual/*'"
```
Notice that this time we used `--usepkg-exclude` instead of `--buildpkg-exclude`


To download and install binary packages only use
switches `-GK` (they will fail if binary package is not available),
or `-gk` that will just build from source if binary package is not available...

Example client command:
```shell
sudo emerge -anGK gui-wm/sway
```
You should see Magenta flags with `binary N` to proceed...

WARNING! Always install same set of packages (with same settings in `/etc/portage/*` on both
Binary Server and Client! I accidentaly installed `media-sound/apulse` on Client
that created unresolvable conflict with `pulseaudio` from Binary Server. I had to
uninstall it on client using:

```shell
emerge -Ca media-sound/apulse
```

# Working ALSA audio

Follow guide from: https://wiki.gentoo.org/wiki/ALSA
For impatient:
```shell
euse -E alsa
emerge --ask --changed-use --deep @world
emerge -an media-sound/alsa-utils
# this will unmute mixer in future (see below)
rc-update add alsasound boot
# CLI mp3 player to test sound
emerge -an media-sound/mpg123
```

Remember to add yourself to `audio` group:
```shell
sudo usermod -G audio -a USERNAME
```

To verify that your card was found try this command:
```shell
alsactl info

#
# Sound card
#
- card: 0
  id: NVidia
  name: HDA NVidia
  longname: HDA NVidia at 0xfccf0000 irq 21
  driver_name: HDA-Intel
  mixer_name: Realtek ALC883
  components: HDA:10ec0883,14627250,00100002
  controls_count: 47
  pcm:
...
```

Now there is last trick - ALSA by default MUTES audio output.

First use full screen AP to unmute Master PCM output:
```shell
alsamixer -c 0
```
- warning! without `-c 0` it can connect to PulseAudio daemon (that is often run on background
  when using Wayland or X)
- ensure that there is proper card name, in my case `HDA NVidia`
- select `Master` knob using Left/Right arrows
- press `M` to un-mute output (the `MM` should change to `OO`)
- increse volume
- on other console start `mpg123` or another audio program

Now save Mixer settings:
```shell
sudo /etc/init.d/alsasound save
```

This should be also enough for Firefox to play sound.


# Wayland

Gentoo is ideal for experiments - including Wayland.
Official guide is at: https://wiki.gentoo.org/wiki/Wayland
You should have working DRM (see above section).

Here is interesting list of Wayland applications:
- https://github.com/natpen/awesome-wayland

NOTE: It is work in progress. Not sure I should use EGL (supported by NVidia):
- package `gui-libs/egl-wayland`
- forum: https://forums.gentoo.org/viewtopic-p-8695292.html?sid=36e6c2f30cc7f3cc5717744d2a671ded
Or rather not?
- forum: https://forums.gentoo.org/viewtopic-t-1046976-start-0.html
  >  but usually EGL disables full OpenGL.
- here is about Nidia (Proprietary - not nouveau)
  on Fedora https://mastransky.wordpress.com/2023/01/31/firefox-va-api-and-nvidia-on-fedora-37/
  > Thanks to nvidia-vaapi-driver by Stephen “elFarto” Firefox may directly decode video on NVIDIA hardware.
  > The driver translates VA-API calls from Firefox to VPDAU used by NVIDIA.

First I have to add these per-package options into `/etc/portage/package.use/custom`:
```
>=gui-apps/swaybg-1.2.0 gdk-pixbuf
# required for Wayland
sys-auth/seatd server
```

Here is what I did:
```shell
# Sway is compositor ("X-Server" replacement)
emerge -an gui-wm/sway sys-auth/seatd
# this terminal is directly mentioned in /etc/sway/config
emerge -an gui-apps/foot
# this menu generator is used by Sway
emerge -an x11-misc/dmenu
# nice SysTray (found on Fedora)
emerge -an gui-apps/waybar
```

NOTE: For Waybar there are many feature related flags, I use 
these in `/etc/portage/package.use/custom`
```
gui-apps/waybar pulseuadio network evdev experimental
```

NOTE: waybar 0.9.22 requires this in `/etc/portage/package.use/custom`:
```
# required by waybar
>=dev-libs/libdbusmenu-16.04.0-r2 gtk3
```

Optional: Terminus monospace font:
```shell
emerge -an media-fonts/terminus-font
```

After emerge I recommend to enable waybar - edit section `bar` in  `/etc/sway/config` this way:
```
# from Fedora /usr/share/sway/config.d/90-bar.conf
# Requires: waybar
bar {
    position top
    swaybar_command waybar
}
```

But before running it you need "seat management library" (in case of OpenRC instead
of systemd). Following: https://wiki.gentoo.org/wiki/Seatd

Enable and start service:
```shell
rc-update add seatd default
rc-service seatd start
```
Finally you have to add yourself to these groups:
```shell
usermod -G video,seat -a YOUR_USERNAME
```

Additionally create `XDG_RUNTIME_DIR` variable - append to your `~/.bashrc`:
```shell
# required by Sway/Wayland
# modified version from: https://github.com/swaywm/sway/issues/7202
export XDG_RUNTIME_DIR="$HOME/.runtime-$USER"

[ -d "$XDG_RUNTIME_DIR" ] || {
        mkdir -p "$XDG_RUNTIME_DIR"
        chmod 0700 "$XDG_RUNTIME_DIR"
}
```

Congratulation! Now relogin and run `sway` you should see plain screen with simple bar...

Basic commands:
- most commands start with "Left Windows Key" also "Logo" key (Mod4)
- press Logo+ENTER to run new `foot` terminal
- press Logo+d to show menu with all commands from `/usr/bin/` (the menu is no right top)
  - use Left and Right arrow to scroll through all commands
  - use ENTER to run such command
  - use ESC to leave this menu
- if you run more than one application they will Tile (no overlay) - like original
  Xerox Windows system.
- you can use Logo+(h,j,k,l) to switch focus (like Vim keys)
- you can use Logo+NUMBER to switch workspaces - number is at top-left corner...
- finally use Logo+SHIFT+e to Exit Sway (you will be prompted on Status bar for confirmation)

Or another workflow:
- change Windows layout:
  - Logo+S (stacking) - there is vertical list (stack) of Windows on Top, you can
    select other window using Logo+Up, or Logo-Down according to that vertical list
  - Logo+W (tabbed) - there is horizontal list (tabs) of Windows on Top, you can
    select other Window using Logo+Left or Logo+Right according to that horizontal list
  - Logo+E - "toggle split" - you will see all Windows tiled - you can just press Logo-E again
    to toggle Horizontal tiling or Vertical Tiling
- Resize mode:
  - useful only in Tile modes (Logo+E)
  - press Logo-R to enter resize mode (there will be "Resize" keyword shown on top-left)
  - now you can Resize active Window with Arrows

To change font in Foot terminal to Terminus (if you installed it) you can
uncomment add to `/etc/xdg/foot/foot.ini`:
```
font=Terminus:size=12
```
- just exiting and opening terminal again (with Logo+ENTER key) should be enough to
  apply this new setting.


To study:
- hello world Wayland app (not yet tested):
  - https://github.com/emersion/hello-wayland
- https://gitlab.freedesktop.org/wayland/wayland/-/issues/159

# Wayland taking screenshot

You need up to 2 tools as described on:
- https://jolyonbrown.com/post/sway-screenshots/
- `slurp` to get screen dimensions
- `grim` to take screenshot
To install both try this:
```shell
emerge -an gui-apps/slurp gui-apps/grim
```

While Sway is running you can just try:
```shell
mkdir -p ~/Pictures
cd ~/Pictures
grim -c
```
It will create timestamped image ending with `.png` in current directory...



# Firefox for Wayland

Firefox:
- NOTE: It is possible to use binary package `firefox-bin` to avoid time-consuming compile
- but we will build it from sources for fun...
- official guide: https://wiki.gentoo.org/wiki/Firefox


Here are my `USE` flags in `/etc/portage/make.conf`:
```make
USE="-openmp -fortran -qmanifest -imap -pop3 -qtegrity -tftp -multilib compress-zstd zstd logrotate wayland kms gles2 vim-syntax lvm lm-sensors contrib layers tray wallpapers -bluetooth -joystick"
```
Append per-package flags to `/etc/portage/package.use/custom`
```
# ensure that Firefox really uses Wayland
www-client/firefox -X
# Custom USE flags per app
app-text/ghostscript-gpl -dbus
app-arch/cpio  -nls
app-editors/vim -X -acl -crypt -sound
>=gui-apps/swaybg-1.2.0 gdk-pixbuf
# required for Wayland
sys-auth/seatd server
```

Adding shortcut to Firefox:
- first create directory: `mkdir -p /etc/sway/config.d`
- now create file `/etc/sway/config.d/firefox` with contents:
  ```
  bindsym Ctrl+F12 exec /usr/bin/firefox
  ```
- and run `sway`...

# My favorite GUI packages

Here is my list:
- `app-text/evince` PDF viewer (but has some gnome dependencies)
- `www-client/firefox` Firefox build from source
- `media-video/vlc` multimedia player
- `media-gfx/gthumb` image viewer (dependencies in Gnome libraries)
- `media-gfx/imagemagick` image converter

NOTE: For gthumb, to avoid building lot of not needed deps
-  add to `/etc/portage/package.use/custom`:
   ```shell
   # cdr has lots of dependencies - disabled
   media-gfx/gthumb -cdr
   ```
- and build with: `emerge -an gthumb`

NOTE: For ImageMagick:  To use Microsoft fonts you have
to:
- add license `MSttfEULA` to `/etc/portage/make.conf`:
  ```shell
  ACCEPT_LICENSE="@FREE @BINARY-REDISTRIBUTABLE MSttfEULA"
  ```
- and I appended these flags to `USE` in `/etc/portage/make.conf`:
  ```shell
  USE="... fontconfig corefonts tahoma"
  ```
- and finally install using:
  ```shell
  emerge -an media-gfx/imagemagick
  ```


VLC warning:
- found issue - conflicts on ffmpeg, version
- because there is in `/var/db/repos/gentoo/media-video/vlc/vlc-3.0.18-r3.ebuild`
  ```
  # <ffmpeg-5 dep for USE="ffmpeg vaapi" for bug #864721
  RDEPEND="
    ffmpeg? ( >=media-video/ffmpeg-3.1.3:=[postproc,vaapi?,vdpau?] )
    vaapi? (
           <media-video/ffmpeg-5
           media-libs/libva:=[drm(+),wayland?,X?]
    )
    "
  ```
- while  up-to-date ffmpeg is 6 (try `equery m media-video/ffmpeg`)


KeePass problem (favorite password manager written in .NET).
- There is circular dependency reported on:
  ```shell
  emerge -an app-admin/keepass
  ```
- there is hint using temporarily USE='minimal' for `dev-lang/mono`:
  ```shell
  echo 'dev-lang/mono minimal' >> /etc/portage/package.use/custom
  ```
- And run `emerge` again... - no longer circular dependency error...


# LibreOffice

Homepage here:
- https://wiki.gentoo.org/wiki/LibreOffice

There is again both Source and Binary package. I will use source
to know how much it takes to build...
```shell
emerge -an app-office/libreoffice
```

FYI: on Azure VM `Standard E4as v5 (4 vcpus, 32 GiB memory)`
with `AMD EPYC 7763 64-Core Processor` build took around
170 minutes (little under 3 hours). Dependencies build fast,
most time was spend in libreoffice build.

# Copying kernel configuration

To avoid invoking `make menuconfig` and setting all options again and again you can use
so called "defconfig".

To save your kernel configuration do this:

1. Save your configuration (only non-default options) using:
   ```shell
   make savedefconfig
   ```
2. Backup generated config to safe place and ensure that it ends with `_defconfig`:
   ```shell
   cp defconfig /root/hpgentoo_defconfig
   ```

To restore your configuration:

1. This will reset kernel back to clean source (all configuration lost!)
   ```shell
   make mrproper
   ```
2. Copy your configuration to kernel tree:
   ```shell
   cp /root/hpgentoo_defconfig arch/x86/configs/
   ```

3. Apply your configuration - specify configuration name:
   ```shell
   make hpgentoo_defconfig
   ```

Now continue as usual
```shell
# optional:
make menuconfig
# build and install kernel and modules:
make && make modules_install && make install
```

In my case I need to add `lvm zstd compress-zstd` to `USE=...` in `/etc/portage/make.conf`.

Usually you need dracut for initrd, installing with:
- see https://wiki.gentoo.org/wiki/Dracut
- append `-a` to ask for confirmation of build
- append `-n` to not rebuild already installed package
```shell
emerge -an sys-kernel/dracut
emerge -an sys-fs/e2fsprogs
# WARNING! btrfs need sphinx to generate manual pages
emerge -an sys-fs/btrfs-progs
emerge -an sys-fs/lvm2
```

If you use dracut you need to create Initrd using:
```shell
dracut --kver=MY_KERNEL_VER
```

