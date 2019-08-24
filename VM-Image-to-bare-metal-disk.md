How to quickly convert and write VM image to physical hard drive.

I have lot of VirtualBox images, but my computer has constrained resources (2 cores, 4GB RAM). When using
VirtualBox, only around 1.8GB RAM is available - which is OK for console Linux. But it is too small
to run GUI (this applies unfortunately for both Linux and Windows guests).

However I have few old IDE disks (around 40GB and 80GB in size) and USB to IDE adapter. So I decided to 
convert some of my VMs back to bare metal - using these IDE disks.

# Setup

We will need following software to do this task:
* good image converter to convert `*.vdi` or `*.vmdk` VirtualBox iamges to raw images
* Windows `dd` like utility to write `*.raw` image to physical disk.

## Installing Image converter

I have installed QEMU for Windows which contains handy `qemu-img.exe` utility pretty suitable for this task.
- Download QEMU from: https://qemu.weilnetz.de/w64/ in my case I downloaded: https://qemu.weilnetz.de/w64/qemu-w64-setup-20190815.exe
* install QEMU obvious way (double click on downloaded `qemu-w64-setup-20190815.exe` and confirm everything).

## Installing DD like utility

I decided to use http://hddguru.com/software/HDD-Raw-Copy-Tool/. Download: http://hddguru.com/software/HDD-Raw-Copy-Tool/HDDRawCopy1.10Portable.exe

# Converting Virtual Disk image to physical disk

At first we use `qemu-img.exe` to convert virtual disk to `RAW` disk (which is exactly uncompressed disk image - sector by sector). Here is typical command to do this:

```cmd
d:\APP\qemu\qemu-img.exe convert -p -f vdi -O raw ^
  m:\VirtualMachines\stm32-cubemx-linux\stm32-cubemx-linux-disk001.vdi ^
  m:\M_TEMP\stm32-cubemx-linux.raw
```
Please replace all paths to to fit your case.
Notes on parameters:
- `-p` - show progress
- `-f vdi` - input format. NOTE: use `vmdk` for `*.vmdk` images
- `-O raw` - output format. Must be `RAW` to be later written to Physical disk.

NOTE: You need enough space on your working disk (where will be `*.raw` stored) to 
accommodate complete uncompressed disk image!

Now we can write `*.raw` image to physical image.
- Run `HDDRawCopy1.10Portable.exe`
- double-click on last entry labeled `FILE`
- select your `*.raw` image
- click on `Continue`
- select your target HDD drive - ensure that it is riggt-one !!!
- click on `Continue`
- **double check that Target drive is correct!!!**
- then click on `Start` to write `*.raw` image to physical disk

When done you can try to reboot - press "right" hot-key to select boot menu on BIOS
it is typically:
- F8 (Zotac) 
- F11 (Microstar?)
- F12 (Dell)
And hope to boot your OS from physical disk.

NOTE: Some operating systems (most Windows) are unable to boot from different hardware (you may
need in such case Universal Boot CD (UBCD) - to run `fix_hd` or similar command - untested).

However modern Linux versions (tested Debian9) should boot fine - because initial RAM-disk (initrd) contains
all kernel modules, and root filesystem is typically identified by UUID (which forces kernel to scan all disk
to find the right one). You may need to also edit `/etc/network/interfaces` to correct name of network card, etc...

## Bonus: resizing LVM disks

Typically physical HDD are larger than RAW image - so to fully use them we may need to enlarge partitions.
Here is typical Debian disk layout:
1 - /dev/sdX1 - /boot
2 - /dev/sdX2 - extended partition
3 - /dev/sdX5 - logical LVM partition

I used following command to resize LVM partition and later enlarge swap etc...
* run parted on right disk, in my case `parted /dev/sdc`
* resize extended partition (number 2 in my case) using this `parted` command:
  ```
  resizepart 2
  ```
* when asked for size, type slightly larger size than is your disk - in my case I used:
  ```
  80GB
  ```
* parted will happily truncate that number to fit on disk
* resize logical partition - in my case:
  ```
  resizepart 3
  ```
* again - when asked for size enter slightly larger value than is your disk size.
* then enter `quit` command to quite parted
* now reboot OS to ensure that kernel sees new partitions:
  ```
  init 6
  ```   
* after reboot we need to tell LVM that it can utilise new larger partition - in my case using command:
  ```
  pvresize /dev/sdc5
  ```
* now you can enlarge any of LVM partition you want - for example to addd 8GB to swap:
  ```
  lvextend -L +8G /dev/mapper/my-swap
  ```
* NOTE: you need to deactivate swap (using `swapoff -a`), format new swap using `mkswap /dev/mapper/my-swap`
  and update Swap UUID in your `/etc/fstab` to make it working.

To resize filesystem you may find many resource on Internet. It is very similar (only need to add `resize2fs` or other
correct command).

--hp

