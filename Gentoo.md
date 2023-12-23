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

# Favorite packages

here are my favorite packages:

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
FEATURES="buildpkg"
# Server: which Binary packages to NOT build:
EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --buildpkg-exclude  'sys-kernel/gentoo-sources virtual/*'"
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


First I have to add these per-package options into `/etc/portage/package.use/custom`:
```
>=gui-apps/swaybg-1.2.0 gdk-pixbuf
# required for Wayland
sys-auth/seatd server
# ensure that Firefox really uses Wayland
www-client/firefox -X
```


Optional: Terminus monospace font:
```shell
emerge -an media-fonts/terminus-font
```

Here is what I did:
```shell
# Sway is compositor ("X-Server" replacement)
emerge -an gui-wm/sway
# this terminal is directly mentioned in /etc/sway/config
emerge -an gui-apps/foot
# this menu generator is used by Sway
emerge -an x11-misc/dmenu
```

But before running it you need "seat management library" (in case of OpenRC instead
of systemd). Following: https://wiki.gentoo.org/wiki/Seatd

First enable `server` feature by adding to `/etc/portage/package.use/custom`:
```
# required for Wayland
sys-auth/seatd server
```

Then run (WITHOUT `-n`!):
```shell
emerge -a sys-auth/seatd
```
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

To change font in Foot terminal to Terminus (if you installed it) you can
uncomment add to `/etc/xdg/foot/foot.ini`:
```
font=Terminus:size=12
```
- just exiting and opening terminal again (with Logo+ENTER key) should be enough to
  apply this new setting.


# Firefox for Wayland

Firefox:
- NOTE: It is possible to use binary package `firefox-bin` to avoid time-consuming compile
- but we will build it from sources for fun...
- official guide: https://wiki.gentoo.org/wiki/Firefox


Here are my `USE` flags in `/etc/portage/make.conf`:
```make
USE="-openmp -fortran -qmanifest -imap -pop3 -qtegrity -tftp -multilib compress-zstd zstd logrotate wayland kms gles2 vim-syntax lvm lm-sensors contrib layers tray wallpapers -bluetooth -joystick"
```
Here are per-package flags in `/etc/portage/package.use/custom`
```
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
- `media-gfx/imagemagick` image convertor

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

