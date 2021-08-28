# Ovftool tips


# Error: libpython3.8.so.1.0: cannot open shared object file:

When I tried to simply install latest `ovftool` under openSUSE LEAP 15.2:
```bash
# run as root:
./VMware-ovftool-4.4.0-16360108-lin.x86_64.bundle 
```
I got suddenly this fatal error:
```
Extracting VMware Installer...done.
/usr/lib/vmware-installer/3.0.0/vmis-launcher: error
  while loading shared libraries: libpython3.8.so.1.0: cannot
  open shared object file: No such file or directory
```
What was worst - even Google did not find anything useful (!).

However after a while I find something strange - The above `.bunle`
installer is supposed to run its own `vmis-launcher` from `/tmp/`,
but it uses something from `/usr/lib/vmware-installer/`

As workaround I did this:
```bash
cd /usr/lib
mv vmware-installer/ vmware-installer.xxx
```

And rerun installer - and voila - it installed `ovftool` without problem.

Last question - what created that `/usr/lib/vmware-installer/3.0.0/`?

Answer: VMRC client `VMware-Remote-Console-12.0.1-18113358.x86_64.bundle` for Linux (this is version for ESXi6.0U3A  - last one that runs on my AMD-X2 CPU).

--hp

