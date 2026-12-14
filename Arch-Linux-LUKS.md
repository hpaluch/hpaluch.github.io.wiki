# Install ArchLinux on LUKS (FDE)

Learning tutorial - how to install ArchLinux with Full Disk Encryption (FDE).
Tested UEFI mode.

> WARNING!
> LUKS is known to have various performance regressions, see
> https://blog.cloudflare.com/speeding-up-linux-disk-encryption/
> or https://blog.nyman.re/2025/08/18/luks-on-nvme-from-gibs.html

Using ISO `archlinux-2026.12.01-x86_64.iso`

Remote access for installation:
- fortunately `/etc/ssh/sshd_config.d/99-archlinux.conf` already allows Password authentication for root
- so just use `passwd root` to set root's password
- next use `ip -br -4 a` to find IP address of Arch installation
- and connect with `ssh root@IP_OF_ARCH`

I will use GPT partitioning with hybrid BIOS/UEFI boot compatibility (but setup will use UEFI only):

Find your disk:
```shell
$ lsblk -d -o+model

NAME  MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS           MODEL
loop0   7:0    0    1G  1 loop /run/archiso/airootfs 
sr0    11:0    1  1.2G  1 rom  /run/archiso/bootmnt  QEMU DVD-ROM
vda   254:0    0   32G  0 disk
```

In my case it is `/dev/vda` (VM under KVM). Partitioning:
- we will start with: https://wiki.archlinux.org/title/Installation_guide

```shell
fdisk /dev/vda
g # switch to GPT partition table

n # new
ENTER (confirm "1")
ENTER (confirm 1st sector at 2048)
+1m # size for BIOS/GUB
t # toggle ID
4 # set type to BIOS boot

n # new
ENTER (confirm "2")
ENTER (confirm 1st sector at 4096)
+1g # size for EFI
t # toggle ID
1 # set type to EFI

n # new
ENTER (confirm "3")
ENTER (confirm 1st free sector)
ENTER (use all available space)

# Now very important - to make systemd to find LUKS root part automatically we must
# change its type !!!
t # toggle ID
ENTER # partition #3
23 # change to "Linux root (x86-64)" - special type for SYSTEMD!

now press 'p' to print:

Disklabel type: gpt
Disk identifier: 0E125755-30BA-40A5-8F15-748E71F3199E

Device       Start      End  Sectors  Size Type
/dev/vda1     2048     4095     2048    1M BIOS boot
/dev/vda2     4096  2101247  2097152    1G EFI System
/dev/vda3  2101248 67106815 65005568   31G Linux root (x86-64)

v # verfiy - no errors should be there
w # write partition table will also quit fdisk
```

We can format EFI partition with same guide:
```shell
mkfs.vfat -F 32 -n ARCH-EFI /dev/vda2
```

Now to prepare LUKS partition we have to do detour
to different wiki page
- on: https://wiki.archlinux.org/title/Dm-crypt/Device_encryption

I will additionally
- 4KB sector size with `--sector-size 4096`
- disable work-qeueus for read/write with `--perf-no_read_workqueue --perf-no_write_workqueue`
  as recommended by CloudFlare on https://blog.cloudflare.com/speeding-up-linux-disk-encryption/

```shell
cryptsetup luksFormat --type luks2 \
   --sector-size 4096 /dev/vda3

# enter LUKS password twice

cryptsetup --allow-discards --perf-no_read_workqueue --perf-no_write_workqueue --persistent  open /dev/vda3 luks-root

# verify that we use 4KB sectors and all flags:
cryptsetup status luks-root

/dev/mapper/luks-root is active.
  type:    LUKS2
  cipher:  aes-xts-plain64
  keysize: 512 [bits]
  key location: keyring
  device:  /dev/vda3
  sector size:  4096 [bytes]
  offset:  32768 [512-byte units] (16777216 [bytes])
  size:    64972800 [512-byte units] (33266073600 [bytes])
  mode:    read/write
  flags:   discards no_read_workqueue no_write_workqueue
```

Now prepare BTRFS
- another detour to: https://wiki.archlinux.org/title/Btrfs

```shell
mkfs.btrfs -L arch-root -O free-space-tree,skinny-metadata /dev/mapper/luks-root
mount /dev/mapper/luks-root /mnt
btrfs prop set /mnt compression zstd
btrfs su cr /mnt/@root
btrfs su cr /mnt/@home
umount /mnt

# now mount with proper subvolumes:
mount -o compress=zstd:3,subvol=@root /dev/mapper/luks-root /mnt
mkdir /mnt/home
mount -o subvol=@home /dev/mapper/luks-root /mnt/home
```

Check that BTRFS is properly configured:
```shell
$ findmnt -t btrfs

TARGET      SOURCE                        FSTYPE OPTIONS
/mnt        /dev/mapper/luks-root[/@root] btrfs  rw,relatime,compress=zstd:3,discard=async,space_cache=v2,subvolid=256,subvol=/@root
└─/mnt/home /dev/mapper/luks-root[/@home] btrfs  rw,relatime,compress=zstd:3,discard=async,space_cache=v2,subvolid=257,subvol=/@home
```

Mount EFI:
```shell
mkdir /mnt/efi
mount /dev/vda2 /mnt/efi
```

Now we can resume
- from: https://wiki.archlinux.org/title/Installation_guide

```shell
pacstrap -K /mnt base linux linux-firmware
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot -S /mnt
# now in chroot:
ln -s /usr/share/zoneinfo/Europe/Berlin /etc/localtime
hwclock --systohc
sed -i.orig '/#en_US.UTF-8/s/^.//' /etc/locale.gen
locale-gen
echo LANG=en_US.UTF-8 > /etc/locale.conf

# install important stuff:
pacman -S --needed grub dosfstools efibootmgr btrfs-progs
# install essential stuff:
pacman -S --needed mc vim tmux curl less acpid man-db man-pages man-pages-utils
# when installed under KVM as VM:
pacman -S --needed qemu-guest-agent
```

Now tricky stuff - configure ramdisk and grub:
- from https://wiki.archlinux.org/title/Dm-crypt/System_configuration#Unlocking_in_early_userspace
- changed 

And:
```shell
mkinitcpio -P
grub-install --target=x86_64-efi --efi-directory=/efi --bootloader-id=arch /dev/vda
```

Undocumented: I needed to specify LUKS UUID to boot succesfully:
- find your LUKS partition UUID:
  ```shell
  $  lsblk -f | grep LUKS
    `-vda3        crypto_LUKS 2                            eaafec16-e164-45b5-8b27-cf925507f15e  
  ```
- now add to `/etc/default/grub`:
  ```shell
  GRUB_CMDLINE_LINUX_DEFAULT="rd.luks.uuid=eaafec16-e164-45b5-8b27-cf925507f15e"
  GRUB_ENABLE_CRYPTODISK=y
  ```

> WARNING!
>
> Normally `rd.luks.uuid=...` should not be needed thanks to Root partition type
> that tells systemd where find root (or LUKS).
>
> But there is another problem when it is removed: grub insists of passing `root=FSUUID`
> and sd-encrypt behaves chaotically - waiting for root filesystem being available
> which can't happened until LUKS is open - so it fail. So we have 2 options - both bad:
>
> 1. remove `rd.luks.uuid=...` but also remove any `root=...` from generated `/boot/grub/grub.cfg`
>    which is annoying
> 2. keep `rd.luks.uuid=...` which will be processed before `root=...` so it will work properly...
>
> Yes that's ridiculous but that happened to me...

```
# and also genereate grub config!
grub-mkconfig -o /boot/grub/grub.cfg
```

Now configure network 
- choices are on: https://wiki.archlinux.org/title/Network_configuration
- I selected: https://wiki.archlinux.org/title/Dhcpcd
  ```shell
  pacman -S --needed dhcpcd 
  ```

Finalize settings
- from: https://wiki.archlinux.org/title/Installation_guide


```shell
# set password for root
passwd
# setup non-privileged user (example for username "ansible"):
x=ansible && useradd -m $x && passwd $x
```

How to safely reboot:
```shell
Ctrl-D # exit chroot
cd /
umount -lR /mnt
cryptsetup close luks-root

# and finally:
reboot
```

WARNING! You will need to enter FDE password 2 times (until I found correct parameters for sd-encrypt):

1. for GRUB
2. for kernel LUKS

> TODO: I need to find out proper hooks in sd-encrypt to utilize grub's `/etc/luks_script`
> I know that something like this (used by Guix) in `/boot/grub/grub.cfg` should work:
> 
> - original line: `initrd  /@root/boot/initramfs-linux.img`
> - modified line: `initrd newc:/etc/luks_script:(proc)/luks_script /@root/boot/initramfs-linux.img`
>
> with `rd.luks.key=/etc/luks_script` boot arg - but somehow it does not work...


Note: network will not work, yet you need to login as `root` on local console and run:
```shell
systemctl enable --now dhcpcd
systemctl enable --now sshd
```

> The problem is, that while in chroot I know no way how to enable systemd service (it will
> yell that it is not possible under chroot)


You can log remotely via SSH as non-privileged user (`ansible` in my example).
Use `su -` to become root (requires root's password). You can later install
`sudo` or `doas` or whatever wrapper you like.

