If you plan to install Windows 7 on KVM/Qemu Hypervisor you would need to resolve two problems:

* lockup on boot (ending with _Starting Windows_ with animated logo)
* need to have VirtIO disk and drivers for good IO performance

## Setup for Ubuntu 16 LTS

Install at least following packages in Ubuntu:
```bash
sudo apt-get install virt-manager qemu-kvm libvirt-bin ubuntu-vm-builder bridge-utils virt-viewer 
```
> NOTE: You may need to Logout/Login after above installation to get membership in `libvirtd` group


# Requirements
To install Windows 7 you need:
* Windows 7 installation DVD in ISO file (licensed original of course!)
* VirtIO driver disk - get it from [https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/archive-virtio/virtio-win-0.1.102/virtio-win-0.1.102.iso](https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/archive-virtio/virtio-win-0.1.102/virtio-win-0.1.102.iso) or look at
  [http://www.linux-kvm.org/page/WindowsGuestDrivers/Download_Drivers](http://www.linux-kvm.org/page/WindowsGuestDrivers/Download_Drivers) for recent version.

# Creating Win7 VM

Start *Virtual Machine Manager* (either from you favorite Desktop, or issuing `virt-manager` from terminal).

TODO...




##Resources

* [http://www.linux-kvm.org/page/Windows7Install](http://www.linux-kvm.org/page/Windows7Install)
