# Guix in Raspberry Pi 4B

It is so far most challenging OS - because there is too little
documentation.

> Status: work in progress

# Trying Cross-build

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

