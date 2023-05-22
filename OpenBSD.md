# OpenBSD

TODO ...

# Notes on USB pendrive install

When you install OpenBSD from USB pendrive there are two important things:

1. You have to master `.img` image (NOT `.iso`! - it will not boot!), for example
   `install73.img`

2. When you are asked for location of installation sets:

   - you have to answer `disk` (which can be easily overlooked) 
   - then you have to specify disk - usually `sd1` (second "SCSI")
   - then you will be presented with disklabel - there should be only 2 partitions
     - `a` with FFS
     - MSDOS partition
   - select `a` partition
   - now you can continue as usual - the offered path should be fine.
     - confirm installation without signature check.

# Notes on partitioning

You have to manually ensure proper partition align:

1. for recent HDD align on 4KB = 8 sectors - so your partition start
   and partition size should be dividable by 8 (without reminder)
1. for SSD you should align on 1MB = 2048 sectors - so your partition
   start and size should be dividable by 2048 (without reminder)

# Notes on MBR install

If you install OpenBSD to clean disk - without existing loader on MBR - you need to install MBR
boot using:

```bash
fdisk -u wd0
# confirm Yes
```

Otherwise  your BIOS will tell you famous `Missing operating system...`.


# Booting OpenBSD from GPT+BIOS

Officially it is not possible to boot OpenBSD from GPT via BIOS (only EFI supported).
However if you have working Linux + Grub2 installation you can nicely boot it via GRUB.

Setup:

First I installed Proxmox VE (which is basically Debian). It always creates
GPT + EFI partitions - even on BIOS system.

Here is how it looked - I selected ZFS installation of Proxmox VE 7.4-1 and used 500GB of
1TB disk. Here is fdisk output just after Proxmox on ZFS installation:

```
Device       Start        End    Sectors  Size Type
/dev/sda1       34       2047       2014 1007K BIOS boot
/dev/sda2     2048    2099199    2097152    1G EFI System
/dev/sda3  2099200 1048576000 1046476801  499G Solaris /usr & Apple ZFS
```

Then I normally booted OpenBSD 7.2 CD, selected Manual partition and created
both another EFI + OpenBSD main partition (EFI created just to satisfy
installer, we will not use it later). Here is OpenBSD fdisk output:

```
fdisk wd0

Disk: wd0       Usable LBA: 34 to 1953525134 [1953525168 Sectors]
   #: type                                 [       start:         size ]
------------------------------------------------------------------------
   0: BIOS Boot                            [          34:         2014 ]
   1: EFI Sys                              [        2048:      2097152 ]
   2: 6a898cc3-1dd2-11b2-99a6-080020736631 [     2099200:   1046476801 ]
   3: EFI Sys                              [  1048576001:       200000 ]
   4: OpenBSD                              [  1048776001:    200000000 ]
```
Partition 3 should have EF id and partition 4 should have A6 ID (reserved for OpenBSD disklabel)

Then I manually edited disklabel using provided disklabel command, with following layout:

```
#                size           offset  fstype [fsize bsize   cpg]
  a:        179999999       1048776001  4.2BSD   2048 16384 12959 # /
  b:         20000001       1228776000    swap                    # none
  c:       1953525168                0  unused                    
```

And finished installation.

Then under Proxmox VE (Debian) I created this GRUB2 manual menu entry
in `/etc/grub.d/40_custom`
```
#!/bin/sh
exec tail -n +3 $0
# XXX This file provides an easy way to add custom menu entries.  Simply type the
# menu entries you want to add after this comment.  Be careful not to change
# the 'exec tail' line above.
menuentry "OpenBSD" {
	set root='hd0,gpt3'
	insmod ufs2
	insmod bsd
	set root='(hd0,gpt5)'
	kopenbsd -r wd0a /bsd
	boot
}
```
Notes:
- first `set root=hd0,gpt3` is necessary to hint Grub where it can find GRUB modules (otherwise
  `insmod`  will throw confusing error messages) - so `(hd0,gpt3)` is Linux installation with Grub2
- second `set root=(hd0,gpt5)` is pointer to OpenBSD partition where is disklabel
- then just little magic

You have to run `update-grub` in your Linux so `/boot/grub/grub.cfg` is actually updated.
Please ignore plenty of warnings:
```bash
/usr/sbin/grub-probe: \
  warning: Discarding improperly nested partition (hostdisk//dev/sda,gpt5,bsdXX).
```
The `grub-probe` thinks that BSD uses directly partitions without disklabel, which is
true for FreeBSD and NetBSD but OpenBSD - it uses disklabel even on GPT (so only 1 GPT partition
can be used for OpenBSD).

Then reboot and if you are lucky, your OpenBSD OS should start from GPT+BIOS disk :-)

