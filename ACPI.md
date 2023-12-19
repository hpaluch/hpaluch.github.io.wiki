# ACPI

> WARNING!
>
> ACPI is complex topic and I'm just barely touching surface... I apologise if there are any inaccuracies
> in this article...

[ACPI](https://en.wikipedia.org/wiki/Advanced_Configuration_and_Power_Interface) is
standard to enumerate hardware on PCs. Main use is to allow discovery of hardware
that is not Plug and Play. It also plays central role on UEFI that is (unfortunately) replacing
BIOS.

ACPI was first supposed to just replace (APM - Advanced Power Management). So
Windows 2000 used it, for example, to power off machine after shutdown.
However later it was vastly extended to also add hardware enumeration - similar
purpose as DTS trees that are used to describe hardware on many Power and ARM machines,
where often there is no BIOS nor UEFI, just some kind of loader that typically
loads U-Boot from Flash and this later loads and runs Linux kernel. 

However ACPI is complex topic which has unfortunate effect that even today
there are many buggy implementations, (I remember that Windows 2000 rather
completely ignored ACPI implementation before 1998, because they were mostly
unusable).

# How to dump ACPI

Install `acpidump` command:
```shell
# installation for Ubuntu 22.04 LTS:
sudo apt-get install acpica-tools
# installation for openSUSE LEAP 15.5
sudo zypper in acpica
```

How to dump ACPI tables as text/hexdump:
```
sudo acpidump
```

To just show table summaries (example for ZOTAC PC in BIOS mode - strangely there is even UEFI table)

```shell
# example for Zotac PC in BIOS mode:
sudo acpidump -s
ACPI: SSDT 0x0000000000000000 00072B (v02 CpuRef CpuSsdt  00003000 INTL 20120913)
ACPI: MCFG 0x0000000000000000 00003C (v01 ALASKA A M I    01072009 MSFT 00000097)
ACPI: APIC 0x0000000000000000 000084 (v03 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: SSDT 0x0000000000000000 0016E9 (v01 Intel_ Platform 00001000 INTL 20120913)
ACPI: NHLT 0x0000000000000000 001A50 (v00 INTEL  EDK2     00000002      01000013)
ACPI: UEFI 0x0000000000000000 000042 (v01 ALASKA A M I    00000000      00000000)
ACPI: DSDT 0x0000000000000000 007C5C (v02 ALASKA A M I    01072009 INTL 20120913)
ACPI: SSDT 0x0000000000000000 002760 (v02 SaSsdt SaSsdt   00003000 INTL 20120913)
ACPI: WSMT 0x0000000000000000 000028 (v00 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: LPIT 0x0000000000000000 00005C (v01 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: SSDT 0x0000000000000000 00032D (v02 PmRef  Cpu0Tst  00003000 INTL 20120913)
ACPI: DBG2 0x0000000000000000 000072 (v00 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: WDAT 0x0000000000000000 000104 (v01                 00000000      00000000)
ACPI: SSDT 0x0000000000000000 00039D (v02 PmRef  Cpu0Ist  00003000 INTL 20120913)
ACPI: DMAR 0x0000000000000000 0000A8 (v01 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: FACP 0x0000000000000000 000114 (v06 ALASKA A M I    01072009 AMI  00010013)
ACPI: FPDT 0x0000000000000000 000044 (v01 ALASKA A M I    01072009 AMI  00010013)
ACPI: SSDT 0x0000000000000000 000B53 (v02 INTEL  UsbCTabl 00000003 BRXT 0100000D)
ACPI: NPKT 0x0000000000000000 000065 (v01 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: MSDM 0x0000000000000000 000055 (v03 ALASKA A M I    01072009 AMI  00010013)
ACPI: PRAM 0x0000000000000000 000030 (v01 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: DBGP 0x0000000000000000 000034 (v01 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: HPET 0x0000000000000000 000038 (v01 INTEL  EDK2     00000003 BRXT 0100000D)
ACPI: SSDT 0x0000000000000000 00017C (v02 PmRef  ApTst    00003000 INTL 20120913)
ACPI: FIDT 0x0000000000000000 00009C (v01 ALASKA A M I    01072009 AMI  00010013)
ACPI: FACS 0x0000000000000000 000040
ACPI: SSDT 0x0000000000000000 00015F (v02 PmRef  ApIst    00003000 INTL 20120913)
ACPI: SSDT 0x0000000000000000 00008D (v02 PmRef  ApCst    00003000 INTL 20120913)
ACPI: SSDT 0x0000000000000000 000102 (v02 PmRef  Cpu0Cst  00003001 INTL 20120913)
```

How to dump ACPI files to binary `.dat` tables:
```
mkdir binary-tables
cd binary-tables
ls -1 *.dat | wc -l
# 29 dat files create for Zotac
```

You may ask what are those binary `.dat` for. It seems
that they can be used for `acpiexec` command (rather do NOT run
it as root) that contains ACPI interpreter. But I must admit
that I don't understand it yet...


# Resources

Currently studying:

- https://www.intel.com/content/www/us/en/developer/topic-technology/open/acpica/documentation.html
- https://cdrdv2-public.intel.com/772726/acpica-reference-19.pdf
- https://uefi.org/sites/default/files/resources/ACPI_Spec_6_4_A_final_Aug29.pdf
- https://uefi.org/sites/default/files/resources/ACPI_Spec_6_5_Aug29.pdf



