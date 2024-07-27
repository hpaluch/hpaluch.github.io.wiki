# OmniOS

OmniOS is minimal (Open)Solaris based system - it installs on ZFS. To quote
homepage: https://omnios.org/

> The Open Source Enterprise Server OS with just the features you need. 

Please note that OpenSolaris community is centered around several projects:
- Illumos: open source base for OpenSolaris distributions: https://illumos.org/ - but no binaries or installation ISO
- OpenIndiana: most complete distribution based on Illumos source on https://www.openindiana.org/
- OmniOS - lightweight specialized server distribution from Illumos sources on: https://omnios.org/
- Tribblix - distribution with several GUI environments (XFCE, MATE< Enlightenment,...) on http://www.tribblix.org/about.html

Tested: 
- download page: https://omnios.org/download.html
- download URL: https://downloads.omnios.org/media/stable/omnios-r151050e.iso

Tested as VM under Proxmox (1 CPU, 2GB RAM), BIOS mode, SPICE graphics (actually used just VGA
text mode, but it is required to enable Spice console in Proxmox)

> WARNING!
>
> When booted in GUI mode (default) I was unable to see menu entries (they were very dark blue on black).
> I resolved that problem by switching mode to text in OS Loader menu.

Please see 
- https://omnios.org/setup/freshinstall.html
- https://omnios.org/info/getstarted.html
as basic guides.


Tip: there is no `top` utility on default install (can be installed with `pkg install top`) - you can use similar
`prstat`. To get administrator access you should use `pfexec COMMAND` (similar to `sudo` on other systems).

I was unable to test virtualization support:
- did not find `kvmadm` anymore
- `bhyve` does not support my CPU (AMD Opteron X2), because there is no "nested paging" support

Currently I'm unable to install bare-metal, because my NVidia MCP55 LAN card is not on driver list (however
MCP55 SATA controller has driver there).

There exist 3rd party drivers on http://freenicdrivers.la.coocan.jp/ - with "nfo" drivers - but  not sure
if there is also my MCP55 card supported. I did not test it yet...


