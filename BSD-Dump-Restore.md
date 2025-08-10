# BSD dump/restore

> [!WARNING]
> All of this text comes WITHOUT ANY WARRANTY! Use it on your own risk and
> always have reliable backup!

How to clone BSD (tested single disk with FreeBSD, NetBSD and OpenBSD) using
filesystem `dump(8)` and `restore(8)` commands with "traditional"
setup.

"Traditional setup" means:

* BIOS boot mode
* MBR partitioning
* each BSD uses single MBR primary partition with nested partition table called 
  "disklabel" and nested partitions called "slices"
* using UFS (or FFS) filesystem - no ZFS

Backup target: remote NFS server (my good old `Zyxel NSA310`).

# FreeBSD dump/restore

## FreeBSD dump

- Backed-up OS: `14.2-RELEASE-p1`
- Using USB stick with `14.3-RELEASE`

Note: normally `dump(8)` requires filesystem to be unmounted or mounted
read-only. However FreeBSD's `dump(8)` offers backup using snapshots with (-L)
, - so we can backup live system.

First we need to mount NFS volume, easy way to find exported volume name is to use
`showmount(8)` command in my case:

```shell
$ showmount -e 192.168.0.3

Exports list on 192.168.0.3:
/i-data/0e5cf602/nfs/data          192.168.0.0/24 
```

So I have following entry in `/etc/fstab`

```
# custom
192.168.0.3:/i-data/0e5cf602/nfs/data /mnt/nfs nfs      rw,noauto 0 0
```

And mounting NFS with `mount /mnt/nfs`

Preparing target directory:
```shell
mkdir /mnt/nfs/maxtor-200gb-$(date '+%F-%H')
```

Dump partition tables using both `fdisk` and `gpart`:

```shell
fdisk | tee /mnt/nfs/maxtor-200gb-2025-08-10-08/fdisk.txt
fdisk -s | tee /mnt/nfs/maxtor-200gb-2025-08-10-08/fdisk-s.txt
gpart show | tee /mnt/nfs/maxtor-200gb-2025-08-10-08/gpart.txt

gpart backup ada0 | tee /mnt/nfs/maxtor-200gb-2025-08-10-08/gpart-backup-ada0.txt

MBR 4
1 freebsd        64 136314880   [active] 
2    !169 136316928 133120812  
3    !166 269437740 128859348  

gpart backup ada0s1 | tee /mnt/nfs/maxtor-200gb-2025-08-10-08/gpart-backup-ada0s1.txt

BSD 8
1  freebsd-ufs         0 121634816  
2 freebsd-swap 121634816  14680064  
```

Showing shortest output:
```shell
fdisk -s | tee /mnt/nfs/maxtor-200gb-2025-08-10-08/fdisk-s.txt

WARNING: fdisk is deprecated and is not available in FreeBSD 15 or later.
Please use gpart instead.

/dev/ada0: 395136 cyl 16 hd 63 sec
Part        Start        Size Type Flags
   1:          64   136314880 0xa5 0x80
   2:   136316928   133120812 0xa9 0x00
   3:   269437740   128859348 0xa6 0x00

gpart show ada0

=>       63  398297025  ada0  MBR  (190G)
         63          1        - free -  (512B)
         64  136314880     1  freebsd  [active]  (65G)
  136314944       1984        - free -  (992K)
  136316928  133120812     2  !169  (63G)
  269437740  128859348     3  !166  (61G)
```

Where `0xa5` is FreeBSD partition, `0xa9` NetBSD and `0xa6` OpenBSD.

Now we will dump FreeBSD disklabel (so using different target directory specific
for FreeBSD):

```shell
mkdir  /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd
disklabel ada0s1 | tee /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/disklabel-ada0s1.txt

Output:

WARNING: bsdlabel is deprecated and is not available in FreeBSD 15 or later.
Please use gpart instead.

# /dev/ada0s1:
8 partitions:
#          size     offset    fstype   [fsize bsize bps/cpg]
  a:  121634816          0    4.2BSD        0     0     0
  b:   14680064  121634816      swap                    
  c:  136314880          0    unused        0     0     # "raw" part, don't edit
```

Finally we should also backup MBR sector and boot sector of FreeBSD:
```shell
dd if=/dev/ada0 of=/mnt/nfs/maxtor-200gb-2025-08-10-08/mbr.bin count=1
hexdump -C /mnt/nfs/maxtor-200gb-2025-08-10-08/mbr.bin

Output:

....
000000b0  cd 10 ac 84 c0 75 f4 eb  fe 49 6e 76 61 6c 69 64  |.....u...Invalid|
000000c0  20 70 61 72 74 69 74 69  6f 6e 20 74 61 62 6c 65  | partition table|
000000d0  00 45 72 72 6f 72 20 6c  6f 61 64 69 6e 67 20 6f  |.Error loading o|
000000e0  70 65 72 61 74 69 6e 67  20 73 79 73 74 65 6d 00  |perating system.|
000000f0  4d 69 73 73 69 6e 67 20  6f 70 65 72 61 74 69 6e  |Missing operatin|
00000100  67 20 73 79 73 74 65 6d  00 90 90 90 90 90 90 90  |g system........|
00000110  90 90 90 90 90 90 90 90  90 90 90 90 90 90 90 90  |................|
*
000001b0  90 90 90 90 90 90 90 90  90 90 90 90 90 80 80 01  |................|
000001c0  02 00 a5 fe ff ff 40 00  00 00 00 00 20 08 00 fe  |......@..... ...|
000001d0  ff ff a9 fe ff ff 00 08  20 08 2c 43 ef 07 00 fe  |........ .,C....|
000001e0  ff ff a6 fe ff ff 2c 4b  0f 10 d4 3c ae 07 00 00  |......,K...<....|
000001f0  00 00 00 00 00 00 00 00  00 00 00 00 00 00 55 aa  |..............U.|
...
```

Notice 2 important things:
* familiar error messages `Invalid partition table`
* proper magic `0x55aa` at the end of MBR.

Now FreeBSD boot sector:
```shell
dd if=/dev/ada0s1 of=/mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/boot.bin count=1
hexdump -C /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/boot.bin

Output:

00000190  46 0a d0 e3 00 5e 05 28  46 02 77 88 c3 52 65 61  |F....^.(F.w..Rea|
000001a0  64 00 42 6f 6f 74 00 20  65 72 72 6f 72 0d 0a 00  |d.Boot. error...|
000001b0  80 90 90 90 90 90 90 90  90 90 90 90 90 90 00 00  |................|
000001c0  00 00 00 00 00 00 00 00  00 00 00 00 00 00 00 00  |................|
*
000001e0  00 00 00 00 00 00 00 00  00 00 00 00 00 00 80 00  |................|
000001f0  01 00 a5 fe ff ff 00 00  00 00 50 c3 00 00 55 aa  |..........P...U.|
```

Notice different error messages and again proper magic `0x55aa` at then end.


Finally we will dump filesystem using FFS snapshot:

First find where is `/` mounted:
```shell
$ df /

Filesystem   1K-blocks    Used    Avail Capacity  Mounted on
/dev/ada0s1a  58908188 6091308 48104228    11%    /
```

Next run dump in dry-run mode:

```shell
dump -0uaL -f /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/dump-root.bin -S /

  DUMP: Date of this level 0 dump: Sun Aug 10 08:52:20 2025
  DUMP: Date of last level 0 dump: the epoch
  DUMP: Dumping snapshot of /dev/ada0s1a (/) to /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/dump-root.bin
  DUMP: mapping (Pass I) [regular files]
  DUMP: mapping (Pass II) [directories]
  DUMP: estimated 5062243 tape blocks.
```

Now perform dump (without `-S`) - notice that this time we get beyond `Pass II`:

```shell
dump -0uaL -f /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/dump-root.bin /

  DUMP: Date of this level 0 dump: Sun Aug 10 08:53:29 2025
  DUMP: Date of last level 0 dump: the epoch
  DUMP: Dumping snapshot of /dev/ada0s1a (/) to /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/dump-root.bin
  DUMP: mapping (Pass I) [regular files]
  DUMP: mapping (Pass II) [directories]
  DUMP: estimated 5062243 tape blocks.
  DUMP: dumping (Pass III) [directories]
  DUMP: dumping (Pass IV) [regular files]
  DUMP: 82.63% done, finished in 0:01 at Sun Aug 10 08:59:38 2025
  DUMP: DUMP: 5063088 tape blocks on 1 volume
  DUMP: finished in 352 seconds, throughput 14383 KBytes/sec
  DUMP: level 0 dump on Sun Aug 10 08:53:29 2025
  DUMP: Closing /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/dump-root.bin
  DUMP: DUMP IS DONE
```

We should unmount NFS volume before reboot to ensure that all data were written:
```shell
umount /mnt/nfs
```

## FreeBSD restore

Now we will restore FreeBSD on blank disk.

We need bootable media, I strongly recommend using USB stick, because we are
able to remount it read-write and start SSH and other useful tools...

- link: https://download.freebsd.org/releases/amd64/amd64/ISO-IMAGES/14.3/FreeBSD-14.3-RELEASE-amd64-memstick.img.xz

WARNING! We should use exactly same FreeBSD version on boot media as is on
backed up system. However in my case it is not that easy (backed up system is
`14.2-p1`, bootstick is `14.3-RELEASE`). Hopefully it will still work.

Booting from Live media
- please follow my existing guide in [[FreeBSD remote install]]
- once you have working network and SSH access resume on this guide...

Now dangerous stuff - destroy partition table on Restore disk:
```shell
root@:~ # camcontrol devlist

<HL-DT-ST DVDRAM GSA-H12N UL01>    at scbus0 target 0 lun 0 (pass0,cd0)
<ST3320620AS 3.AAK>                at scbus9 target 0 lun 0 (pass1,ada0)
<USB SanDisk 3.2Gen1 1.00>         at scbus28 target 0 lun 0 (pass2,da0)

root@:~ # gpart show ada0

=>       40  625142368  ada0  GPT  (298G)
         40       4056     1  bios-boot  (2.0M)
       4096    1048576     2  efi  (512M)
    1052672  209715200     3  linux-data  (100G)
  210767872   16777216     4  linux-swap  (8.0G)
  227545088  397596672     5  linux-data  (190G)
  625141760        648        - free -  (324K)

root@:~ # gpart destroy -F ada0

ada0 destroyed
```

Create new partition table of type `mbr`
```shell
root@:~ # gpart create -s mbr ada0
ada0 created
root@:~ # gpart show ada0
=>       63  625142385  ada0  MBR  (298G)
         63  625142385        - free -  (298G)
```

Now I should mount target NFS volume with backup:
```shell
root@:~ # showmount -e 192.168.0.3

Exports list on 192.168.0.3:
/i-data/0e5cf602/nfs/data          192.168.0.0/24 

root@:~ # mkdir /mnt/nfs
root@:~ # mount -r -t nfs 192.168.0.3:/i-data/0e5cf602/nfs/data /mnt/nfs
```

Now we have to restore MBR partition table from our backup - most
command were taken from `man gpart`:

```shell
root@:~ # cat /mnt/nfs/maxtor-200gb-2025-08-10-08/gpart.txt 

=>       63  398297025  ada0  MBR  (190G)
         63          1        - free -  (512B)
         64  136314880     1  freebsd  [active]  (65G)
  136314944       1984        - free -  (992K)
  136316928  133120812     2  !169  (63G)
  269437740  128859348     3  !166  (61G)

=>        0  136314880  ada0s1  BSD  (65G)
          0  121634816       1  freebsd-ufs  (58G)
  121634816   14680064       2  freebsd-swap  (7.0G)

root@:~ # gpart add -t freebsd -b 64 -s 136314880 ada0

ada0s1 added

root@:~ # gpart set -a active -i 1 ada0

# NOTE: must use '/boot/mbr' NOT '/boot/pmbr', because
# pmbr is "Protected MBR" - for GPT+BIOS mode

root@:~ # gpart bootcode -b /boot/mbr ada0

bootcode written to ada0

```

Quickly compare primary partition table if it matches:
```shell
root@:~ # cat /mnt/nfs/maxtor-200gb-2025-08-10-08/gpart.txt 

=>       63  398297025  ada0  MBR  (190G)
         63          1        - free -  (512B)
         64  136314880     1  freebsd  [active]  (65G)
  136314944       1984        - free -  (992K)
  136316928  133120812     2  !169  (63G)
  269437740  128859348     3  !166  (61G)

root@:~ # gpart show ada0

=>       63  625142385  ada0  MBR  (298G)
         63          1        - free -  (512B)
         64  136314880     1  freebsd  [active]  (65G)
  136314944  488827504        - free -  (233G)
```

So primary partition looks OK, now we have to create slices (disklabel):
- here is list from our NFS server how it should look:

```
root@:~ # cat /mnt/nfs/maxtor-200gb-2025-08-10-08/gpart.txt 
=>       63  398297025  ada0  MBR  (190G)
         63          1        - free -  (512B)
         64  136314880     1  freebsd  [active]  (65G)
  136314944       1984        - free -  (992K)
  136316928  133120812     2  !169  (63G)
  269437740  128859348     3  !166  (61G)

=>        0  136314880  ada0s1  BSD  (65G)
          0  121634816       1  freebsd-ufs  (58G)
  121634816   14680064       2  freebsd-swap  (7.0G)
```

So now we try to recreate it (using `man gpart` as guide)
```shell
root@:~ # gpart create -s BSD -n 20 ada0s1

ada0s1 created

root@:~ # gpart add -t freebsd-ufs -s 121634816 ada0s1

ada0s1a added

root@:~ # gpart add -t freebsd-swap -s 14680064 ada0s1

ada0s1b added

root@:~ # gpart show ada0s1

=>        0  136314880  ada0s1  BSD  (65G)
          0  121634816       1  freebsd-ufs  (58G)
  121634816   14680064       2  freebsd-swap  (7.0G)

### Here is dirty trick - we use -b but not specifying ada0 (MBR partition), but disklabel
### Normally 1st sector is boot1 2nd is disklabel and then possibly is ufs/ffs ???

root@:~ # gpart bootcode -b /boot/boot ada0s1

### Please note that cleaner way was using "bsdlabel -B" that will automatically reserve 16 sectors
### (8KB) for boot loader - which is safer and only then it starts slice 'a'...
```

Looks good, now we will prepare target root filesystem for restore following `man restore` page:
```shell
root@:~ # newfs /dev/ada0s1a

...

root@:~ # mkdir /mnt/target

# async should made recovery faster (but not sure)...

root@:~ # mount -o async /dev/ada0s1 /mnt/target
root@:~ # cd /mnt/target
root@:/mnt/target # pwd

/mnt/target

root@:/mnt/target # restore -rf /mnt/nfs/maxtor-200gb-2025-08-10-08/freebsd/dump-root.bin 

Lot of weird errors:

warning: ./.snap: File exists
expected next file 80145, got 10
warning: cannot create hard link ./usr/share/man/man4/stdin.4.gz->./usr/share/man/man4/stdout.4.gz: No such file or directory
warning: cannot create hard link ./usr/share/man/man4/fd.4.gz->./usr/share/man/man4/stdout.4.gz: No such file or directory
...
warning: cannot create hard link ./usr/share/man/man9/useracc.9.gz->./usr/share/man/man9/kernacc.9.gz: No such file or directory
warning: cannot create hard link ./usr/share/man/man9/VOP_ACCESS.9.gz->./usr/share/man/man9/VOP_ACCESSX.9.gz: No such file or directory
warning: cannot create hard link ./usr/share/man/man9/VOP_RDWR.9.gz->./usr/share/man/man9/VOP_WRITE.9.gz: No such file or directory
warning: cannot create hard link ./usr/share/man/man9/VOP_READ.9.gz->./usr/share/man/man9/VOP_WRITE.9.gz: No such file or directory

cd /
umount /mnt/target
```

And reboot - in my case it worked.
- right after reboot I tried:
  ```shell
  time freebsd-update IDS

  # only obvious mismatches regarding /etc/group /etc/passwd /etc/shells...

  # run on old dual-core Opteron
  1283.94 real       330.32 user       451.58 sys
  ```
- to see if restore really restored everything
- what is interesting that failures from above warnings are harmless - for example
  file `/usr/share/man/man9/VOP_READ.9.gz` really exists and is 3-times hard-link

