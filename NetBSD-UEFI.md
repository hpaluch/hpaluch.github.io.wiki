# NetBSD UEFI

NetBSD supports UEFI firmware (BIOS replacement) and work very well even under Hyper-V

# Hyper-V UEFI installation

Worked pretty well without any issue.

Tested Host:
- HW: MSI-7250 board, AMD Opteron X2 dual core, 8GB RAM
- OS Hypervisor: Windows Server 2012R2 with Hyper-V Role and Hyper-V Manager

Tested Guest:
- NetBSD 10 RC1
- UEFI Mode (knowns as "Generation 2" under Hyper-V)

How I installed it:

```shell
curl -fLO https://cdn.netbsd.org/pub/NetBSD/NetBSD-10.0_RC1/images/NetBSD-10.0_RC1-amd64-install.img.gz
gzip -dkv NetBSD-10.0_RC1-amd64-install.img.gz
# WARNING! Conversion must be done at NON-NTFS filesystem (FAT32 or exFAT), probably
# due broken sparese files support in QEMU
qemu-img convert -p -f raw -O vhdx NetBSD-10.0_RC1-amd64-install.img nbsd10rc1-install.vhdx
```

* Now copy `nbsd10rc1-install.vhdx` to target Hyper-V disk where it will be used.
  IMPORTANT! Target must be on NTFS (Hyper-V depends on specific NTFS features to run VM!)
* Also create new empty VHDX for installation Target (where we will install NetBSD).
  Here is Windows PowerShell example:

```ps
$vhd="C:\Hyper-V\Virtual Disks\nbsd10rc1-uefi.vhdx"
new-vhd -Path $vhd -Dynamic -SizeBytes 30GB -BlockSizeBytes 1MB `
   -LogicalSectorSizeBytes 512 -PhysicalSectorSizeBytes 4096
```

Important: I use block-size 1MB (default is 32MB) to avoid excessive VHDX size (because with 32MB blocks,
there has to be 32MB of all zeroes to reclaim such block as unused - which is very unlikely).

New in Hyper-V create VM and specify:
- 1 or more CPU
- Generation 2 (UEFI)
- 2GB RAM (or more)
- attach existing disk - and specify full path to target disk, in my
  case `C:\Hyper-V\Virtual Disks\nbsd10rc1-uefi.vhdx` (there we will install NetBSD)
- after Finish select "SCSCI controller" and
  Add existing disk - this time `nbsd10rc1-install.vhdx` (this contains NetBSD installation files)
- now go to Firmware
  - disable "Secure" Boot (!)
  - ensure that boot order is
    1. `nbsd10rc1-uefi.vhdx` (empty disk where will be NetBSD installed)
    2. `nbsd10rc1-install.vhdx` NetBSD installation disk
    3. Network (not used, but I don't know how to remove it)

And start VM - the installation should proceed fine without any issues...

