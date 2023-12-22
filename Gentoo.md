# Gentoo notes

Gentoo is legendary Linux where it is possible to easily build (and rebuild) complete
system from sources with fine tunings.

Example scenarios:
- real freedom: you may use OpenRC instead of SystemD
- build binaries without X and/or without ipv6 (or any other significant options)


Installation guide is on:
- https://wiki.gentoo.org/wiki/Special:MyLanguage/Handbook:X86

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


# Copying kernel configuration

To avoid invoking `make menuconfig` and setting all options again and again you can use
so called "defconfig".

To save your kernel configuration do this:

1. Save your configurtion (only non-default options) using:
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

