# Qubes OS

> WARNING! This is work in progress. I have only semi-functional installation (because my HW
> is not supported - no nested pages and no IOMMU support).

Qubes OS is interesting Linux solution based around Xen and several VMs that defines Network (`sys-net`),
firewall (`sys-firewall`)  and several kinds of environments - for example some may have only local disk
access (but not network access) and others.

See nice architecture image and description on: https://www.qubes-os.org/intro/

Even Dom0 has intentionally no Network access (but it has to pass-through required Network devices 
to `sys-net` VM) - it increases security but puts significant constraints of supported hardware 
(see text below).

Tested installation:
- download page: https://www.qubes-os.org/downloads/
- download url: https://mirrors.edge.kernel.org/qubes/iso/Qubes-R4.2.2-x86_64.iso
- sha256: 939df3096cbcafa784b8d9866d9221075b66e69da031a3340bfd7da7c881b08b

Trying 3.2:
- download page: https://web.archive.org/web/20171224214027/https://www.qubes-os.org/downloads/
- download url (fast): https://archive.org/download/linuxtracker.org_p1/Qubes-R3.2-x86_64/
- download link: https://ia800808.us.archive.org/21/items/linuxtracker.org_p1/Qubes-R3.2-x86_64/Qubes-R3.2-x86_64.iso
- sha256: 6b998045a513dcdd45c1c6e61ace4f1b4e7eff799f381dccb9eb0170c80f678a 

WARNING! I use unsupported PC (old dual-core Opteron X2) without Xen HVM support (no HAP support) ...

# Strict hardware requirements

Latest Qubes has very strict hardware requirements - significantly more constraining than plain Xen. Why?

It is because in plain Xen all hardware is handled by privileged Dom0 - therefore it works without any
pitfalls and even in pure software (PV) mode - for example as nested VM in VirtualBox on hardware that does
not support nested virtualization.

But Qubes works very differently:
- Network hardware is exclusively handled by `sys-net` VM
- USB hardware (mouse, keyboard) is similarly handled by `sys-usb` VM

It means that these devices must be passed through from Dom0 to specific VM. And it is exactly
point where "fun" starts. Originally (version 3.x) only PV guests were supported, but they seems
to no longer work that way (in version 4.2 or later) - one reason is that PV guest can evade restriction
by setting up rogue DMA transfers.

Official recommended way is via HVM guests but it requires 2 things:
- that IOMMU virtualization is supported by hardware (both CPU and sometime even BIOS support is required)
- additionally latest Xen (not sure from what version) now requires that at least HAP or Shadow paging
  is required - see this commit that I'm unable to understand:
  https://xenbits.xen.org/gitweb/?p=xen.git;a=commit;h=d974f321a7996e149e71f8773ac8d3448d3a07b7

And it is typical point where old hardware will not work, because of missing these features.

There are several discussions (but often not solutions) to these problems:
- https://forum.qubes-os.org/t/please-do-not-drop-support-for-pv/9675

Or a bit strange issue where that switch seems to be done in the middle of 4.0 release (which is bad)
- https://github.com/QubesOS/qubes-issues/issues/2185

Note: 3.x version should be safe (official support for PV passthrough), but it was removed from 
official mirrors. One can find it on archive.org (slow):
- https://forum.qubes-os.org/t/broken-missing-links-on-qubes-os-dot-org-downloads/22778

Issues with MSI:
- https://github.com/QubesOS/qubes-issues/issues/3217


# Post Install


## Post Install: Setting network

Privileged Xen Dom0 has NO network access by design (see https://groups.google.com/g/qubes-users/c/c2RyhLmTCm4)
Correct way is described here:
- https://forum.qubes-os.org/t/how-to-set-up-network/13473

You have to:
- Open Qubes Manager (blue Cube icon on Systray)
- Select `sys-net` and ensure that it is topped (call `Shutdown` from menu if not)
- Next go to Settings -> Devices
- and pass-through your Network card to `sys-net` VM
- again start `sys-net`

But in my case there is an problem:
```
passthrough not supported on this platform
```
Possible solution here:
- https://www.qubes-os.org/doc/installation-troubleshooting/
- in Dom0 add to `/etc/default/grub` `qubes.enable_insecure_pv_passthrough`
- and regenerate `grub.cfg`

Now I have to switch all VMs to PV using something like
```shell
for i in sys-net sys-firewall sys-usb
do
    qvm-prefs --set $i virt_mode pv
    # I have only 2 cores, where 1 must be available to Dom0
    # so only 1 core left for VMs
    qvm-prefs --set $i vcpus 1
done
```

Additinaly to passthrough NVidia MCP55 Ethernet I have to add `pci=nomsi` to `sys-net` VM:
```shell
# too much: qvm-prefs --set sys-net kernelopts " iommu=soft swiotlb=force pci=nomsi"
# line below is enough:
qvm-prefs --set sys-net kernelopts " pci=nomsi"
```
Important: both `sys-net` and `sys-firewall` must be running otherwise `sys-net` will be unreachable
(all incoming packets dropped)

After you reconfigure network in `sys-net` you have to restart `sys-firewall` otherwise no packge will come.

# Remaining Issues

* `sys-usb` fails to boot - kernel panic on EHCI
* `sys-firewall does not work`

Looking into Qubes manager source: https://github.com/QubesOS/qubes-manager
- here is message I get on Firewall tab:

  ```shell
  $ fgrep -r 'Firewall restrictions will not'
  ui/settingsdlg.ui:            <string>Net qube does not support 'qubes-firewall'. Firewall restrictions will not be applied.</string>
  ```

- and here are sources with key `netvm_no_firewall_label`

  ```shell
  fgrep -r netvm_no_firewall_label
  qubesmanager/settings.py:        self.netvm_no_firewall_label.setVisible(no_firewall_state)
  ui/settingsdlg.ui:          <widget class="QLabel" name="netvm_no_firewall_label">
  ```

Hmm, this could help:
```
     try:
            no_firewall_state = \
                netvm is not None and \
                not netvm.features.check_with_template('qubes-firewall', False)
        except qubesadmin.exc.QubesDaemonAccessError:
            no_firewall_state = False
```

Trying in Dom0:
```shell
qvm-features sys-net qubes-firewall 1
```
And reboot...



# Getting sources

Getting Cubes Dom0 kernel sources:
- in my case `uname -r` returns: `5.15.94-1.qubes.fc32.x86_64`
- trying:
```shell
mkdir -p ~/git-src
cd ~/git-src/
git clone https://github.com/QubesOS/qubes-linux-kernel.git
cd qubes-linux-kernel/
git tag -l | fgrep 5.15.94
# returns: v5.15.94-1
git checkout v5.15.94-1
# Hmm, but don't know where to find all variables...
```



