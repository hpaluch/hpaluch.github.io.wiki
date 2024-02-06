# Zotac Nano notes

After several years without issues (not counting integrated M.2 SSD that was gone after 2 years).
using
- [ZOTAC CI327 Nano](https://www.zotac.com/us/product/mini_pcs/ci327-nano) passive cooled PC
    with 4GB RAM, 32GB SSD, and external 1TB USB disk (for VirtualBox images)
- preinstalled Windows 10 Home N, 64-bit 

Things are now crumbling:
- sometimes on power-on there are long beeps (power-cycle helps)...
- occasional font corruption (characters disappearing) under openSUSE 15.5 LEAP, XFCE
- occasional freeze of computer needing power cycle. At boot time found:

```
mcelog[755]: mcelog: Family 6 Model 92 CPU: only decoding architectural errors
mcelog[755]: mcelog: Family 6 Model 92 CPU: only decoding architectural errors
mcelog[755]: Hardware event. This is not a software error.
mcelog[755]: MCE 0
mcelog[755]: CPU 0 BANK 4
mcelog[755]: ADDR fef13580
mcelog[755]: TIME 1707243278 Tue Feb  6 19:14:38 2024
mcelog[755]: MCG status:
mcelog[755]: MCi status:
mcelog[755]: Uncorrected error
mcelog[755]: MCi_ADDR register valid
mcelog[755]: Processor context corrupt
mcelog[755]: MCA: Internal unclassified error: 408
mcelog[755]: Running trigger `unknown-error-trigger' (reporter: unknown)
mcelog[755]: STATUS a600000000020408 MCGSTATUS 0
mcelog[755]: MCGCAP c07 APICID 0 SOCKETID 0
mcelog[755]: MICROCODE 48
mcelog[755]: CPUID Vendor Intel Family 6 Model 92 Step 9
```

Some search results:
- useless support from Intel: https://community.intel.com/t5/Processors/Intel-Celeron-N3450-throws-an-error-while-booting-the-system/m-p/421105



