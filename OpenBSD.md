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

I simply use calculator on mobile phone to verify that numbers are properly aligned.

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

> Update - May 2023: This example now uses AHCI SATA3 controller (was on-board nVidia MCP55 SATA2 controller).
> Therefore disk name changed from `wd0` to `sd0`.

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

Then I normally booted OpenBSD 7.3 CD, selected Manual partition and created
both another EFI + OpenBSD main partition (EFI created just to satisfy
installer, we will not use it later). Here is OpenBSD fdisk output:

```
Disk: sd0       Usable LBA: 34 to 1953525134 [1953525168 Sectors]
   #: type                                 [       start:         size ]
------------------------------------------------------------------------
   0: BIOS Boot                            [          34:         2014 ]
   1: EFI Sys                              [        2048:      2097152 ]
   2: 6a898cc3-1dd2-11b2-99a6-080020736631 [     2099200:   1046476801 ]
   3: EFI Sys                              [  1048576001:       200000 ]
   4: OpenBSD                              [  1048776008:    200000184 ]
```
Partition 3 should have EF id and partition 4 should have A6 ID (reserved for OpenBSD disklabel)

> WARNING! Above OpenBSD partition (number 4) should be properly aligned!
> For modern HDD it should be aligned to 8 sectors (4096 bytes), for SSD
> It should be 2048 sectors (1MByte). Otherwise disk access will be very slow
> because of "write amplification"!


Then I manually edited disklabel using provided disklabel command, with following layout:

```
#                size           offset  fstype [fsize bsize   cpg]
  a:        183222968       1048776008  4.2BSD   2048 16384 12960 # /
  b:         16777216       1231998976    swap                    # none
  c:       1953525168                0  unused                    
...
```
Again ensure that offset is properly aligned (8 sectors = 4 KB in this example)

> Disclaimer: having just 1 partition for complete filesystem is NOT recommended
> by OpenBSD maintainers. However I use it for evaluation. Just be warned...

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
    # wd0a for MCP55, SiI3112 and others
    # sd0a for AHCI or real SCSI
	kopenbsd -r sd0a /bsd
	boot
}
```
Notes:
- for AHCI or true SCSI you diskname will be `sd0a` instead of `wd0a`.
  The `wd0a` is typically for legacy IDE drivers (including non-AHCI SATA controllers).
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

# Notes on packages


## Smartctl

You have to append whole disk label (`c` - virtual disklabel partition containing whole disk)
to device name when using smartctl:
```bash
pkg_add smartmontools
# for IDE, ATA, and non-AHCI SATA
smartctl -a /dev/wd0c
# for AHCI SATA or SCSI
smartctl -a /dev/sd0c
```

## Virtualization

According to https://www.openbsd.org/faq/faq16.html#Prerequisites

> A CPU with nested paging support is required to use vmm(4).
> Support can be checked by looking at the processor
> feature flags: SLAT for AMD or EPT for Intel.

NOTE: Some low-level info on AMD SVM is here:
- https://www.amd.com/system/files/TechDocs/24593.pdf

I'm out of luck (I know that my CPU has not SLAT) - confirmed empty output on:
```bash
dmesg | egrep '(VMX/EPT|SVM/RVI)'
```
The dmesg shows a bit confusing message:
```
vmm0 at mainbus0: SVM
```

However verified that:
```bash
rcctl enable vmd
rcctl start vmd         

vmd(failed)

# and in /var/log/messages
vmd: /dev/vmm: Operation not supported by device
```

So KVM still rules...

# OpenBSD trap when installing from libvirt/KVM IDE CD

I have found that OpenBSD 7.3 produces fatal trap:
```
wdc_atapi_start: not ready, st = 50 fatal protection fault in supervisor mode
trap type 4 code 0 rip ffffffff810089d9 cs 8 rflags 10282 cr2 2377bf000 cpl 6 rsp ffff8000150a2f50
gsbase 0xffffffff818fbff0  kgsbase 0x0
panic: trap type 4, code=0, pc=ffffffff810089d9
syncing disks...6 6 6 6 6 6 6 6 6 6 6 6 6 6 6 6 6 6 6 6  giving up

dump to dev 17,1 not possible
rebooting...
```

This occurs under libvirt/KVM using IDE CD emulation and Virtio-BLK for disk.

Already reported here:
- https://marc.info/?l=openbsd-bugs&m=168400440825436&w=2


When installing sets from CD (install iso is:  install73.iso )

How to get messages?

- when `boot` prompt appears press ESC or SPACE to stop countdown
- then connect from regular console to libvirt console:

  ```bash
  # optional: log all messages:
  script openbsd.log
  virsh console --force openbsd7.3
  ```

- now back in VGA console issue this last command:

  - see https://man.openbsd.org/man8/amd64/boot.8 for manual

  ```
  set tty com0
  ```

- this should be last message in VGA and you can now fully control OpenBSD from serial console

Here are boot messages:

```
>> OpenBSD/amd64 CDBOOT 3.55
boot> boot
cannot open cd0a:/etc/random.seed: No such file or directory
booting cd0a:/7.3/amd64/bsd.rd: ... redacted ..
entry point at 0xffffffff81001000
Copyright (c) 1982, 1986, 1989, 1991, 1993
	The Regents of the University of California.  All rights reserved.
Copyright (c) 1995-2023 OpenBSD. All rights reserved.  https://www.OpenBSD.org

OpenBSD 7.3 (RAMDISK_CD) #1063: Sat Mar 25 10:41:49 MDT 2023
    deraadt@amd64.openbsd.org:/usr/src/sys/arch/amd64/compile/RAMDISK_CD
real mem = 1056800768 (1007MB)
avail mem = 1020813312 (973MB)
random: good seed from bootblocks
mainbus0 at root
bios0 at mainbus0: SMBIOS rev. 2.8 @ 0xf59c0 (9 entries)
bios0: vendor SeaBIOS version "rel-1.15.0-0-g2dd4b9b-rebuilt.opensuse.org" date 04/01/2014
bios0: QEMU Standard PC (i440FX + PIIX, 1996)
acpi0 at bios0: ACPI 1.0
acpi0: tables DSDT FACP APIC WAET
acpimadt0 at acpi0 addr 0xfee00000: PC-AT compat
cpu0 at mainbus0: apid 0 (boot processor)
cpu0: Intel(R) Celeron(R) CPU N3450 @ 1.10GHz, 360.80 MHz, 06-5c-09
cpu0: FPU,VME,DE,PSE,TSC,MSR,PAE,MCE,CX8,APIC,SEP,MTRR,PGE,MCA,CMOV,PAT,PSE36,CFLUSH,MMX,FXSR,SSE,SSE2,SS,SSE3,PCLMUL,VMX,SSSE3,CX16,PDCM,SSE4.1,SSE4.2,x2APIC,MOVBE,POPCNT,DEADLINE,AES,XSAVE,RDRAND,HV,NXE,PAGE1GB,RDTSCP,LONG,LAHF,3DNOWP,PERF,FSGSBASE,TSC_ADJUST,SMEP,ERMS,MPX,RDSEED,SMAP,CLFLUSHOPT,SHA,UMIP,MD_CLEAR,IBRS,IBPB,STIBP,ARAT,XSAVEOPT,XSAVEC,XGETBV1,XSAVES
cpu0: 32KB 64b/line 8-way D-cache, 32KB 64b/line 8-way I-cache, 4MB 64b/line 16-way L2 cache, 16MB 64b/line 16-way L3 cache
cpu0: apic clock running at 999MHz
ioapic0 at mainbus0: apid 0 pa 0xfec00000, version 11, 24 pins
acpiprt0 at acpi0: bus 0 (PCI0)
"ACPI0006" at acpi0 not configured
acpipci0 at acpi0 PCI0
com0 at acpi0 COM1 addr 0x3f8/0x8 irq 4: ns16550a, 16 byte fifo
com0: console
acpicmos0 at acpi0
"PNP0A06" at acpi0 not configured
"PNP0A06" at acpi0 not configured
"PNP0A06" at acpi0 not configured
"QEMU0002" at acpi0 not configured
"ACPI0010" at acpi0 not configured
acpicpu at acpi0 not configured
pvbus0 at mainbus0: KVM
pci0 at mainbus0 bus 0
pchb0 at pci0 dev 0 function 0 "Intel 82441FX" rev 0x02
"Intel 82371SB ISA" rev 0x00 at pci0 dev 1 function 0 not configured
pciide0 at pci0 dev 1 function 1 "Intel 82371SB IDE" rev 0x00: DMA, channel 0 wired to compatibility, channel 1 wired to compatibility
atapiscsi0 at pciide0 channel 0 drive 0
scsibus0 at atapiscsi0: 2 targets
cd0 at scsibus0 targ 0 lun 0: <QEMU, QEMU DVD-ROM, 2.5+> removable
cd0(pciide0:0:0): using PIO mode 4, DMA mode 2
pciide0: channel 1 disabled (no drives)
"Intel 82371AB Power" rev 0x03 at pci0 dev 1 function 3 not configured
vga1 at pci0 dev 2 function 0 "Red Hat QXL Video" rev 0x05
vga1: aperture needed
wsdisplay1 at vga1 mux 1
wsdisplay1: screen 0 added (80x25, vt100 emulation)
virtio0 at pci0 dev 3 function 0 "Qumranet Virtio Network" rev 0x00
vio0 at virtio0: address 52:54:00:f4:0c:46
virtio0: msix shared
uhci0 at pci0 dev 4 function 0 "Intel 82801I USB" rev 0x03: apic 0 int 11
uhci1 at pci0 dev 4 function 1 "Intel 82801I USB" rev 0x03: apic 0 int 10
uhci2 at pci0 dev 4 function 2 "Intel 82801I USB" rev 0x03: apic 0 int 10
ehci0 at pci0 dev 4 function 7 "Intel 82801I USB" rev 0x03: apic 0 int 11
usb0 at ehci0: USB revision 2.0
uhub0 at usb0 configuration 1 interface 0 "Intel EHCI root hub" rev 2.00/1.00 addr 1
virtio1 at pci0 dev 5 function 0 "Qumranet Virtio Console" rev 0x00
virtio1: no matching child driver; not configured
virtio2 at pci0 dev 6 function 0 "Qumranet Virtio Storage" rev 0x00
vioblk0 at virtio2
scsibus1 at vioblk0: 1 targets
sd0 at scsibus1 targ 0 lun 0: <VirtIO, Block Device, >
sd0: 20480MB, 512 bytes/sector, 41943040 sectors
virtio2: msix shared
virtio3 at pci0 dev 7 function 0 "Qumranet Virtio Memory Balloon" rev 0x00
virtio3: no matching child driver; not configured
usb1 at uhci0: USB revision 1.0
uhub1 at usb1 configuration 1 interface 0 "Intel UHCI root hub" rev 1.00/1.00 addr 1
usb2 at uhci1: USB revision 1.0
uhub2 at usb2 configuration 1 interface 0 "Intel UHCI root hub" rev 1.00/1.00 addr 1
usb3 at uhci2: USB revision 1.0
uhub3 at usb3 configuration 1 interface 0 "Intel UHCI root hub" rev 1.00/1.00 addr 1
isa0 at mainbus0
pckbc0 at isa0 port 0x60/5 irq 1 irq 12
pckbd0 at pckbc0 (kbd slot)
wskbd0 at pckbd0 mux 1
wskbd0: connecting to wsdisplay1
softraid0 at root
scsibus2 at softraid0: 256 targets
root on rd0a swap on rd0b dump on rd0b
WARNING: CHECK AND RESET THE DATE!
erase ^?, werase ^W, kill ^U, intr ^C, status ^T

Welcome to the OpenBSD/amd64 7.3 installation program.
(I)nstall, (U)pgrade, (A)utoinstall or (S)hell? i
...
```

Problem:

- we need to add `DDB` and `DDB_SAFE_CONSOLE` to RAMDISK (rd kernel).
- the process is very special because basically there is added filesystem and
  result is gzippped
- This `Makefile` looks promising:

  - `/usr/src/distrib/amd64/ramdisk_cd/Makefile`
  - and target of our interest is `bsd.gz`
- here are interesting parts:

```make
bsd.gz: bsd.rd
        objcopy -g -x -R .comment -R .SUNW_ctf \
            -K rd_root_size -K rd_root_image \
            bsd.rd bsd.strip
        gzip -9cn bsd.strip > bsd.gz

bsd.rd: mr.fs bsd
        cp bsd bsd.rd
        rdsetroot bsd.rd mr.fs

bsd:
        cd ${.CURDIR}/../../../sys/arch/${MACHINE}/compile/${RAMDISK} && \
            su ${BUILDUSER} -c '${MAKE} config && ${MAKE} clean && exec ${MAKE} ${MFLAGS}'
        cp -p ${.CURDIR}/../../../sys/arch/${MACHINE}/compile/${RAMDISK}/obj/bsd bsd

mr.fs: instbin
        rm -rf $@.d
        install -d -o root -g wheel $@.d
        mtree -def ${MTREE} -p $@.d -u
        CURDIR=${.CURDIR} OBJDIR=${.OBJDIR} OSrev=${OSrev} \
            TARGDIR=$@.d UTILS=${UTILS} RELEASEDIR=${RELEASEDIR} \
            sh ${UTILS}/runlist.sh ${LISTS}
        rm $@.d/instbin
        makefs ${MRMAKEFSARGS} $@ $@.d
instbin.mk instbin.cache instbin.c: instbin.conf
        crunchgen -E -D ${.CURDIR}/../../.. -L ${DESTDIR}/usr/lib \
            -c instbin.c -e instbin -m instbin.mk instbin.conf

instbin: instbin.mk instbin.cache instbin.c
        ${MAKE} ${MFLAGS} -f instbin.mk SRCLIBDIR=${.CURDIR}/../../../lib all

instbin.conf: ${LISTS}
        awk -f ${UTILS}/makeconf.awk  ${LISTS} > instbin.conf
```

- what is `instbin`? It is like Linux BusyBox - bundled binary containing all base commands
- reference https://man.openbsd.org/release

So what I'm doing:

- install these sets: `sys` and `src`
- modify this file:

  ```diff
  diff -u /usr/src/sys/arch/amd64/conf/RAMDISK_CD.orig /usr/src/sys/arch/amd64/conf/RAMDISK_CD     
  --- /usr/src/sys/arch/amd64/conf/RAMDISK_CD.orig	Fri May 26 19:22:21 2023
  +++ /usr/src/sys/arch/amd64/conf/RAMDISK_CD	Fri May 26 19:23:27 2023
  @@ -3,6 +3,10 @@
   machine		amd64
   maxusers	4
   
  +# HP - added
  +option DDB
  +option DDB_SAFE_CONSOLE
  +
   option		SMALL_KERNEL
   option		NO_PROPOLICE
   option		BOOT_CONFIG
  ```

- do not build kernel - i tneeds to get few ramdisk variables to build proeperly...

  ```bash
  cd /usr/src/sys/arch/amd64/conf
  config RAMDISK_CD
  # Do not buld kernel yet! - it needs few special ramdisk variables...
  ```

- Now tricky part - short circuit to make kernel with ramdisk...

  ```bash
  cd /usr/src
  make obj
  # workaround for error "-lstubs not found"
  cd /usr/src/distrib/special/libstubs
  make
  # now back to work...
  cd /usr/src/distrib/amd64/ramdisk_cd/
  # don't do this BUILDUSER=root on production!
  make bsd.gz BUILDUSER=root
  ```

- now `obj/bsd.gz` is your own(!) gzipped kernel with ramdisk!

And voila!!!

```
OpenBSD 7.3 (RAMDISK_CD) #1: Fri May 26 20:28:53 CEST 2023
    root@openbsd-kvm.default:/usr/src/sys/arch/amd64/compile/RAMDISK_CD
...
wdc_atapi_start: not ready, st = 50
kernel: protection fault trap, code=0
Stopped at      wdcstart+0x19:  movl    0x58(%rdi),%eax
ddb> trace
# reformatted
wdcstart(ffff80000007c168,ffff80000007c168,ffff80000007c168,10,ffff800021712d88,10282)
    at wdcstart+0x19
wdc_atapi_the_machine(ffff80000007c168,fffffd807e9aed08,2,ffff80000007c168,ffff80000007c168,fffffd807e9aed08)
    at wdc_atapi_the_machine+0x14a
wdc_atapi_intr(ffff80000007c168,fffffd807e9aed08,1,ffff80000007c168,fffffd807e9aed08,ffff80000007c168)
    at wdc_atapi_intr+0x47
wdcintr(ffff80000007c168,ffff80000007c168,ffff800000024dc0,0,6,1)
    at wdcintr+0xae
intr_handler(ffff800021712ed8,ffff800000065500,ffff800000065680,ffffffff811f91b0,ffffffff81211216,ffff800021712ec8)
    at intr_handler+0x26
Xintr_ioapic_edge14_untramp(0,ffffffff811f91b0,0,18041969,ffff800000024dc0,6)
    at Xintr_ioapic_edge14_untramp+0x18f
Xspllower(0,0,ffff800000024d00,0,ffffffff81211455,602)
    at Xspllower+0xc
scsi_xsh_runqueue(ffff800000024d00,ffff800000024d00,0,ffff800000024d00,ffff80000014b100,ffff800000023970)
    at scsi_xsh_runqueue+0xe3
scsi_xsh_add(ffff800000023970,ffff800000023970,fffffd806ccfc700,ffff800000023800,fffffd806ccfc7f0,6)
    at scsi_xsh_add+0x80
cdstrategy(fffffd806ccfc700,fffffd806ccfc700,fffffd806ccfc700,fffffd806ccfc700,fffffd806ccfc7f0,150)
    at cdstrategy+0xe4
spec_strategy(ffff8000217130c0,ffff8000217130c0,fffffd806ccfc700,1f,ffffffff81141f01,ffff8000217130b0)
    at spec_strategy+0x3f
VOP_STRATEGY(fffffd807de4f6c8,fffffd806ccfc700,fffffd806ccfc700,fffffd807de4f6c8,ffffffff8114026b,ffff8000217130e0)
    at VOP_STRATEGY+0x3c
cd9660_strategy(ffff800021713130,ffff800021713130,fffffd806ccfc700,4,fffffd807e9d2970,fffffd807e9d2970)
    at cd9660_strategy+0xce
VOP_STRATEGY(fffffd807e9d2970,fffffd806ccfc700,fffffd806ccfc700,fffffd807e9d2970,ffffffff8114026b,ffff800021713150)
    at VOP_STRATEGY+0x3c
bio_doread(fffffd807e9d2970,1c1e,800,4,ffff800000148f00,20)
    at bio_doread+0x67
breadn(fffffd807e9d2970,1bfe,800,ffff800000148e00,ffff800000148f00,20)
    at breadn+0x71
cd9660_read(ffff8000217132b0,ffff8000217132b0,fffffd807edfb170,fffffd807e9d2970,0,ffff8000217133e0)
    at cd9660_read+0x12b
VOP_READ(fffffd807e9d2970,ffff8000217133e0,0,fffffd807f7bff08,fffffd807f7bff08,ffff800000000000)
    at VOP_READ+0x31
vn_read(fffffd807edfb170,ffff8000217133e0,0,fffffd807edfb170,fffffd807edfb170,20000)
    at vn_read+0xad
dofilereadv(ffff8000216cd888,3,ffff8000217133e0,0,ffff8000217134a0,ffff8000216cd888)
    at dofilereadv+0x62
sys_read(ffff8000216cd888,ffff800021713450,ffff8000217134a0,ffff8000216cd888,1000,2d0170000)
    at sys_read+0x43
syscall(ffff800021713500,ffff800021713500,0,ffff8000216cd888,0,0)
    at syscall+0x201
Xsyscall(0,3,0,3,0,238128000)
    at Xsyscall+0x128
end of kernel
end trace frame: 0x79ff6e90a870, count: -23
ddb> 
```

Here is thread:

- https://marc.info/?t=168400453600002&r=1&w=2

Unfortunately my web client messed up subject in case of 2 messages
so here are individual links:

- https://marc.info/?l=openbsd-bugs&m=168510238127493&w=2
- https://marc.info/?l=openbsd-bugs&m=168512767809137&w=2

Similarly sender was screwed by web client so here are two lists:

- https://marc.info/?a=168510246800003&r=1&w=2
- https://marc.info/?a=168516566900001&r=1&w=2
 
First let's see where that message appears:

- message: `wdc_atapi_start: not ready, st = 50`
- using:

```
fgrep -rn -A 3 -B 3 'wdc_atapi_start: not ready, st'
src/sys/dev/atapiscsi/atapiscsi.c-738-	struct ata_drive_datas *drvp = &chp->ch_drive[xfer->drive];
src/sys/dev/atapiscsi/atapiscsi.c-739-
src/sys/dev/atapiscsi/atapiscsi.c-740-	if (timeout) {
src/sys/dev/atapiscsi/atapiscsi.c:741:		printf("wdc_atapi_start: not ready, st = %02x\n",
src/sys/dev/atapiscsi/atapiscsi.c-742-		    chp->ch_status);
src/sys/dev/atapiscsi/atapiscsi.c-743-
src/sys/dev/atapiscsi/atapiscsi.c-744-		sc_xfer->error = XS_TIMEOUT;
```

So let's try to decipher:

```
wdc_atapi_start: not ready, st = 50
kernel: protection fault trap, code=0
Stopped at      wdcstart+0x19:  movl    0x58(%rdi),%eax
```

By following: 

- https://www.openbsd.org/ddb.html

Found using mc that affected function `wdstart` is in:

- `/usr/src/sys/dev/ic/wdc.c`

```bash
cd /sys/arch/amd64/compile/RAMDISK_CD
# added -S to see also source code - does not work as epxected...
objdump -dlrS obj/wdc.o > /root/wdc.dis2
```

Now we have to find where is offset 0x19 using OpenBSD guide:

- start address is:

  ```
  0000000000000df1 <wdcstart>:
  ```

- add 0x19 to it:

  ```bash
  printf '0x%x\n' $((0xdf1 + 0x19))
  0xe0a
  ```

- so look at `/root/wdc.dis` again:

```
0000000000000df1 <wdcstart>:
wdcstart():
/usr/src/sys/dev/ic/wdc.c:876
                                void
                                wdcstart(struct channel_softc *chp)
                                {
                                	struct wdc_xfer *xfer;

                                	splassert(IPL_BIO);

     df1:	55                   	push   %rbp
     df2:	48 89 e5             	mov    %rsp,%rbp
     df5:	57                   	push   %rdi
     df6:	57                   	push   %rdi
/usr/src/sys/dev/ic/wdc.c:882
                        /* is there a xfer ? */
                        if ((xfer = TAILQ_FIRST(&chp->ch_queue->sc_xfer)) == NULL) {
                            return;
                        }
     df7:	48 8b 87 e0 04 00 00 	mov    0x4e0(%rdi),%rax
     dfe:	48 8b 30             	mov    (%rax),%rsi
     e01:	48 85 f6             	test   %rsi,%rsi
     e04:	74 4b                	je     e51 <wdcstart+0x60>
/usr/src/sys/dev/ic/wdc.c:887
                     Line 886: /* adjust chp, in case we have a shared queue */
                     Line 887: chp = xfer->chp;
     e06:	48 8b 7e 08          	mov    0x8(%rsi),%rdi
/usr/src/sys/dev/ic/wdcvar.h
                     #define WDCF_ACTIVE             0x01 /* channel is active */
/usr/src/sys/dev/ic/wdc.c:889
	                 Line 889: if ((chp->ch_flags & WDCF_ACTIVE) != 0 ) {
		             Line 890:    return; /* channel already active */
	                 line 891: }
     e0a:	8b 47 58             	mov    0x58(%rdi),%eax
     e0d:	a8 01                	test   $0x1,%al
     e0f:	75 40                	jne    e51 <wdcstart+0x60>
```




