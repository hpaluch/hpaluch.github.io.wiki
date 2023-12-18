# OpenBSD on UEFI

Here is my _early_ experience with OpenBSD on UEFI.

# Common notes

Only `.img` (raw disk for USB stick, etc.) supports both BIOS and UEFI. In my example I used:
- https://cdn.openbsd.org/pub/OpenBSD/7.4/amd64/install74.img

> NOTE: OpenBSD ISO images work in BIOS mode only. You may not use them for UEFI.

## Fixing insane screen resolution

OpenBSD wscons by default switches to maximum available resolution - which is totally insane.
Here is what resolution is used under Proxmox 8.1-3:

```
# from dmesg:
efifb0 at mainbus0: 2048x2048, 32bpp
```

To fix it to mode 2 (800x600) under Proxmox you can use:

a) when in boot (prompt `boot>` loader try:
   ```
   # command below will list available modes
   machine gop
   # command below will force mode 2 (800x600):
   machine gop 2
   boot
   ```

b) to make this change persistent, try:
   ```
   # after boot run as root:
   echo "machine gop 2" >> /etc/boot.conf
   ```


# Hyper-V Generation 2

Does not work in my case - there is hidden panic message.

Hypervisor: Windows Server 2012R2 with Hyper-V Role, Generation 2 (UEFI)
Guest: `OpenBSD 7.4/amd64`

Here is how to get debugger with panic:
- before starting VM create Virtual COM port - in PowerShell:
  ```ps
  Set-VMComPort VM_NAME 1 \\.\pipe\HyperPipe
  ```
- now start VM and press space to halt `boot>` prompt
- run Putty and select connection type `Serial` and enter `\\.\pipe\HyperPipe`
  as `Serial line` name
- now back on Hyper-V in `boot>` type:
  ```
  set tty com0
  ```
- you should see now prompt in Putty.
- now in Putty type just `boot` and press ENTER
- after while you should see early boot and panic.

```
>> OpenBSD/amd64 BOOTX64 3.65
boot> boot
NOTE: random seed is being reused.
booting hd0a:/bsd: 17155404+4137992+360640+0+1241088 [1318297+128+1317840+101117                                                                      4]=0x1952bd8
entry point at 0x1001000
[ using 3648472 bytes of bsd ELF symbol table ]
Copyright (c) 1982, 1986, 1989, 1991, 1993
        The Regents of the University of California.  All rights reserved.
Copyright (c) 1995-2023 OpenBSD. All rights reserved.  https://www.OpenBSD.org

OpenBSD 7.4 (GENERIC) #1336: Tue Oct 10 08:52:22 MDT 2023
    deraadt@amd64.openbsd.org:/usr/src/sys/arch/amd64/compile/GENERIC
real mem = 1036947456 (988MB)
avail mem = 985964544 (940MB)
random: good seed from bootblocks
mpath0 at root
scsibus0 at mpath0: 256 targets
mainbus0 at root
bios0 at mainbus0: SMBIOS rev. 2.4 @ 0x3fdf1000 (12 entries)
bios0: vendor Microsoft Corporation version "Hyper-V UEFI Release v1.0" date 11/                                                                      26/2012
bios0: Microsoft Corporation Virtual Machine
efi0 at bios0: UEFI 2.3.1
efi0: EDK II rev 0x10000
acpi0 at bios0: ACPI 4.0
acpi0: sleep states S0 S5
acpi0: tables DSDT FACP APIC OEM0 WAET OEM1 SRAT BGRT
acpi0: wakeup devices
acpitimer0 at acpi0: 3579545 Hz, 32 bits
acpimadt0 at acpi0 addr 0xfee00000
ioapic0 at mainbus0: apid 1 pa 0xfec00000, version 11, 24 pins
cpu0 at mainbus0: apid 0 (boot processor)
cpu0: AMD Athlon(tm) 64 X2 Dual Core Processor 3800+, 2000.21 MHz, 0f-4b-02
cpu0: FPU,VME,DE,PSE,TSC,MSR,PAE,MCE,CX8,APIC,SEP,MTRR,PGE,MCA,CMOV,PAT,PSE36,CF                                                                      LUSH,MMX,FXSR,SSE,SSE2,SSE3,CX16,HV,NXE,MMXX,FFXSR,LONG,3DNOW2,3DNOW,LAHF,CMPLEG                                                                      ,AMCR8
cpu0: 64KB 64b/line 2-way D-cache, 64KB 64b/line 2-way I-cache
cpu0: 512KB 64b/line 16-way L2 cache
cpu0: smt 0, core 0, package 0
mtrr: Pentium Pro MTRR support, 8 var ranges, 88 fixed ranges
cpu0: apic clock running at 200MHz
acpihve0 at acpi0
LoadTable: RootPathString unsupported
0034 Called: \_SB_._INI
0034 Called: \_SB_._INI
panic: aml_die aml_loadtable:3746
Stopped at      db_enter+0x14:  popq    %rbp
    TID    PID    UID     PRFLAGS     PFLAGS  CPU  COMMAND
*     0      0      0     0x10000      0x200    0  swapper
db_enter(10,ffffffff829595c0,206,8,ffffffff810a7464,ffffffff829595c0) at db_enter+0x14
panic(ffffffff820e1ea4,ffffffff820e1ea4,ffffffff8209af6a,ea2,ffffffff824648c2,ffffffff829595d0)
 at panic+0xbc
_aml_die(ffffffff8209af6a,ea2,ffffffff820c2a62,ffffffff8209af6a,ffff80000002e148,ffff80000002e158)
 at _aml_die+0x3e7
aml_loadtable(ffff800000029400,ffff80000002e138,ffff80000002e148,ffff80000002e158,ffff80000002e168,ffff80000002e178)
 at aml_loadtable+0x1f0
aml_parse(ffff800000041088,54,ffff800000041088,ffff800000041088,879f7ef9c52ef73f,ffff800000041088)
 at aml_parse+0xab5
aml_eval(0,ffff800000030288,74,0,0,0) at aml_eval+0x301
aml_evalnode(ffff800000029400,ffff800000030208,0,0,0,ffff800000029400) at aml_evalnode+0xb8
acpi_inidev(ffff800000030208,ffff800000029400,8bc8784918d086d,ffffffff81fd3390,ffff800000029400,ffffffff820cbd0f)
 at acpi_inidev+0x6e
aml_find_node(ffff80000002be08,ffffffff820cbd0f,ffffffff81fd3390,ffff800000029400,494220457a35766c,ffffffff81fd3390)
 at aml_find_node+0x84
aml_find_node(ffffffff8258aa30,ffffffff820cbd0f,ffffffff81fd3390,ffff800000029400,494220457a0b50ba,ffffffff82959a80)
 at aml_find_node+0xd1
acpi_attach_common(ffff800000029400,3fdfa014,a24e45205ce17d27,ffff80000002b500,ffffffff82959ca0,ffffffff824a68b0)
 at acpi_attach_common+0x607
config_attach(ffff80000002b500,ffffffff82475700,ffffffff82959ca0,ffffffff812e9e00,ab2add4703b7f388,ffffffff82959c60)
 at config_attach+0x1f4
bios_attach(ffff80000002b480,ffff80000002b500,ffffffff82959dc8,ffff80000002b480,e5d1055d1262c564,ffff80000002b480)
 at bios_attach+0x77e
config_attach(ffff80000002b480,ffffffff8246fc00,ffffffff82959dc8,ffffffff810fa460,ab2add470396d9ea,ffffffff82959dc8)
 at config_attach+0x1f4
end trace frame: 0xffffffff82959e70, count: 0
https://www.openbsd.org/ddb.html describes the minimum info required in bug
reports.  Insufficient info makes it difficult to find and fix bugs.
ddb>
```

and that's all so far...

# Proxmox VE

You have to create two disks (used Virtio BLK)
1. target disk for installation (used 25GB)
2. installation disk (1GB)

Here is output of `qm config VM_ID`:

```yaml
agent: 1
bios: ovmf
boot: order=virtio0;virtio1
cores: 1
cpu: host
efidisk0: local-lvm:vm-101-disk-0,efitype=4m,size=4M
hotplug: 0
ide2: none,media=cdrom
memory: 2048
meta: creation-qemu=8.1.2,ctime=1702896927
name: obsd74-uefi
net0: virtio=BC:24:11:F0:EA:5D,bridge=vmbr0
numa: 0
ostype: l26
scsihw: virtio-scsi-single
smbios1: uuid=60c7a4f6-c2ec-46ed-98d2-e923d3231a49
sockets: 1
vga: qxl
virtio0: local-lvm:vm-101-disk-1,cache=unsafe,discard=on,iothread=1,size=25G
virtio1: local-lvm:vm-101-disk-2,discard=on,iothread=1,size=1G
vmgenid: 5fd0f0fd-412c-433b-98c0-1aed5b4fd885
```

Important settings:
- BIOS: Use `OVMF (UEFI)` (the only UEFI mode)
- Machine: Use `i440fx`, found that when using `Q35` the keyboard is not working and you will
  be NOT able to type characters!
- all disks are of type `Virtio BLK`

Before install you have to:
- note empty installation disk - in our case it is this line:
  ```yaml
  virtio1: local-lvm:vm-101-disk-2,discard=on,iothread=1,size=1G
  ```
- copy `install74.img` to that disk, for example (when it is on `lvm-thin`):
  ```shell
  # DOUBLE CHECK of=.... name !!!
  dd if=iso/install74.img bs=1024k of=/dev/pveiron/vm-101-disk-2 status=progress
  ```

# LibVirt virt-manager

Similar to Proxmox:
- Chipset: `i440FX`
- Firmware: `UEFI x86_64 /usr/share/qemu/ovmf-x86_64-ms-code.bin`
- when VM is booted for the first time, press ESC to enter SETUP and
  turn OFF Secure Boot (it is enabled by default which is problem)
  - I did not find knob in Virt-Manager to do that outside VM...



