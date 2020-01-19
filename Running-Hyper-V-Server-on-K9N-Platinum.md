Yes It can be done!

- Tested Hyper-V: `Hyper-V Server 2012`, ISO: `9600.16384.WINBLUE_RTM.130821-1623_X64FRE_SERVERHYPERCORE_EN-US-IRM_SHV_X64FRE_EN-US_DV5.ISO`
- Tested MB: [K9N Platinum, MSI-7250, Rev 1.1](https://www.msi.com/Motherboard/support/K9N_Platinum#down-bios)
- BIOS Version: `MS-7250 V1.11, 4/7/2008` (from `systeminfo`)
- CPU: `AMD64 Family 15 Model 75 Stepping 2 AuthenticAMD ~2000 Mhz` (from `systeminfo`)


Important requirement:
- you must have recent BIOS to support Hyper-V

How to verify:
- Download and run this AMD utility:
  - https://web.archive.org/web/20081127223730/http://www.amd.com/us-en/assets/content_type/utilities/AMD-V_Hyper-V_Compatibility_Check_Utility.zip
- If the utility reports error (in my case that red message that BIOS update is needed) - you need to update BIOS
  or give up.



