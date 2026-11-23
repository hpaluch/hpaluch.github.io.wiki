# Guix in Raspberry Pi 4B

It is so far most challenging OS - because there is too little
documentation.

> WARNING!
>
> Guix policy forbids use of non-free firmware (firmware without source code)
> which is ANY firmware on Raspberry Pi So while Guix boots on such platform it
> is realistically usable as (nearly) headless server only...


Yes, it can be done (output from `fastfetch`, package `fastfetch-minimal`):
```
 ..                             `.    pi@raspberrypi-guix
 `--..```..`           `..```..--`    -------------------
   .-:///-:::.       `-:::///:-.      OS: Guix System aarch64
      ````.:::`     `:::.````         Host: Raspberry Pi 4 Model B Rev 1.5
           -//:`    -::-              Kernel: Linux 7.3.4-gnu
            ://:   -::-               Uptime: 1 hour, 31 mins
            `///- .:::`               Packages: 63 (guix-system), 6 (guix-user), 13 (guix-home)
             -+++-:::.                Shell: bash 5.2.37
              :+/:::-                 Display (VG249Q3A): 1920x1080 in 24", 60 Hz [External]
              `-....`                 Terminal: /dev/pts/5
                                      CPU: BCM2711 (4) @ 1.80 GHz
                                      GPU: Broadcom bcm2711-vc5 [Integrated]
                                      Memory: 646.66 MiB / 7.60 GiB (8%)
                                      Swap: Disabled
                                      Disk (/): 5.37 GiB / 57.04 GiB (9%) - ext4
                                      Local IP (eth0): 192.168.0.100/24
                                      Locale: en_US.utf8

```

# Trying Cross-build: image

I decided to use "image" way (and later copy image to SD card) - so I don't need
to access SD card device at build time.

Using:
```shell
# use command below to find template file:

guix locate raspberry-pi-64.tmpl

# file raspberry-pi-64.tmpl is also in  guix sources, under gnu/system/examples folder:

guix system image --system=aarch64-linux ~/raspberry-pi-64.tmpl

# on success it will print path to RAW image
```

> WARNING!
>
> In above `image` mode there are unexpected filesystem labels (mismatch with .tmpl
> * Template `EFI` is `GNU-ESP` in image
> * Template `Guix` is `Guix_image` in image
> Don't ask me, why? I don't know...

Once image is ready, simply `dd` it to your SD card. Remember to also
copy required firmware blobs from any other Linux Distro:

- copied following files from `Fedora-Xfce-Disk-45-20261030.n.0.aarch64.raw` (mounted with
  `losetup -P -f filename.raw`
- in both cases source and target is 1st partition (FAT32 for EFI)

Below is initial filelist:
```
cm2711-rpi-4-b.dtb
bootcode.bin
config.txt
fixup4.dat
overlays/ <= copy whole folder
rpi-u-boot.bin
start4.elf
ubootefi.var
```

That should be enough to properly boot Guix from that SD card...


# Trying Cross-build: mounted SD card

Another way - writing to mounted SD card...
- I decide to not use it (it requires root access, etc...)

Here I have Guix System (SD) and using modified guide from
https://lists.nongnu.org/archive/html/help-guix/2021-11/msg00006.html

```shell
sudo -i bash
guix install dosfstools

# NOTE: /dev/vdb is my SD card passed to LibVirt VM (x86_64)

# NOTE: EFI partition MUST have filesystem with label "EFI"
# and Root partition MUST have filesystem label "Guix"
mkfs.vfat -F32 -n EFI /dev/vdb1
mkfs.ext4 -L Guix /dev/vdb2
mount /dev/vdb2 /mnt
mkdir -p /mnt/boot/efi
mount /dev/vdb1 /mnt/boot/efi
guix system init --system=aarch64-linux /home/ansible/raspberry-pi-64.tmpl /mnt
# above command will warn that Virtio drivers are missing in initrd (because my VM
# uses virtio instead of SD card interface) to skip:
guix system init --system=aarch64-linux --skip-checks /home/ansible/raspberry-pi-64.tmpl /mnt
```
But got error:
```shell
whhile setting up the child process: in phase exec:
 executing `/gnu/store/b83lyndhycrn6z7d716qhp0c3zl4l8rc-guile-3.0.9/bin/guile': No such file or directory

# cause:
guix install file
source ~/.bash_profile
file /gnu/store/b83lyndhycrn6z7d716qhp0c3zl4l8rc-guile-3.0.9/bin/guile

/gnu/store/b83lyndhycrn6z7d716qhp0c3zl4l8rc-guile-3.0.9/bin/guile: \
  ELF 64-bit LSB executable, ARM aarch64, version 1 (SYSV), \
  dynamically linked, interpreter /gnu/store/0mcy4zq0dhdfawn7ffmf4pw31px47hmk-glibc-2.41/lib/ld-linux-aarch64.so.1,\
  for GNU/Linux 3.7.0, stripped
```
So it tries to run ARM64 binary on `x86_64` - but it should be possible to work-around that using
`binfmt_misc`

Some hope - in `maintenance/hydra/data-guix-gnu-org.scm` - modified:
```scheme
            (service qemu-binfmt-service-type
                     (qemu-binfmt-configuration
                      (platforms
                       (lookup-qemu-platforms
                        "arm"
                        "aarch64"
                        ))))
```
Added to service list of my `/etc/config.scm`.

# Native build on RPI 4.b

I have installed openSUSE LEAP 16.0 and Guix on top of it.
(Have to also copy damn `/usr/etc/services` to `/etc/services` to make it
work).

When I tried build with:
```shell
$ time guix system image ~/guix/guix/gnu/system/examples/raspberry-pi-64.tmpl
```
After 5 hours (!) I got error:
```
fakeroot, while creating message channels: Permission denied
This may be due to a lack of SYSV IPC support.
fakeroot: error while starting the `faked' daemon.
kill: usage: kill [-s sigspec | -n signum | -sigspec] pid | jobspec ... or kill -l [sigspec]
Backtrace:
           2 (primitive-load "/gnu/store/sg5iga6ik44249r67nz6zskc0l5…")
In gnu/build/image.scm:
    203:4  1 (make-vfat-image #<<partition> size: 41943040 offset: …> …)
In guix/build/utils.scm:
    834:6  0 (invoke "fakeroot" "mkdosfs" "-n" "GNU-ESP" "-C" "/gnu…" …)

guix/build/utils.scm:834:6: In procedure invoke:
ERROR:
  1. &invoke-error:
      program: "fakeroot"
      arguments: ("mkdosfs" "-n" "GNU-ESP" "-C" "/gnu/store/44smlk9ks4b6qi3md2wvnmwp4q302dzf-partition.img" "-F" "16" "40960" "-S" "512")
      exit-status: 1
```
And yes - it was SELinux (LEAP 16.0 uses SELinux by default and Guix has its policy):
```shell
sudo ausearch -m avc
time->Tue Nov 17 13:08:35 2026
type=AVC msg=audit(1794917315.929:258): avc:  denied  { create } for  pid=150357 comm="faked" ipc_key=2022872663  scontext=system_u:system_r:guix_daemon.guix_daemon_t:s0 tcontext=system_u:system_r:guix_daemon.guix_daemon_t:s0 tclass=msgq permissive=0
```

First step:
- switch SELinux to permissive mode, so we can catch all violations (in enforce
  mode we catch only 1st violation because affected program exists prematurely) use any of:
  1. `enforcing=0` boot parameter
  2. change `SELINUX=permissive` in `/etc/selinux/config` and reboot
- note: you should NOT disable SELinux completely because it will perform relabel on next
  reboot once it is enable (which usually takes really lot of time)...
- now try build again - it should finally succeed...

Got this even more weird error:
```
Copying files into the device: set_inode_xattr: No data available while reading attribute "security.selinux" of "tmp-root"
populate_fs2: No data available while copying xattrs on root directory
mke2fs: No data available while populating file system
Backtrace:
           2 (primitive-load "/gnu/store/qcn62nw4062kwcys4rff5cp5y6j…")
In gnu/build/image.scm:
    127:4  1 (make-ext-image #<<partition> size: guess offset: 0 fi…> …)
In guix/build/utils.scm:
    834:6  0 (invoke "fakeroot" "mke2fs" "-t" "ext4" "-d" "tmp-root" …)

guix/build/utils.scm:834:6: In procedure invoke:
ERROR:
  1. &invoke-error:
      program: "fakeroot"
      arguments: ("mke2fs" "-t" "ext4" "-d" "tmp-root" "-L" "Guix_image" "-U" "38af4c98-f41e-5ce6-3933-d02438af4c98" "-E" "root_owner=0:0,lazy_itable_init=1,lazy_journal_init=1" "-O" "^metadata_csum,^64bit" "/gnu/store/gwlxda32z63nxjh58pvcccwhmcdb6d91-partition.img" "2954537k")
      exit-status: 1
      term-signal: #f
      stop-signal: #f
environment variable `PATH' set to `/gnu/store/41sjkk7a71994i3nc2zzj4qd4m32dim6-e2fsprogs-1.47.2/bin:/gnu/store/41sjkk7a71994i3nc2zzj4qd4m32dim6-e2fsprogs-1.47.2/sbin:/gnu/store/i2jhsa1knwmkaj9b5jl2yvr7ammzmbx4-fakeroot-1.38/bin'
installing bootloader...
```

Solution:
- first we need to install `audit2allow` using:
  ```shell
  zypper in policycoreutils-python-utils
  ```


# Using Native build

> WARNING! It is prohibitively slow (taking even day...)...
> My build did not finish yet at all...

We need at least 3 steps:

1. boot Host ARM64 Guix using KVM and software ARM64 (aarch64) emulation, because there
   no full cross-build (`x864_64` to `aarch64`) support
2. use that ARM64 system to build target RPi image and copy it SD card
3. use any other ARM64 Linux image (for example Fedora) to copy binary
   closed source blobs (missing on Guix due its freedom policy) to boot partition
   of SD card...

> WARNING!
>
> When I tried to cross-build ARM64 image on `x86_64` Guix I got following
> fatal error:
> ```shell
> $ guix system image ~/src/guix/gnu/system/examples/raspberry-pi-64.tmpl
> guix system: error: package linux-libre-arm64-generic@7.2.11 does not support x86_64-linux
> ```
>
> So I expect that we really need ARM64 VM to build ARM64 target (no cross-build supported yet).

# Step1: Run Guix/aarch64 under QEMU ARM emulation

My Host OS is openSUSE LEAP 16.0 with LibVirt and `virt-manager`

First download disk image of Guix/aarch64, for example using:
```shell
sudo mdir -p /opt/iso/aarch64
sudo chown `id -un` /opt/iso/aarch64
cd /opt/iso/aarch64/
curl -fLO https://ftp.fau.de/gnu/guix/guix-system-vm-image-1.5.0.aarch64-linux.qcow2
# TODO: Verify signature.
```

Copy above qcow2 to Expected LibVirt location:
```shell
sudo cp guix-system-vm-image-1.5.0.aarch64-linux.qcow2 /var/lib/libvirt/images/guix-aarch64.qcow2
```

Now run `virt-manager` and:
- click on `Create a new Virtual Machine`
- select:
  - Import Existing disk image
  - Architecture options: `aarch64`,  Machine type: `virt`
- click on Forward
- in Provide Existing Storage path
  - click on Browse...
  - select pool `default`
  - select our `guix-aarch64.qcow2` (click on Refresh icon if it is not there)
  - in Choose operating system find latest `Guix version` - or use Debian if there is no Guix
- now you can use defaults and boot VM
- because it uses software emulation it will take time to boot
- you can login as user `guest` or user `root` without password

Problems:
* there is no SSHd server enabled (you can use `virsh console VMNAME` to have logging console)
* there is quite stupid option in `/etc/config.scm` to always do `guix pull` from latest
  `master` on each reconfigure - which takes vast amount of time.

After a bit of tweaking I ended up with this `/etc/config.scm`:
```scheme
;; -*- mode: scheme; -*-
;; This is an operating system configuration for a VM image.
;; Modify it as you see fit and instantiate the changes by running:
;;
;;   guix system reconfigure /etc/config.scm
;;

(use-modules (gnu)
             (guix)
             (srfi srfi-1)
             (ice-9 match)
             (guix channels)
             (gnu system image))
(use-service-modules desktop mcron networking spice ssh xorg sddm)
(use-package-modules bootloaders fonts
                     package-management xdisorg xorg)

(define vm-image-motd (plain-file "motd" "
\x1b[1;37mThis is the GNU system.  Welcome!\x1b[0m

This instance of Guix is a template for virtualized environments.
You can reconfigure the whole system by adjusting /etc/config.scm
and running:

  guix system reconfigure /etc/config.scm

Run '\x1b[1;37minfo guix\x1b[0m' to browse documentation.

\x1b[1;33mConsider setting a password for the 'root' and 'guest' \
accounts.\x1b[0m
"))

(operating-system
  (host-name "gnu")
  (timezone "Etc/UTC")
  (locale "en_US.utf8")
  (keyboard-layout (keyboard-layout "us" "altgr-intl"))

  ;; Label for the GRUB boot menu.
  (label (string-append "GNU Guix "
                        (or (getenv "GUIX_DISPLAYED_VERSION")
                            (package-version guix))))

  (firmware '())

  ;; On AArch64, support SCSI CDROMs and HDs.
  (initrd-modules (cons* "sd_mod" "sr_mod"
                         %base-initrd-modules))

  (bootloader
    (bootloader-configuration
      (bootloader grub-efi-bootloader)
      (targets '("/boot/efi"))
      (terminal-outputs '(console))))
  (file-systems (cons* (file-system
                         (mount-point "/")
                         (device (file-system-label root-label))
                         (type "ext4"))
                       (file-system
                         (mount-point "/boot/efi")
                         (device (file-system-label "GNU-ESP"))
                         (type "vfat"))
                       %base-file-systems))

  (users (cons (user-account
                (name "guest")
                (comment "GNU Guix Live")
                (password "")           ;no password
                (group "users")
                (supplementary-groups '("wheel" "netdev"
                                        "audio" "video")))
               %base-user-accounts))

  ;; Our /etc/sudoers file.  Since 'guest' initially has an empty password,
  ;; allow for password-less sudo.
  (sudoers-file (plain-file "sudoers" "\
root ALL=(ALL) ALL
%wheel ALL=NOPASSWD: ALL\n"))

  (pam-services
   ;; Explicitly allow for empty passwords.
   (base-pam-services #:allow-empty-passwords? #t))

  (packages %base-packages)

  (services
   (cons*
                 ;; Uncomment the line below to add an SSH server.
                 (service openssh-service-type)
                 ;; Use the DHCP client service rather than NetworkManager.
                 (service dhcpcd-service-type)
                   (modify-services %base-services
                     (login-service-type config =>
                                         (login-configuration
                                          (inherit config)
                                          (motd vm-image-motd)))

))))
```

To remove GUI and other unnecessary stuff (I just want to boot it later from RPi).

As root (or `sudo -i bash` from `guest` account) we should do:
```shell
guix pull
guix system reconfigure /etc/config.scm
```

And reboot.

After reboot we can try to follow https://issues.guix.gnu.org/48314 and build disk image
using:

```shell
mkdir -p ~/src
cd ~/src
git clone https://git.guix.gnu.org/guix.git
# you can use it without 'sudo -i' but you will have to do 'guix pull' as that user first:
sudo -i guix system image ~/src/guix/gnu/system/examples/raspberry-pi-64.tmpl
```

TODO:
* copying image to SD card

Copying proprietary boot files to SD card:
- I copied following files from `Fedora-Xfce-Disk-45-20261030.n.0.aarch64.raw` (mounted with
  `losetup -P -f filename.raw`
- in both cases source and target is 1st partition (FAT32 for EFI)

Below is initial filelist:
```
cm2711-rpi-4-b.dtb
bootcode.bin
config.txt
fixup4.dat
overlays/ <= copy whole folder
rpi-u-boot.bin
start4.elf
ubootefi.var
```

