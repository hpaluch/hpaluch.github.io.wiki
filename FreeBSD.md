# FreeBSD notes

My first encounter with FreeBSD was around '95 with version 2.x.
Originally I happily used Linux distribution MCC Interim 1.0+ with kernel
1.0.4 on AMD 386SX machine with 4MB of RAM and 40MB IDE IBM disk.

However Linux kernel 1.2.x introduced serious issues:
* it crashed on 1st access on Floppy driver, because of DMA overrun (kernel 1.0.x
  worked without problems on same HW). This was many years later found and fixed.
* Linux console started to be terribly slow - especially when using colors compared to 
  kernel 1.0.x

FreeBSD has always pretty fast console with fully working scrollback (using Scroll-Lock),
while Linux used ugly hack (that prevent scrollback after flipping to another console
and back) and even that hack was removed entirely recently.
However I later returned to Linux because it was simply not possible to maintain
system by downloading sources and rebuilding everything from scratch (in those times the
only option to keep FreeBSD up to date).

So many years later (frustrated with systemd, snapcrap and flatpack future)
I decided it to try it again using (`FreeBSD-13.1-RELEASE-amd64-disc1.iso`)
on old MSI with NVidia chipsset MCP55. However I'm simply not lucky - I was immediately
hit with random files corruptions - even just reboot was enough to corrupt some additional
files. It seems to be known issue with FreeBSD and NVidia MCP55 chipset as can be seen
on:
- https://lists.freebsd.org/pipermail/freebsd-stable/2008-July/043427.html
- https://svnweb.freebsd.org/base/head/sys/dev/ata/chipsets/ata-nvidia.c?revision=198479&view=markup
- https://svnweb.freebsd.org/base/head/sys/dev/ata/chipsets/ata-nvidia.c?r1=198479&r2=198478&pathrev=198479
- https://bugs.freebsd.org/bugzilla/show_bug.cgi?id=121396
- https://lists.freebsd.org/pipermail/freebsd-hackers/2015-May/047752.html
And because this chipset is obsolete it is unlikely that it will be resolved.

However out of curiosity I can try other SATA controller (I have somewhere 
PCI SATA Controller made by Silicon Image (SII) - so I can try it and
rule out if MCP55 is cause of corruption or not.

# How to detect FS corruption

In my case it started simply with crashing some programs (Signal 11) on boot including SSHd (which
is a bit unfortunate. On 2nd installation there was corrupted `/usr/lib/libarchive.so.7`
so I was unable to work with any archives - however it worked to copy this file
from installation DVD to system. The broken libarchive caused SIGBUS instead.
Also there was corrupted `/usr/share/misc/termcap.db` so I quickly
learned that it can be recreated with `cap_mkdb termcap`.

You can run this command to verify most files in installed BSD:
```bash
freebsd-update IDS
```
If your system  has just few corrupted files, you can mount installation DVD and
copy those files directly from DVD (there is live filesystem and fortunately
it seems to have same binaries as installed system). Also copy of few essential
binaries should be under `/rescue` folder of your system.

If your system is still enough usable you can even copy or extract somewhere
installation `*.txz` archives from DVD's '/usr/freebsd-dist/` folder



