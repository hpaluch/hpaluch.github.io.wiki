# OpenBSD

TODO ...

# Notes on environment

My `/etc/doas.conf`:

```
permit nopass :wheel
```
- this permits anyone in `wheel` group to run `doas` without password.
- for example `doas id`


My favourite packages:

```bash
pkg_add curl wget mc lynx vim--no_x11
```

> NOTE: `tmux` is part of base system, so there is no Package for it.


My `/etc/rc.conf.local`:

```shell
ntpd_flags=NO
smtpd_flags=NO
sndiod_flags=NO
slaacd_flags=NO
```

More challenging package `qemu_ga` under Proxmox VE Host - because it uses latest PCI serial 
devices by default:

- install is easy:

  ```bash
  pkg_add qemu-ga
  ```

- however you must publish QEMU agent port device as ISA (OpenBSD
  has no PCI serial driver, that is default on Proxmox/KVM host).

  Use any of:

  - in Proxmox VE go to VM -> Options -> Qemu Guest Agent -> Edit

    - select `Enabled`
    - check on `Advanced`
    - change Type: to `ISA`

  - or you can directly edit .cfg - here is difference:

    ```diff
    c1
    < agent: 1
    ---
    > agent: 1,type=isa
    ```

- power-cycle VM
- verify that OpenBSD guest kernel detected com port:
  ```bash
  dmesg | grep COM 
  com0 at acpi0 COM1 addr 0x3f8/0x8 irq 4: ns16550a, 16 byte fifo
  ```
- now you have to specify this com0 port (as `/dev/cua00`) to QEMU:

- add these two lines to your `/etc/rc.conf.local`

  ```bash
  pkg_scripts=qemu_ga
  qemu_ga_flags="-t /var/run/qemu-ga -m isa-serial -p /dev/cua00 -f /var/run/qemu-ga/qemu-ga.pid"
  ```
- important are both MODE (`-m isa-serial`) and Path to device (`-p /dev/cua00 `)
- start service `/etc/rc.d/qemu_ga start`
- ensure that `ok` appear
- back in Proxmox - go to VM Summary - you should quickly see assigned IP address
  (proof that qemu agent is running)
- or you can try in Proxmox shell:
  ```shell
  qm guest cmd MY_VM_ID info
  # should produce lot of JSON
  ```
- or something (OpenBSD 7.2 guest):
  ```shell
  qm guest cmd MY_VM_ID get-osinfo
  ```
  - example output:

    ```json
    {
       "kernel-release" : "7.2",
       "kernel-version" : "GENERIC#728",
       "machine" : "amd64"
    }
    ```

Congratulations - you are now running QEMU Guest Agent!

My post should be soon published here soon:
- https://forum.proxmox.com/threads/backing-up-openbsd-vm.34534/page-2#post-560977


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

# Linux to OpenBSD glossary

Here I will show few Linux commands and their OpenBSD equivalents:

List of open files:
- Linux: `lsof`
- OpenBSD: `fstat`

The `fstat` command can be also used to list process listening on TCP/UDP sockets:
```bash
fstat | fgrep internet

root     sshd       17658    3* internet stream tcp 0x0 *:22
root     sshd       17658    4* internet6 stream tcp 0x0 *:22
_dhcp    dhcpleased 64686    4* internet dgram udp *:0
_dhcp    dhcpleased 64686   10* internet dgram udp 192.168.0.102:68
root     dhcpleased  1517    8* internet dgram udp *:0
```

Show assigned IP addresses:
- Linux: `ip -br a`
- OpenBSD: `netstat -in`

Used swap:
- Linux: `cat /proc/swaps`
- OpenBSD: `pstat -s`, Example output:
  ```
  Device      512-blocks     Used    Avail Capacity  Priority
  /dev/sd0b      4196288        0  4196288     0%    0
  ```

Become root (other traditional options is command `su`):
- Linux `sudo`
- OpenBSD `doas`

Top with process arguments:
- Linux: `top -c`
- OpenBSD: `top -C`

Quickly reboot system (requires root privileges):
- Linux: `init 6` or `reboot`
- OpenBSD: `reboot`

Power down system (requires root privileges):
- Linux: `init 0` (Debian, SUSE) or `poweroff` (Arch, Alpine,..)
- OpenBSD: `halt -p`

Show PCI devices:
- Linux: `lspci -v`
- OpenBSD: `pcidump -v` (requires root privileges)

Strace alternative
- descirbed here: http://www.yak.net/fqa/298.html
- use these two commands:
  ```shell
  cd
  # -i - follow child processes
  ktrace -i /bin/ls 
  # and then decode create created 'ktrace.out'
  kdump -f ktrace.out
  ```

OpenBSD only commands:
- `systat` show nice kernel utilization stats (interrupts, forks memory ...)
- getting list of block devices (disks, floppies, CD ROMs)...
  ```shell
  $ sysctl hw.disknames

  hw.disknames=cd0:,sd0:1d9203b36031e65b,fd0:
  ```

Same commands:
- all process tree: `ps axf`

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

# How to use tags in Vim

Vi and Vim allows easy jum to function or variable declaration using so called
`tags` file. Here is example how to use them for OpenBSD kernel:

- ensure that you have installed Vim with `pkg_add vim--no_x11`
- apply this small patch to ignore non x86 architectures:

```diff
diff -u -p -r1.52 Makefile
--- kern/Makefile       1 Oct 2022 23:49:38 -0000       1.52
+++ kern/Makefile       28 May 2023 14:49:26 -0000
@@ -7,6 +7,8 @@ ARCH=   alpha amd64 armv7 arm64 \
        luna88k macppc octeon \
        sparc64
 
+ARCH= amd64 i386
+
 all:
        @echo "Doing nothing.  Did you want make syscalls?"
```

Now prepare `tags` file (may take few minutes):
```bash
cd /usr/src/sys
make tags
```

Now go to directory where are tags and edit some file with vim, for example:
```bash
cd /usr/src/sys/arch/amd64
ls -l tags
# use same relative path as in tags file:
vim ../../dev/ic/wdc.c
```
Now move curser to declaration of your interest, for example:
```
void
wdcstart(struct channel_softc *chp)
HERE            ^
```

- And press `Ctrl`-`]`
- you will be automatically moved to `../../dev/ic/wdcvar.h` with
  `struct channel_softc` declaration
- to return back to `wdc.c` just press `Ctrl`-`t`

And thats, it!

If in doubt try `:help` - and use `:q` to return from help.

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

WARNING! Important thing is to keep ROOTSIZE array large enough to be edited.

- We can find in `/usr/src/sys/arch/amd64/conf/RAMDISK_CD`:

  ```
  option          MINIROOTSIZE=7360
  ```

- it is in sector as we can see on `/usr/src/sys/dev/rd.c`

  ```c
  #ifndef MINIROOTSIZE
  #define MINIROOTSIZE 512
  #endif
  
  #define ROOTBYTES (MINIROOTSIZE << DEV_BSHIFT)
  
  /*
   * This array will be patched to contain a file-system image.
   * See the program:  src/distrib/common/rdsetroot.c
   */
  u_int32_t rd_root_size = ROOTBYTES;
  char rd_root_image[ROOTBYTES] = "|This is the root ramdisk!\n";
  ```

- the `MINIROOTSIZE` is passed to cc:
  
  ```
  cc -g -Werror -Wall  ... -DRAMDISK_HOOKS -DMINIROOTSIZE="0x1cc0"
  ```

- here is debug output from rdsetroot (option `-d`):

  ```shell
  cp bsd bsd.rd
  rdsetroot -d bsd.rd mr.fs
  rd_root_size_off: 0x1770
  rd_root_image_off: 0x1780
  rd_root_size  val: 0x398000 (7360 blocks)
  copying root image...
  ...copied 3768320 bytes
  objcopy -g -x -R .comment -R .SUNW_ctf  -K rd_root_size -K rd_root_image  bsd.rd bsd.strip
  gzip -9cn bsd.strip > bsd.gz
  ```

- currently it is tip-top, we can see:

  ```shell
  $ printf '%d\n' 0x1cc0

  7360

  $ expr 7360 \* 512

  3768320

  $ ls -g /usr/src/distrib/amd64/ramdisk_cd/obj/mr.fs  

  -rw-r--r--  1 wobj  3768320 May 28 09:07 /usr/src/distrib/amd64/ramdisk_cd/obj/mr.fs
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

- do not build kernel - it needs to get few ramdisk variables to build properly...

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
#### NEW TRACE INCLUDED WITH REGISTER ####
OpenBSD 7.3-stable (RAMDISK_CD) #0: Sun May 28 09:15:59 CEST 2023
    ssduser@openbsd-ssd.example.com:/usr/src/sys/arch/amd64/compile/RAMDISK_CD
...
Installing bsd.rd       100% |**************************|  4547 KB    00:01
Installing bsd.rd       100% |**************************|  4547 KB    00:01 
Installing base73.tgz     3% |                          | 14208 KB    02:07 ETA

wdc_atapi_start: not ready, st = 50
kernel: protection fault trap, code=0
Stopped at      wdcstart+0x19:  movl    0x58(%rdi),%eax
ddb> trace
wdcstart(ffff80000007c168,ffff80000007c168,0,ffff80002171a920,10282,8)
 at wdcstart+0x19
wdc_atapi_the_machine(ffff80000007c168,fffffd807eb0bea8,2,ffff80000007c168,ffff80000007c168,fffffd807eb0bea8)
 at wdc_atapi_the_machine+0x14a
wdc_atapi_intr(ffff80000007c168,fffffd807eb0bea8,1,ffff80000007c168,fffffd807eb0bea8,ffff80000007c168)
 at wdc_atapi_intr+0x47
wdcintr(ffff80000007c168,ffff80000007c168,0,0,6,1)
 at wdcintr+0xae
intr_handler(ffff80002171aa70,ffff800000065500,ffff800000065680,0,ffffffff81212216,ffff80002171aa60)
 at intr_handler+0x26
Xintr_ioapic_edge14_untramp(0,206,602,0,ffffffff8192c390,6)
 at Xintr_ioapic_edg e14_untramp+0x18f
spllower(0,0,1,0,0,ffff80002171ab20)
 at spllower+0x36
scsi_pending_start(ffffffff8192c390,ffff800000024dc0,ffff800000024dc0,ffff800000024d00,ffffffff812234c4,ffff80002171ab70)
 at scsi_pending_start+0x2f
scsi_xsh_runqueue(ffff800000024d00,ffff800000024d00,0,ffff800000024d00,ffff800000118a00,ffff800000023970)
 at scsi_xsh_runqueue+0x2b
scsi_xsh_add(ffff800000023970,ffff800000023970,fffffd807e459018,ffff800000023800,fffffd807e459108,6)
 at scsi_xsh_add+0x80
cdstrategy(fffffd807e459018,fffffd807e459018,fffffd807e459018,fffffd807e459018,fffffd807e459108,150)
 at cdstrategy+0xe4
spec_strategy(ffff80002171ac70,ffff80002171ac70,fffffd807e459018,1f,ffffffff81142a01,ffff80002171ac60)
 at spec_strategy+0x3f
VOP_STRATEGY(fffffd807df8e1b0,fffffd807e459018,fffffd807e459018,fffffd807df8e1b0,ffffffff81140d6b,ffff80002171ac90)
 at VOP_STRATEGY+0x3c
cd9660_strategy(ffff80002171ace0,ffff80002171ace0,fffffd807e459018,4,fffffd806f96e6e8,fffffd806f96e6e8)
 at cd9660_strategy+0xce
VOP_STRATEGY(fffffd806f96e6e8,fffffd807e459018,fffffd807e459018,fffffd806f96e6e8,ffffffff81140d6b,ffff80002171ad00)
 at VOP_STRATEGY+0x3c
bio_doread(fffffd806f96e6e8,1f89,800,4,ffff800000148100,20)
 at bio_doread+0x67
breadn(fffffd806f96e6e8,1f69,800,ffff800000148000,ffff800000148100,20)
 at breadn+0x71
cd9660_read(ffff80002171ae60,ffff80002171ae60,fffffd807edfe350,fffffd806f96e6e8,0,ffff80002171af90)
 at cd9660_read+0x12b
VOP_READ(fffffd806f96e6e8,ffff80002171af90,0,fffffd807f7bff08,fffffd807f7bff08,ffff800000000000)
 at VOP_READ+0x31
vn_read(fffffd807edfe350,ffff80002171af90,0,fffffd807edfe350,fffffd807edfe350,20000)
 at vn_read+0xad
dofilereadv(ffff8000216cdb40,3,ffff80002171af90,0,ffff80002171b050,ffff8000216cdb40)
 at dofilereadv+0x62
sys_read(ffff8000216cdb40,ffff80002171b000,ffff80002171b050,ffff8000216cdb40,b800,2a9270800)
 at sys_read+0x43
syscall(ffff80002171b0b0,ffff80002171b0b0,0,ffff8000216cdb40,0,0)
 at syscall+0x201
Xsyscall(0,3,0,3,0,28b087000) at Xsyscall+0x128
end of kernel
End trace frame: 0x6f829d5a1800, count: -24
ddb> show registers

# rdi should contain new address from chp = xfer->chp
rdi               0x90d05d78134f6961   ### it should be address!
rsi               0xfffffd807eb0bea8
rbp               0xffff80002171a930
rbx               0xffff80002171a948
rdx               0xffffffff8192c1f8    wdc_xfer_pool+0x40
rcx               0xfffffd807eb0bed8
rax               0xffff800000028270
r8                0xffffffff81944d58    cleancache+0x48
r9                              0x51
r10                                0
r11                                0
r12                              0x1
r13                             0x30
r14               0xfffffd807eb0bea8
r15               0xffff80000007c168
rip               0xffffffff8100921a    wdcstart+0x19
cs                               0x8
rflags                       0x10282    __ALIGN_SIZE+0xf282
rsp               0xffff80002171a920
ss                                 0
wdcstart+0x19:  movl    0x58(%rdi),%eax
ddb> show proc
PROC (ftp) pid=159390 stat=onproc
    flags process=100003<CONTROLT,EXEC,PLEDGE> proc=0
    pri=17, usrpri=50, nice=20
    forw=0x0, list=0xffff8000216cd318,0xffff8000216cd898
    process=0xffff8000217247e8 user=0xffff800021716000, vmspace=0xfffffd807e9e3
9e0
    estcpu=0, cpticks=0, pctcpu=0.49
    user=0, sys=0, intr=0
```



Here is thread (with older stacktrace):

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

I will now switch build machine and use sources from CVS (so I can easily make diffs of my changes):

- following https://www.openbsd.org/anoncvs.html
- created this `/etc/doas.conf`:
  ```
  permit nopass :wheel
  ```
- added myself (`ssduser`) to these groups:

  - `wsrc` - to be able to modify `/usr/src`, for example
     with `doas /usr/sbin/usermod -G wsrc $USER`
  - `wobj` - to be able to build - write to `/usr/obj`,
     for example with `doas /usr/sbin/usermod -G wobj $USER`
  - `wheel` - to be able to become root with `doas sh`

- added `async` (all data written asynchronously) and `noatime` (like Linux `relatime` - update
  access time only when ctime or mtime changed to reduce disk I/O) to `/etc/fstab`

  > NOTE: the `softdep` was underperforming on my bare-metal with SSD (when building kernel
  > the system CPU is around 30%). I don't mind loosing data so I rather use `async` instead
  > of `softdep`. In such case system cpu dropped to 5% while building kernel.

- cleaned up existing src and obj: `rm -rf /usr/src/* /usr/obj/*`
- checkout latest stable (`-z3` uses compression to transfer data faster):
  ```bash
  cd /usr
  cvs -z3 -d anoncvs@anoncvs.ca.openbsd.org:/cvs checkout -rOPENBSD_7_3 -P src
  ```
- we can also add to `~/.cvsrc`:
  ```
  cvs -z3
  ```
- making backup of pristine 7.3-stable sources (it never hurts):
  ```bash
  cd / 
  tar cvzf ~/cvs-src-stable-7.3.tar.gz ./usr/src/
  ```
- first modification: `cd /usr/src && cvs -qz3 diff`:

```diff
? .gitignore
Index: sys/arch/amd64/conf/RAMDISK_CD
===================================================================
RCS file: /cvs/src/sys/arch/amd64/conf/RAMDISK_CD,v
retrieving revision 1.200
diff -u -p -r1.200 RAMDISK_CD
--- sys/arch/amd64/conf/RAMDISK_CD	6 Apr 2022 13:23:58 -0000	1.200
+++ sys/arch/amd64/conf/RAMDISK_CD	28 May 2023 06:41:55 -0000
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

Let's build RAMDISK kernel
```
cd /usr/src
make obj
# workaround for error "-lstubs not found"
cd /usr/src/distrib/special/libstubs
make
# now back to work...
cd /usr/src/distrib/amd64/ramdisk_cd/
# don't do this BUILDUSER=root on production!
# I was unable to do this as non-root without full release (even when using noperm /dest):
doas make bsd.gz BUILDUSER=root
# how to rebuild kernel:
```
  
How to rebuild modified kernel:
```bash
doas sh
cd /usr/src/distrib/amd64/ramdisk_cd/
rm obj/bsd*
doas make bsd.gz BUILDUSER=root
```

And here is artificial panic so we can see what is the timeout path:

The patch:
```diff
diff -u -p -r1.120 atapiscsi.c
--- dev/atapiscsi/atapiscsi.c	16 Apr 2022 19:19:58 -0000	1.120
+++ dev/atapiscsi/atapiscsi.c	28 May 2023 08:05:00 -0000
@@ -743,6 +743,7 @@ wdc_atapi_real_start_2(struct channel_so
 
 		sc_xfer->error = XS_TIMEOUT;
 		xfer->next = wdc_atapi_reset;
+		panic("HP: artificial panic on timeout!\n");
 		return;
 	} else {
 		wdc_atapi_update_status(chp);
```

Console:
```
OpenBSD 7.3-stable (RAMDISK_CD) #1: Sun May 28 09:59:10 CEST 2023
    ssduser@openbsd-ssd.example.com:/usr/src/sys/arch/amd64/compile/RAMDISK_CD

Installing bsd           15% |***                       |  3712 KB    00:05 ETA

wdc_atapi_start: not ready, st = 50
panic: HP: artificial panic on timeout!

Stopped at      db_enter+0x5:   popq    %rbp
    TID    PID    UID     PRFLAGS     PFLAGS  CPU  COMMAND
*272956  35811      0         0x3          0    0  sleep

db_enter(ffffffff8140b6ff,0,ffff80002170d4d8,202,8,ffffffff8121424e)
 at db_enter+0x5
panic(ffffffff813f9768,ffffffff813f9768,ffff80000007c168,fffffd807df64ea8,2,ffffffff)
 at panic+0xef
wdc_atapi_reset(ffff80000007c168,fffffd807df64ea8,1,ffff80002170d5c0,ffff80000007c168,fffffd807df64ea8)
 at wdc_atapi_reset
wdc_atapi_the_machine(ffff80000007c168,fffffd807df64ea8,0,ffff80000007c168,ffff80000007c168,fffffd807df64dd8)
 at wdc_atapi_the_machine+0x8d
wdc_atapi_the_machine(ffff80000007c168,fffffd807df64dd8,2,ffff80000007c168,ffff80000007c168,fffffd807df64dd8)
 at wdc_atapi_the_machine+0x14a
wdc_atapi_intr(ffff80000007c168,fffffd807df64dd8,1,ffff80000007c168,fffffd807df64dd8,ffff80000007c168)
 at wdc_atapi_intr+0x47
wdcintr(ffff80000007c168,ffff80000007c168,fffffd807f8406c0,0,6,1)
 at wdcintr+0xae
intr_handler(ffff80002170d758,ffff800000065500,ffff800000065680,ffffffff811f91b0,ffffffff81211216,ffff80002170d748)
 at intr_handler+0x26
Xintr_ioapic_edge14_untramp(0,ffffffff811f91b0,0,18041969,fffffd807f8406c0,a)
 at Xintr_ioapic_edge14_untramp+0x18f
Xspllower(0,0,0,0,ffffffff81211455,7f1f3405)
 at Xspllower+0xc
pmap_unmap_ptes(fffffd807f8406c0,0,0,7f1f3405,ffffffff811ef07a,ffff80002170d870)
 at pmap_unmap_ptes+0x1d
pmap_enter(fffffd807f8406c0,36a000,7f1f3000,4,20,fffffd807f8406c0)
 at pmap_enter+0x48e
uvm_fault_lower_lookup(ffff80002170db58,ffff80002170db90,ffff80002170dad0,ffff80002170db58,0,ffff80002170db58)
 at uvm_fault_lower_lookup+0x155
uvm_fault_lower(ffff80002170db58,ffff80002170db90,ffff80002170dad0,0,ffff80002170db58,ffff80002170da50)
 at uvm_fault_lower+0x41
end trace frame: 0xffff80002170dc10, count: 0
ddb> show panic
*cpu0: HP: artificial panic on timeout!

ddb> show registers
rdi                                0
rsi                             0x14
rbp               0xffff80002170d4d8
rbx               0xffff80002170d5c0
rdx                            0x3fd
rcx               0x4e00000000071002
rax                             0x29
r8                 0x101010101010101
r9                0x8080808080808080
r10               0xffff80002170d510
r11                              0x8
r12               0xfffffd807e923e60
r13                             0x30
r14                                0
r15               0xffffffff813f9768    vga_accessops+0x208b8
rip               0xffffffff8121424e    db_enter+0x5
cs                               0x8
rflags                         0x202
rsp               0xffff80002170d4d8
ss                                 0
db_enter+0x5:   popq    %rbp
```

Here is simple patch how we can confirm that there is memory corruption:
```diff
diff -u -p -r1.136 wdc.c
--- dev/ic/wdc.c	31 Dec 2019 10:05:32 -0000	1.136
+++ dev/ic/wdc.c	28 May 2023 08:24:04 -0000
@@ -883,8 +883,10 @@ wdcstart(struct channel_softc *chp)
 		return;
 	}
 
+	printf("HP: xfer=%p orig chp=%p\n",xfer,chp);
 	/* adjust chp, in case we have a shared queue */
 	chp = xfer->chp;
+	printf("HP: xfer=%p xfer->chp=%p\n",xfer,chp);
 
 	if ((chp->ch_flags & WDCF_ACTIVE) != 0 ) {
 		return; /* channel already active */
```

And here results:
```
HP: xfer=0xfffffd807e020c38 orig chp=0xffff80000007c168
HP: xfer=0xfffffd807e020c38 xfer->chp=0xffff80000007c168
HP: xfer=0xfffffd807e020c38 orig chp=0xffff80000007c168
HP: xfer=0xfffffd807e020c38 xfer->chp=0x6e1e3d12d428657b
kernel: protection fault trap, code=0
Stopped at      wdcstart+0x49:  movl    0x58(%r15),%eax
ddb> trace
wdcstart(ffff80000007c168,ffff80000007c168,ffff80000007c168,fffffd807e020c38,10,ffff800021707a90)
 at wdcstart+0x49
wdc_atapi_the_machine(ffff80000007c168,fffffd807e020c38,2,ffff80000007c168,ffff80000007c168,fffffd807e020c38)
 at wdc_atapi_the_machine+0x14a
wdc_atapi_intr(ffff80000007c168,fffffd807e020c38,1,ffff80000007c168,fffffd807e020c38,ffff80000007c168)
 at wdc_atapi_intr+0x47
wdcintr(ffff80000007c168,ffff80000007c168,0,0,6,1)
 at wdcintr+0xaeintr_handler(ffff800021707bf0,ffff800000065500,ffff800000065680,0,ffffffff81212216,ffff800021707be0)
 at intr_handler+0x26
Xintr_ioapic_edge14_untramp(0,ffffff9c,ffffffff81483770,0,ffff8000216cd060,75f3d68ef248)
 at Xintr_ioapic_edge14_untramp+0x18f
ndinitat(ffff8000216cd060,ffffffffffffff9c,2e96cea10,75f3d68ef248,0,ffff8000216cd060)
 at ndinitat
syscall(ffff800021707ef0,ffff800021707ef0,0,ffff8000216cd060,0,0)
 at syscall+0x201
Xsyscall(6,26,5,26,2e96cea10,0)
 at Xsyscall+0x128
end of kernel
end trace frame: 0x75f3d68ef2f0, count: -9
ddb> 
```

Finally found workaround - both ACPI & HPET
- https://man.openbsd.org/acpihpet.4
has to be enabled to avoid timeout and trap. Awaiting for feedback...
- details are here:
  - https://marc.info/?l=openbsd-bugs&m=168537353225613&w=2


# Clock info from sysctl using RAMDISK_CD kernel

On already installed system with full kernel it is easy
to get all clock information using just sysctl, for example:

```bash
sysctl  | grep -E '^kern.*(timecount|clockrate)'

kern.clockrate=tick = 10000, hz = 100, profhz = 1000, stathz = 100
kern.timecounter.hardware=pvclock0
kern.timecounter.choice=i8254(0) pvclock0(1500) acpitimer0(1000)
kern.timeout_stats=added = 10600, cancelled = 90, deleted = 805, \
 late = 32, pending = 29, readded = 211, scheduled = 3563, \
 rescheduled = 70, run_softclock = 9787, run_thread = 501, \
 softclocks = 6882, thread_wakeups = 449
```

However, when you try same `sysctl` command on installation CD (which uses `bsd.rd` special ramdisk
kernel - you will be surprised with very short output:
```bash
sysctl

kern.osrelease=7.3
hw.machine=amd64
hw.model=Intel(R) Celeron(R) CPU N3450 @ 1.10GHz
hw.product=Standard PC (i440FX + PIIX, 1996)
hw.disknames=cd0:,sd0:06f652dc156e63c6,rd0:fde630bc293de162
hw.ncpufound=1
```
Yes - there are total 6 entries only.

How is that possible? There are 2 (yes two!) reasons:

1. ramdisk uses special light version of sysctl command - source
   is under `/usr/src/distrib/special/sysctl/sysctl.c`,
   while full version on installed system is under
   `/usr/src/sbin/sysctl/sysctl.c`
2. there is special `option SMALL_KERNEL` in case of RAMDISK and
   various parts of kernel are omitted to make it smaller (!)

Here is simple patch, how to add `kern.clockrate` and `kern.timecounter.*`
to "special" version of sysctl:

```diff
Index: distrib/special/sysctl/sysctl.c
===================================================================
RCS file: /cvs/src/distrib/special/sysctl/sysctl.c,v
retrieving revision 1.14
diff -u -p -r1.14 sysctl.c
--- distrib/special/sysctl/sysctl.c	4 Jun 2021 00:29:15 -0000	1.14
+++ distrib/special/sysctl/sysctl.c	30 May 2023 17:55:37 -0000
@@ -44,10 +44,21 @@ struct var {
 
 int	pstring(struct var *);
 int	pint(struct var *);
+int	pclock(struct var *);
 
 struct var vars[] = {
 	{ "kern.osrelease", pstring, 2,
 	    { CTL_KERN, KERN_OSRELEASE }},
+	{ "kern.clockrate", pclock, 2,
+	    { CTL_KERN, KERN_CLOCKRATE }},
+	{ "kern.timecounter.hardware", pstring, 3,
+	    { CTL_KERN, KERN_TIMECOUNTER, KERN_TIMECOUNTER_HARDWARE }},
+	{ "kern.timecounter.choice", pstring, 3,
+	    { CTL_KERN, KERN_TIMECOUNTER, KERN_TIMECOUNTER_CHOICE }},
+	{ "kern.timecounter.tick", pint, 3,
+	    { CTL_KERN, KERN_TIMECOUNTER, KERN_TIMECOUNTER_TICK }},
+	{ "kern.timecounter.timestepwarnings", pint, 3,
+	    { CTL_KERN, KERN_TIMECOUNTER, KERN_TIMECOUNTER_TIMESTEPWARNINGS }},
 	{ "hw.machine", pstring, 2,
 	    { CTL_HW, HW_MACHINE }},
 	{ "hw.model", pstring, 2,
@@ -66,6 +77,27 @@ struct var vars[] = {
 
 int	nflag;
 char	*name;
+
+/* Maximum size object to expect from sysctl(2) */
+#define SYSCTL_BUFSIZ	8192
+
+int	pclock(struct var *v)
+{
+	char buf[SYSCTL_BUFSIZ];
+	size_t len = sizeof(buf);
+
+	if (sysctl(v->mib, v->nmib, buf, &len, NULL, 0) != -1) {
+		struct clockinfo *clkp = (struct clockinfo *)buf;
+
+		if (nflag == 0)
+			printf("%s=", v->name);
+		(void)printf(
+		    "tick = %d, hz = %d, profhz = %d, stathz = %d\n",
+		    clkp->tick, clkp->hz, clkp->profhz, clkp->stathz);
+		return (0);
+	}
+	return (1);
+}
 
 int
 pint(struct var *v)
```

You can quickly build it (preferably as non-root user) using:
```bash
cd /usr/src/distrib/special/sysctl
make obj # do this only on first build
make
obj/sysctl
```

However be beware that `bsd.rd` may have some sysctl missing. Good news is
that all public sysctl calls are very well described on
official manual page: [sysctl(2)](https://man.openbsd.org/sysctl.2)


Sample outputs:

- bare metal machine, (mostly) standard full kernel, MSI-7250, AMD X2, 8GB RAM, AHCI SATA + SSD disk:

  ```
  OpenBSD 7.3 (HPCLEAN.MP) #0: Thu May 25 17:34:56 CEST 2023
      root@openbsd-ssd.example.com:/usr/src/sys/arch/amd64/compile/HPCLEAN.MP
  
  sysctl  | grep -E '^kern.*(timecount|clockrate)'
  
  kern.clockrate=tick = 10000, hz = 100, profhz = 1000, stathz = 100
  kern.timecounter.tick=1
  kern.timecounter.timestepwarnings=0
  kern.timecounter.hardware=acpihpet0
  kern.timecounter.choice=i8254(0) acpihpet0(1000) acpitimer0(1000)
  ```

- KVM host, with ACPI=on, HPET=off (problematic configuration):

  ```
  OpenBSD 7.3-stable (RAMDISK_CD) #6: Tue May 30 20:08:41 CEST 2023
      ssduser@openbsd-ssd.example.com:/usr/src/sys/arch/amd64/compile/RAMDISK_CD
  
  # sysctl
  kern.osrelease=7.3
  kern.clockrate=tick = 10000, hz = 100, profhz = 1000, stathz = 100
  kern.timecounter.hardware=i8254
  kern.timecounter.choice=i8254(0)
  kern.timecounter.tick=1
  kern.timecounter.timestepwarnings=0
  hw.machine=amd64
  hw.model=Intel(R) Celeron(R) CPU N3450 @ 1.10GHz
  hw.product=Standard PC (i440FX + PIIX, 1996)
  hw.disknames=cd0:,sd0:06f652dc156e63c6,rd0:38549a5b73f99166
  hw.ncpufound=1
  ```

- notice different hardware
- and here is working KVM configuration ACPI=on, HPET=on:

  ```
  OpenBSD 7.3-stable (RAMDISK_CD) #6: Tue May 30 20:08:41 CEST 2023
      ssduser@openbsd-ssd.example.com:/usr/src/sys/arch/amd64/compile/RAMDISK_CD

  # sysctl
  kern.osrelease=7.3
  kern.clockrate=tick = 10000, hz = 100, profhz = 1000, stathz = 100
  kern.timecounter.hardware=acpihpet0
  kern.timecounter.choice=i8254(0) acpihpet0(1000)
  kern.timecounter.tick=1
  kern.timecounter.timestepwarnings=0
  hw.machine=amd64
  hw.model=Intel(R) Celeron(R) CPU N3450 @ 1.10GHz
  hw.product=Standard PC (i440FX + PIIX, 1996)
  hw.disknames=cd0:,sd0:06f652dc156e63c6,rd0:38549a5b73f99166
  hw.ncpufound=1
  ```

So now we know - RAMDISK kernel works well when acpihpet clock is used and has
timeout issues when i8254 timer is used.

Yes, it is the case - I started new thread:

- https://marc.info/?l=openbsd-bugs&m=168564039922088&w=2

# OpenBSD as GUI Workstation

I plan to evaluate [[Arch Linux]], [[FreeBSD]], [[NetBSD]] and [[OpenBSD]] as alternative
to container dictatorship that is appearing on Linux (not mentioning systemd).
So here is my experience with OpenBSD as workstation.

## Sound support

Official page is here: https://www.openbsd.org/faq/faq13.html

Here is my on-board sound-card - on `MSI-7250` board with `nVidia MCP55` chipset:

```shell
$ dmesg | fgrep Audio

azalia0 at pci0 dev 6 function 1 "NVIDIA MCP55 HD Audio" rev 0xa2: apic 2 int 11
```

> WARNING! When using VM under libvirt/KVM the default `ich6` will not work:
>
> ```bash
> dmesg | fgrep azalia
> azalia0 at pci0 dev 4 function 0 "Intel 82801FB HD Audio" rev 0x01: apic 0 int 11
> azalia0: No codecs found
> ```
>
> What is strange that it is there: https://man.openbsd.org/OpenBSD-7.3/azalia.4
> > Intel 82801FB/GB/H/I/JI (ICH6, ICH7, ICH8, ICH9, ICH10)
> for this libvirt configuration:
>
> ```xml
> <sound model='ich6'>
>   <address type='pci' domain='0x0000' bus='0x00' slot='0x04' function='0x0'/>
> </sound>
> ```
>
> FIX: had luck with this one (see https://libvirt.org/formatdomain.html):
>
> ```xml
> <sound model='ac97'>
>   <address type='pci' domain='0x0000' bus='0x00' slot='0x04' function='0x0'/>
> </sound>
> ```
>
> Now `sndioctl -d` works and dmesg shows:
>
> ```shell
> dmesg | grep -iE '(auich0|ac97)'
> 
> auich0 at pci0 dev 4 function 0 "Intel 82801AA AC97" rev 0x01: apic 0 int 11, ICH
> ac97: codec id 0x83847600 (SigmaTel STAC9700)
> audio0 at auich0
> ```
>
> Wow!

More information is on `man azalia` - link here:

- https://man.openbsd.org/azalia.4

NOTE: to have working audio ensure that daemon [sndiod(8)](https://man.openbsd.org/sndiod.8)
is running (should be default).

To see mixer settings try:
```shell
sndioctl -d                                                                                               

009:input[0].level=0..255 (120)
010:input[1].level=0..255 (120)
011:input[0].mute=0..1 (0)
012:input[1].mute=0..1 (0)
005:output[0].level=0..255 (120)
006:output[1].level=0..255 (120)
007:output[0].mute=0..1 (0)
008:output[1].mute=0..1 (0)
001:server.device=0
002:server.device=1
003:server.device=2
004:server.device=3
```
It looks promising - output levels are non-zero and mute=0 (so should be off).

By following official manual we can try to play sound
using [aucat(1)](https://man.openbsd.org/aucat)
with `aucat -i file.wav`

To get some sound WAV files you can try:
```bash
doas pkg_add asterisk-core-sounds-en-wav
```
To list available files you can try:
```bash
pkg_info -L asterisk-core-sounds-en-wav
```
And finally try (in plain shell - `/bin/sh`):
```bash
for i in /usr/local/share/asterisk/sounds/en/*.wav;do aucat -i $i;done
```

Wow! It works!

Or you can try to install my favourite:
```bash
doas pkg_add mpg123
```

And try my favourite Heavy Metal radio (from [[Arch Linux]]:
```shell
mpg123 http://stream.antenne.de:80/heavy-metal
```

Or even better to record songs for later play (it is OK as long it is for personal use):
```shell
doas pkg_add streamripper
... and ...
```

## X-Window support

You need to have right graphics card. What is right is not easy to define.

Getting running `startx(1)`

- Disclaimer: recommended way to start X-Window is to use `xenodm`, so follow instructions below
  on your own risk!
- you need to ensure that aperture (direct access to card memory) is allowed.
  Here is my content of `/etc/sysctl.conf`:

  ```
  machdep.allowaperture=2 # See xf86(4)
  ```

- please be aware that you are not allowed increase aperture on booted system, because its securelevel
  is > 0 (must be less or equal 0, which is on early boot only). So if you changed `/etc/sysctl.conf`
  you have to reboot your OpenBSD to apply those changes.
- next: X-server must run as root to have bot access to `/dev/xf86` and right to do I/O
  (this privilege is normally rised with `amd64_iopl(2)` call). The later requires root
  privilege unconditionally.
- so I have to do this:

  ```bash
  doas chmod u+s /usr/X11R6/bin/Xorg 
  ls -l /usr/X11R6/bin/Xorg 

   -rwsr-xr-x  1 root  bin  3067520 Mar 25 17:55 /usr/X11R6/bin/Xorg
  ```

- WARNING! Above is security risk (Xorg server is notoriously known for various security bugs)!
- now on local console you should be able to use `startx` - as bonus it will run `fvwm(1)` manager
  which I really like - it is there since early 90ties and it does exactly what it should do.
- this is additional benefit of using `startx` instead of `xenodm` because `xenodm` starts `cwm`
  Window manager as default which I'm no familiar with...
- to see how fast or slow your X-Window are you can run OpenGL demo, command `glxgears` you will
  see current FPS on terminal where you run it.

Useful applications:

- you will likely to need install at least browser, for example:

  ```bash
  doas pkg_add firefox
  ```

- or mp3 player:

  ```bash
  # Warning! Has lot of dependencies
  doas pkg_add xmms2
  ```

How to add Firefox to Fvwm's menu:

- to convert icons from .png to .xpm install ImageMagick using:
  ```shell
  doas pkg_add ImageMagick
  ```
- convert .png to .xpm:
  ```shell
  cd /usr/local/share/pixmaps/
  doas convert -scale 16 firefox.png mini.firefox.xpm
  ```
- copy system wide configuration file to your home directory:
  ```shell
  cp /usr/X11R6/lib/X11/fvwm/.fvwmrc ~/.fvwmrc
  chmod u+w ~/.fvwmrc
  ```
- apply following patch:
  ```
  diff -u /usr/X11R6/lib/X11/fvwm/.fvwmrc .fvwmrc              
  --- /usr/X11R6/lib/X11/fvwm/.fvwmrc	Sat Mar 25 17:58:48 2023
  +++ .fvwmrc	Sat Jun 10 09:45:34 2023
  @@ -5,7 +5,7 @@
   
   # be sure to customize these paths for your installation:
   ModulePath /usr/X11R6/lib/X11/fvwm
  -PixmapPath /usr/X11R6/include/X11/pixmaps
  +PixmapPath /usr/X11R6/include/X11/pixmaps:/usr/local/share/pixmaps
   IconPath   /usr/X11R6/include/X11/bitmaps
   
   EdgeResistance 250 10
  @@ -95,6 +95,7 @@
   ######################## Menus ###################
   AddToMenu RootMenu	"Root Menu"	Title
   +			"XTerm%mini.xterm.xpm%"		Exec exec xterm
  ++			"Firefox%mini.firefox.xpm%"	Exec exec /usr/local/bin/firefox
   #+			"Rxvt"		Exec exec rxvt
   +			""		Nop
   #+			"Remote Logins"	Popup Remote-Logins
  ```

# Unsorted tips

Installing sets after install

> WARNING! It is not that easy as just expanding `set.tar.gz`, because some files have
> different target directories,
> especially those under `/etc` - because of merging files.
>
> So please avoid temptation to just unpack `.tar.gz` somewhoere (I know what I'm talking about)...

Recommended way is described here: https://www.openbsd.org/faq/faq4.html#FilesNeeded

> Adding a File Set After Install
>
> If you chose to skip some file sets at install time,
> you might realize later that you really do need them after all.
> Simply boot `bsd.rd` from your root file system and choose `(U)pgrade`.
> When you get to the list of file sets, select the ones you need.

# Resources

Interesting resources:

- https://www.openbsd.org/innovations.html
- https://man.openbsd.org/gcc-local.1

  - I really appreciate:

  > The `-O2` option does not include -fstrict-aliasing, as this option causes issues on some legacy code.
  > `-fstrict-aliasing` is very unsafe with code that plays tricks with casts, bypassing the already weak
  > type system of C.

  - strict aliasing basically means that two pointers are not allowed to point to same address (data). If
    you violate that - for example write data using 1st pointer and read data using 2nd pointer the compiler
    may not work properly (it may use value cached in register for example). This situation may occur
    even when you write one member of union and read data using other member of same union (!)

- https://playground.boxtec.ch/lib/exe/fetch.php/publ/practical_gsec_2508.pdf

