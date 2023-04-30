# ZFS

ZFS is mature filesystem (features similar to more recent BTRFS) that
was originally created for Solaris and later ported to few other systems
(mainly FreeBSD and Linux). 

Despite its nice features and maturity there is one strong controversy: unclear
licensing outcome - therefore Linus admitted that he has no plans to include
it to official Linux kernels. https://www.phoronix.com/news/Linus-Says-No-To-ZFS-Linux

Some core kernel developers even hate ZFS and do absurd things that defy common
sense - restrict export of some functions to GPL only modules:
- https://lore.kernel.org/lkml/20190110182413.GA6932@kroah.com/

> > Sebastian Andrzej Siewior:
> > So btrfs uses `crc32c()` / kernel's crypto API for that and ZFS can't?
> > Well the crypto API is GPL only exported so that won't work. `crc32c()` is
> > `EXPORT_SYMBOL()` so it would work.
> > On the other hand it does not look right to provide a `EXPORT_SYMBOL`
> > wrapper around a GPL only interface…
> 
> Greg Kroah-Hartman:
>
> Yes, the "GPL condom" attempt doesn't work at all.  It's been shot down
> a long time ago in the courts.
> 
> My tolerance for ZFS is pretty non-existant.  Sun explicitly did not
> want their code to work on Linux, so why would we do extra work to get
> their code to work properly?

# ZFS on root

Please note that typical usage for ZFS is software RAID (known as
JBOD - "just bunch of disks"). OS is often installed on traditional
(say ext4 or xfs) filesystem. In such case pool os often called
`tank` because it is used on official manual pages:
- https://docs.oracle.com/cd/E19253-01/819-5461/gaynr/index.html
- https://openzfs.github.io/openzfs-docs/man/8/zpool-create.8.html

On other side you can even use ZFS for OS installation disk. However be
prepared for few quirks.  Only some distributions support ZFS on root filesystem.
-  For example https://xubuntu.org/download/ (tested 22.04 LTS)
See also:
- https://openzfs.github.io/openzfs-docs/Getting%20Started/index.html

# Example Xubuntu installation layout

Fdisk:

```
Disk /dev/sda: 17,95 GiB, 19273465856 bytes, 37643488 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt

Device       Start      End  Sectors  Size Type
/dev/sda1     2048     4095     2048    1M BIOS boot
/dev/sda2     4096  1054719  1050624  513M EFI System
/dev/sda3  1054720  4986879  3932160  1,9G Linux swap
/dev/sda4  4986880  6815743  1828864  893M Solaris boot
/dev/sda5  6815744 37643454 30827711 14,7G Solaris root
```
The `Solaris boot` contains pool `bpool` (Boot pool) and
`Solaris root` contains `rpool` (Root pool)

The dedicated `bpool` is required because GRUB has limited support for ZFS
features - so Boot pool is setup with those limited features only while Root pool
can use all available features without any restrictions.

```
cat /proc/cmdline

BOOT_IMAGE=/BOOT/ubuntu_lp7a5y@/vmlinuz-5.19.0-41-generic \
 root=ZFS=rpool/ROOT/ubuntu_lp7a5y \
 ro quiet splash
```

Pool(s) status:
```bash
 sudo zpool status

  pool: bpool
 state: ONLINE
config:

	NAME                                    STATE     READ WRITE CKSUM
	bpool                                   ONLINE       0     0     0
	  adf95ab8-1f48-b845-868d-eea185083f8e  ONLINE       0     0     0

errors: No known data errors

  pool: rpool
 state: ONLINE
config:

	NAME                                    STATE     READ WRITE CKSUM
	rpool                                   ONLINE       0     0     0
	  fa00daa7-436e-7d41-aec0-f8c75a9f3843  ONLINE       0     0     0

errors: No known data errors
```

Pool list...
```
sudo zfs list

NAME                                               USED  AVAIL     REFER  MOUNTPOINT
bpool                                              279M   425M       96K  /boot
bpool/BOOT                                         278M   425M       96K  none
bpool/BOOT/ubuntu_lp7a5y                           278M   425M      278M  /boot
rpool                                             5.52G  8.52G       96K  /
rpool/ROOT                                        5.52G  8.52G       96K  none
rpool/ROOT/ubuntu_lp7a5y                          5.52G  8.52G     3.92G  /
rpool/ROOT/ubuntu_lp7a5y/srv                        96K  8.52G       96K  /srv
rpool/ROOT/ubuntu_lp7a5y/usr                       224K  8.52G       96K  /usr
rpool/ROOT/ubuntu_lp7a5y/usr/local                 128K  8.52G      128K  /usr/local
rpool/ROOT/ubuntu_lp7a5y/var                      1.60G  8.52G       96K  /var
rpool/ROOT/ubuntu_lp7a5y/var/games                  96K  8.52G       96K  /var/games
rpool/ROOT/ubuntu_lp7a5y/var/lib                  1.60G  8.52G     1.44G  /var/lib
rpool/ROOT/ubuntu_lp7a5y/var/lib/AccountsService   100K  8.52G      100K  /var/lib/AccountsService
rpool/ROOT/ubuntu_lp7a5y/var/lib/NetworkManager    124K  8.52G      124K  /var/lib/NetworkManager
rpool/ROOT/ubuntu_lp7a5y/var/lib/apt               134M  8.52G      134M  /var/lib/apt
rpool/ROOT/ubuntu_lp7a5y/var/lib/dpkg             29.9M  8.52G     29.9M  /var/lib/dpkg
rpool/ROOT/ubuntu_lp7a5y/var/log                     2M  8.52G        2M  /var/log
rpool/ROOT/ubuntu_lp7a5y/var/mail                   96K  8.52G       96K  /var/mail
rpool/ROOT/ubuntu_lp7a5y/var/snap                  628K  8.52G      628K  /var/snap
rpool/ROOT/ubuntu_lp7a5y/var/spool                 112K  8.52G      112K  /var/spool
rpool/ROOT/ubuntu_lp7a5y/var/www                    96K  8.52G       96K  /var/www
rpool/USERDATA                                     696K  8.52G       96K  /
rpool/USERDATA/lxi_alu18m                          488K  8.52G      488K  /home/lxi
rpool/USERDATA/root_alu18m                         112K  8.52G      112K  /root
```

Non-default pool properties:

```
sudo zfs get -r -s local -o name,property,value all bpool
NAME                      PROPERTY              VALUE
bpool                     mountpoint            /boot
bpool                     compression           lz4
bpool                     devices               off
bpool                     canmount              off
bpool                     xattr                 sa
bpool                     acltype               posix
bpool                     relatime              on
bpool/BOOT                mountpoint            none
bpool/BOOT                canmount              off
bpool/BOOT/ubuntu_lp7a5y  mountpoint            /boot

sudo zfs get -r -s local -o name,property,value all rpool
NAME                                              PROPERTY                         VALUE
rpool                                             mountpoint                       /
rpool                                             compression                      lz4
rpool                                             canmount                         off
rpool                                             xattr                            sa
rpool                                             sync                             standard
rpool                                             dnodesize                        auto
rpool                                             acltype                          posix
rpool                                             relatime                         on
rpool/ROOT                                        mountpoint                       none
rpool/ROOT                                        canmount                         off
rpool/ROOT/ubuntu_lp7a5y                          mountpoint                       /
rpool/ROOT/ubuntu_lp7a5y                          com.ubuntu.zsys:bootfs           yes
rpool/ROOT/ubuntu_lp7a5y                          com.ubuntu.zsys:last-used        1682775301
rpool/ROOT/ubuntu_lp7a5y/srv                      com.ubuntu.zsys:bootfs           no
rpool/ROOT/ubuntu_lp7a5y/usr                      canmount                         off
rpool/ROOT/ubuntu_lp7a5y/usr                      com.ubuntu.zsys:bootfs           no
rpool/ROOT/ubuntu_lp7a5y/var                      canmount                         off
rpool/ROOT/ubuntu_lp7a5y/var                      com.ubuntu.zsys:bootfs           no
rpool/USERDATA                                    mountpoint                       /
rpool/USERDATA                                    canmount                         off
rpool/USERDATA/lxi_alu18m                         mountpoint                       /home/lxi
rpool/USERDATA/lxi_alu18m                         canmount                         on
rpool/USERDATA/lxi_alu18m                         com.ubuntu.zsys:bootfs-datasets  rpool/ROOT/ubuntu_lp7a5y
rpool/USERDATA/root_alu18m                        mountpoint                       /root
rpool/USERDATA/root_alu18m                        canmount                         on
rpool/USERDATA/root_alu18m                        com.ubuntu.zsys:bootfs-datasets  rpool/ROOT/ubuntu_lp7a5y
```

# Study

Here are pointers to ZFS I'm currently studying:

- https://askubuntu.com/questions/1444113/what-is-the-purpose-of-an-bpool-partition-in-zfs-and-what-does-it-contain
  - intro questions on `bpool` and `rpool` created on Ubuntu
- https://openzfs.github.io/openzfs-docs/Getting%20Started/index.html
  - official Getting started for various Linux distributions
- https://github.com/kstenerud/ubuntu-server-zfs/blob/master/README.md
  awesome ~~hack~~ (script :-) to setup ZFS root on Ubuntu Server.
- https://web.archive.org/web/20191105043611/https://www.techrepublic.com/article/how-to-manage-zfs-pools-in-ubuntu-19-10/
  - you have to be really patient to render images
- https://wiki.ubuntu.com/ZFS (does not include root-fs installation)
- https://indico.cern.ch/event/320819/contributions/742937/attachments/618989/851638/OpenZFS-HEPIX14.pdf
- https://indico.cern.ch/event/592622/contributions/2582457/attachments/1476293/2287040/HV_Opts_Edinburgh.pdf
- https://papers.freebsd.org/2019/jude-openzfs-everyos.files/jude-openzfs-everyos_2019.pdf
# Important notes

> From Proxmox https://pve.proxmox.com/wiki/ZFS_on_Linux:
>
> If you are experimenting with an installation of Proxmox VE inside
> a VM (Nested Virtualization), don’t use virtio for disks of that VM,
> as they are not supported by ZFS.
> Use IDE or SCSI instead (also works with the virtio SCSI controller type).

Above is not further explained. So avoid using Virtio-Blk (`/dev/vdX` instead of `/dev/sdX` devices) for ZFS...

