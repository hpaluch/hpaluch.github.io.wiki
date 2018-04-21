XenServer 7.4 is complete virtualization package from Xen. It uses well known Xen hypervisor (which is often used in public cloud - including Amazon AWS or few years ago in Rackspace etc.).

## Requirements

* You need at least 1 dedicated PC server for XenServer that would run VMs.
* You need client Windows Vista or later with latest service Pack and .NET 4.6 to run XenCenter management software.

## Getting software
You can get all required software in Free edition from https://www.citrix.com/downloads/xenserver/product-software/xenserver-74-free-edition.html (free registration required).

You need to download at least:
* `XenServer-7.4.0-install-cd.iso` - _XenServer 7.4.0 Base Installation ISO - Free Edition_ - this
   should be installed on your dedicated server
* `XenServer-7.4.0-XenCenter.msi` - _XenCenter 7.4.0 Windows Management Console_ - this should be installed
  on your management Windows

## Quick Review

Here are some pros and cons of XenServer when compared to other Hypervisor:

Pros:
* optional Para-Virtualization support (PV) for Linux guest - it is fast enough for real use
  (unlike Qemu software emulation - which is usable just for evaluation but not for production) and
  it works on all 64-bit CPUs withouth any HW virtualization support.
* PV and drivers supported in most Linux'es out of the box (similarly as support for KVM/Qemu)
* seamless guest OS setup using _Templates_ - it just works

Cons:
* many advanced features were removed from XenServer 7.3 Free edition - please
  see https://xenserver.org/blog/entry/xenserver-7-3-changes-to-the-free-edition.html
  for official announce.
* Only _XenMotion_ remained in Free edition (it allows online moving VMs (on shared storage!)
  in pool from one server to another without any downtime.
* requires NFS/CIFS (Samba/SMB server) to access ISO images from VMs (however you can use your
  management Windows to Share ISOs so it is not fatal problem.
* _XenCenter_ allows only very little on later Edit/Customization of _XenServer_ components.
  > For Example: 
  >
  > If you change IP address of your NFS server (either _Virtual Disk storage_ or _ISO Library_)
  > than you need lot of CLI commands to repair that configuration. Please see
  > * https://gist.github.com/hpaluch-pil/8685073373ca25f6ae4ec137af34bc58
  > * https://gist.github.com/hpaluch-pil/e96abb0e1ef53d412cdc58a266167068
