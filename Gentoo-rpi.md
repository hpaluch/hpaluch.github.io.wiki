# Gentoo on Raspberry PI

Tested on Raspberry PI 1.b

There are actually 3 ways how to run and build Gentoo on Raspberry PI:

1. Run builds natively on RPi
2. Use chroot with qemu-user-arm (QEMU that will emulate ARM for running ELF
   binaries using binfmt-misc kernel support. It is similar approach as
   for legendary Nokia "scratchbox" (remains are on scratchbox.org).
3. Crossdev package - crossbuilding ARM on amd64 Host machine to directory
   under `/usr/ARM_ARCH_NAME`


Variant 1 is theoretically most reliable but prohibitively slow and also now
quite impossible because current compilers require excessive amount of memory
(my RPi 1.b has only 512MB RAM - reduced when GPU is used and 1 core at 700
MHz). So basically any C++ project with enabled LTO (Link time optimizations)
will exhaust all memory.  Without LTO it could be barely better (older
compilers optimized code on single module boundary only so it was not that
memory hungry as LTO). Also SD card with its very slow I/O speed will not help.

Variant 2 is moderately slow but convenient (because many packages have issues
with cross-building). Bug some sandboxes must be disabled in `/etc/portage/make.conf` to make
qemu work properly.  See
https://wiki.gentoo.org/wiki/Embedded_Handbook/General/Compiling_with_QEMU_user_chroot#Portage_configuration

Variant 3 is fastest (because compiler runs at native Host speeds) but most
tricky - not all packages can be cross-build without issues (GNU Autoconf is
very hostile to that - because it compiles and **runs** C program - where later
is not possible on cross-compilation)


# Setup

You should always start on https://wiki.gentoo.org/wiki/Raspberry_Pi/Installation to
find what ARM version you have. In my case (RPi 1.B) it is `armv6j-unknown-linux-gnueabihf`.
(`hf` means "hard-float" - that such ARM CPU has hardware support for floating-point math).

Originally I tried `QEMU User Chroot setup` which is described
on:
- https://wiki.gentoo.org/wiki/Embedded_Handbook/General/Compiling_with_QEMU_user_chroot
- https://wiki.gentoo.org/wiki/Raspberry_Pi/Installation


But I found it very slow (configure script and/or Python is terribly slow under qemu-arm (user)).

So I'm  now testing variant 3:
- following: https://wiki.gentoo.org/wiki/Crossdev

```shell
# running on amd 64 Host:
emerge --ask sys-devel/crossdev
emerge -an app-eselect/eselect-repository 
# `crossdev` here is automatically selected as default cross-build repo:
eselect repository create crossdev 
# command below will take lot of time
crossdev -S -t armv6j-unknown-linux-gnueabihf
# I already downloaded stage3 tarball:
tar xpvf /mnt/gentoo-rpi/stage3-armv6j_hardfp-openrc-20250312T233353Z.tar.xz -C /usr/armv6j-unknown-linux-gnueabihf  --exclude=dev --skip-old-files
```

Basic benchmark - building `app-editor/vim`:
- QEMU user chroot: 18 minutes (despite 5 parallel jobs, 6 host cores).
- crossdev: 1.5 minute (!)
