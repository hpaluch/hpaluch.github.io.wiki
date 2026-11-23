# How to install Guix System on LUKS

How to install Guix with encrypted root filesystem (with LUKS).

Standard Guix system installer supports only installation to partition but not
to LUKS.  However there is partial guide in official manual:
https://guix.gnu.org/manual/1.5.0/en/html_node/Keyboard-Layout-and-Networking-and-Partitioning.html#Disk-Partitioning

Tested setup:
- LibVirt VM with 64GB Virtio-SCSI disk (I use SCSI instead of BLK to easily reduce later install to bare-metal computer - having
  same `/dev/sdX` device instead of `/dev/vdX`)
- EFI boot
- planned simple CLI target

I used following resources to get it working:
* https://guix.gnu.org/manual/1.5.0/en/html_node/Keyboard-Layout-and-Networking-and-Partitioning.html#Disk-Partitioning

Used installation ISO: `guix-system-install-1.5.0.x86_64-linux.iso`
- in `virt-manager` I selected `Debian 13` as OS, although there is
  choice of `guix-system-1.4` it has some odd behaviour (using VGA emulated
  graphics that screws screen on boot, while VirtIO or QXL or other is fine)
- memory: 8192 MB (or more)
- CPUs: 4 (or more)
- disk size: 64GB or more
- name: `guix-luks`, check `Customize ...`
- add Hardware -> Controller -> SCSI -> VirtIO SCSI
- Overview: change Firmware from `BIOS` to `UEFI`
- on `VirtIO Disk 1` change Disk Bus: to `SCSI`
- click on `Begin Installation`
- it WILL fail because there is no signed boot loader on ISO

To remedy that failure:
* press any key to enter `Boot Manager Menu`
* ENTER on Device Manager -> Secure Boot Configuration -> Attempt Secure Boot -> `[X]`
* press SPACE to deselect it
* press ESC several time to return to main menu
* select and press on `Reset`
* it WILL again fail - because `virt-manager` thought Reset occurred after OS installation 
  so it *removed* installation ISO
* on Info tab select `SATA CDROM 1` and attach again ISO.
* go to Boot Options and check on `SATA CDROM 1`
* on menu click on `Force Reset` - now system should finally boot


Once text installer boot you should:
* Choose the language ... - press ENTER on  `English`
* user arrows to select `United States` and press ENTER
* use arrows to select `Install using the shell based process` and press ENTER

There will appear 2 other important consoles:
- on Ctrl-Alt-F3 Guix installation manual
- on Ctrl-Alt-F2 root console

Recommended:
- setup remote SSH access for easy copy and paste
- I did `echo 'PermitRootLogin yes' >> /etc/ssh/sshd_config`
- following: https://guix.gnu.org/manual/1.5.0/en/html_node/Keyboard-Layout-and-Networking-and-Partitioning.html
- setup root password using `passwd root` (SSHD would not allow empty passwords)
- start SSHD with `herd start ssh-daemon`
- run `ip -4 -br a` to get Target IP address

Now from your client machine connect to target
using `ssh root@IP_OF_TARGET`

Now we will use `fdisk` to create desired layout:
```
Device      Start       End   Sectors  Size Type
/dev/sda1    2048      6143      4096    2M BIOS boot
/dev/sda2    6144    530431    524288  256M EFI System
/dev/sda3  530432 134215679 133685248 63.7G Linux filesystem
```

To do that, run following commands:
```shell
fdisk /dev/sda

g # create GPT partition table
# now create BIOS boot:
n # new
Part No: ENTER for 1
First sector: ENTER (in this case only 2048)
Last sector: +2m
t # toggle id
4 # BIOS boot

n #new partition
Part No: ENTER for 2
First sector: ENTER
Last sector: +256m # if you plan to use only Guix even 128MB is fine, but multiple OS vary
t # toggle id
Part No: 2
1 # EFI System

n # new partition
Part No: ENTER for 3
First sector: ENTER
Last sector: ENTER
# no need to toggle - default Linux filesystem is fine

# final layout:
Device      Start       End   Sectors  Size Type
/dev/sda1    2048      6143      4096    2M BIOS boot        # reserved for future BIOS boot (currently unused)
/dev/sda2    6144    530431    524288  256M EFI System
/dev/sda3  530432 134215679 133685248 63.7G Linux filesystem

# verify and write and quit
v
w # write and quit
```

You can dump partition table with `fdisk -l /dev/sda`

Now format EFI:
```shell
# NOTE: label "EFI-GUIX" will be later referenced from SCM file!
mkfs.vfat -F 32 -n EFI-GUIX /dev/sda2
```

Now prepare LUKS, using guide on
https://guix.gnu.org/manual/1.5.0/en/html_node/Keyboard-Layout-and-Networking-and-Partitioning.html#Disk-Partitioning
:

```shell
# you will be prompted for new password - remember it, otherwise you will loose access!!
cryptsetup luksFormat /dev/sda3
# Note: "the-root-device" will be later referenced in config.scm!
cryptsetup open /dev/sda3 the-root-device
mkfs.ext4 -L my-root /dev/mapper/the-root-device
```

Now we have to mount filesystems (and setup important folders):

```shell
mount /dev/mapper/the-root-device /mnt
mkdir -p /mnt/etc /mnt/boot/efi
mount /dev/sda2 /mnt/boot/efi
df -h /mnt /mnt/boot/efi

Filesystem                Size  Used Avail Use% Mounted on
/dev/mapper/the-root-device 63G  2.1M   60G   1% /mnt
/dev/sda2                 253M   512  253M   1% /mnt/boot/efi
```

Finally save this snippet to `config.scm` and copy it to target
with `scp config.scm root@IP_OF_TARGET:/mnt/etc/config.scm`

```scheme
;; -*- mode: scheme; -*-
;; Guix on LUKS example

(use-modules (gnu) (gnu packages tmux) (gnu packages vim) (gnu packages mc) )
(use-service-modules networking ssh)
(use-package-modules screen ssh)

(operating-system
  (host-name "guix-luks")
  (timezone "Europe/Berlin")
  (locale "en_US.utf8")

  ;; boot in EFI mode
  (bootloader (bootloader-configuration
	      (bootloader grub-efi-bootloader)
	      (targets '("/boot/efi")) ))

  (mapped-devices
    (list (mapped-device
                           (source (uuid "f73fe1a4-a074-4e87-842e-aa3bd2d23560"))
                           (target "the-root-device") ;; <- LUKS creates this unencrypted device name in /dev/mapper
                           (type luks-device-mapping))
     ))

  (file-systems (cons* (file-system
                         (mount-point "/")
                         (device "/dev/mapper/the-root-device") ;; here we map above LUKS decrypted device
                         (type "ext4"))
                       (file-system
                         (mount-point "/boot/efi")
			  ;; label must match that one specified with: mkfs.vfat -n EFI-GUIX ...
                         (device (file-system-label "EFI-GUIX"))
                         (type "vfat"))
                       %base-file-systems))

  ;; This is where user accounts are specified.  The "root"
  ;; account is implicit, and is initially created with the
  ;; empty password.
  (users (cons (user-account
                (name "alice")
                (comment "Bob's sister")
                (group "users")

                ;; Adding the account to the "wheel" group
                ;; makes it a sudoer.  Adding it to "audio"
                ;; and "video" allows the user to play sound
                ;; and access the webcam.
                (supplementary-groups '("wheel"
                                        "audio" "video")))
               %base-user-accounts))

  ;; Globally-installed packages.
  (packages (append (list screen tmux vim mc) %base-packages))

  ;; Add services to the baseline: a DHCP client and an SSH
  ;; server.  You may wish to add an NTP service here.
  (services (append (list (service dhcpcd-service-type)
                          (service openssh-service-type
                                   (openssh-configuration
                                     (openssh openssh-sans-x)
                                     (port-number 22))))
                    %base-services)))
```

Finally run these commands to install Guix on target:
```shell
cd /
herd start cow-store /mnt
guix system init /mnt/etc/config.scm /mnt
```

It should finish without error...

Next unmount target with:
```shell
cd /
umount -lR /mnt
# command below produced "in use" error - because "cow-store" has overlay mount
cryptsetup close the-root-device
```

And issue `reboot` command to reboot to installed system.

# Entering LUKS password once

WARNING!

If you have too old Guix (stock 1.5.0 without updates) it will ask you for LUKS
password 2 times:

1. for GRUB
2. for root filesystem

That's expected for Guix System 1.5.0 (standard ISO install) or older - in that
case there exists workaround described on:

* https://guix.gnu.org/manual/1.5.0/en/html_node/Bootloader-Configuration.html
* https://merrick.luois.me/posts/guix-avoid-entering-luks-passphrase-twice

However recent Guix should is able to do it automatically as described
on https://guix.gnu.org/manual/devel/en/html_node/Bootloader-Configuration.html#Automatic-LUKS-Master-Key-Passing
I have verified that it works automatically for:

```shell
$ guix system -V | head -1

guix system (GNU Guix) 1.5.0-7.5ceffb6
```

Related commit is: b90597b98d46767207a0e92a84fb39c344472b69
- try: https://codeberg.org/guix/guix/commit/b90597b98d46767207a0e92a84fb39c344472b69 but there
  is such rate-limit that it is unlikely that Codeberg will show you web page...


If interested, some details (because GRUB passed key in temporary file `/etc/luks_script`) 
are also there:
* https://issues.guix.gnu.org/81173
* https://issues.guix.gnu.org/66746

# Finalizing installation (after reboot)

On installed system you can:

* login locally as `root` without password - you should set root's password with `passwd root` immediately!
* set password to `alice` user with `passwd alice` and then login as `alice` remotely via SSH
To halt system simply run `halt` as root
