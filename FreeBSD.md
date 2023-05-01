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

## Workaround: Using PCI SATA controller

Now confirmed - when I attach disk to this antique PCI SATA
controller - then FreeBSD can be installed without any issue:

```
atapci4: <SiI 3112 SATA150 controller>
  port 0xdc00-0xdc07,0xd880-0xd883,0xd800-0xd807,0xd480-0xd483,0xd400-0xd40f
  mem 0xfcfffc00-0xfcfffdff
  irq 16 at device 1.0 on pci1
```
No longer FS corruption observed.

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


# FreeBSD firewall

Unlike other BSD systems (where `pf` is used), FreeBSD uses `ipfw`
as default - see https://docs.freebsd.org/en/books/handbook/firewalls/

Here is simple snippet, that I use in `/etc/rc.conf` to allow only
SSH access from single IP address:
```shell
# https://docs.freebsd.org/en/books/handbook/firewalls/
firewall_enable="YES"
firewall_type="workstation"
firewall_myservices="22/tcp"
# replace "192.168.0.X" with your allowed client address
firewall_allowservices="192.168.0.X"
# see /var/log/security for firewall log
firewall_logdeny=YES
```
To see current rules you can try `ipfw list`

To see what is happening under hood and how are rules constructed
please look direclty into `/etc/rc.firewall` script.

# Downloading sources

To download sources using git, see https://docs.freebsd.org/en/books/handbook/mirrors/#git
Please note, that git will transfer around 1.5GB of files (tested on Nov 2022)

# Example disk layout

I have installed FreeBSD 13.1 under Proxmox VE 7.2-11 (KVM) using:
- CPU: 1x `kvm64` (not recommended but good for portability - if you plan
  to use same VM on different servers.
- 2GB RAM
- VirtioBlk disk, 16GB
- VirtioNet network card

Here is partitioning as seen by fdisk:
```
fdisk vtbd0

******* Working on device /dev/vtbd0 *******
parameters extracted from in-core disklabel are:
cylinders=33288 heads=16 sectors/track=63 (1008 blks/cyl)

Figures below won't work with BIOS for partitions not in cyl 1
parameters to be used for BIOS calculations are:
cylinders=33288 heads=16 sectors/track=63 (1008 blks/cyl)

Media sector size is 512
Warning: BIOS sector numbering starts with sector 1
Information from DOS bootblock is:
The data for partition 1 is:
sysid 165 (0xa5),(FreeBSD/NetBSD/386BSD)
    start 64, size 33554368 (16383 Meg), flag 80 (active)
	beg: cyl 0/ head 1/ sector 2;
	end: cyl 1023/ head 255/ sector 63
The data for partition 2 is:
<UNUSED>
The data for partition 3 is:
<UNUSED>
The data for partition 4 is:
<UNUSED>
```
And disklabel with root filesystem and swap:
```
disklabel vtbd0s1
# /dev/vtbd0s1:
8 partitions:
#          size     offset    fstype   [fsize bsize bps/cpg]
  a:   29360128          0    4.2BSD        0     0     0
  b:    4194240   29360128      swap                    
  c:   33554368          0    unused        0     0     # "raw" part, don't edit
```

# How to see listening sockets

In FreeBSD only `sockstat` command provides information which process
is listening on which port (`netstat` can show sockets but not processes. For example:
```shell
$ sockstat -l -P tcp,udp

USER     COMMAND    PID   FD PROTO  LOCAL ADDRESS         FOREIGN ADDRESS      
root     sshd       832   3  tcp6   *:22                  *:*
root     sshd       832   4  tcp4   *:22   
```

NOTE: Other BSD systems use `fstat` to show both open files and
sockets including listening.

# Resources

* [[ZFS]]


