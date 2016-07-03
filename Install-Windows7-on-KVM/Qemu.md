> WARNING: This guide is in progress...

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

* Start *Virtual Machine Manager* (either from you favorite Desktop, or issuing `virt-manager` from terminal).
* Click on Icon *Create a new virtual machine*
* Keep *Local install media...* selection and click on *Forward*
* Select *Use ISO image* and *Browse...* to your Win7 installation DVD
* Click on *Forward*
* Use proper CPU and Memory for Win7 for example:
  * 1x CPU
  * 2048MB of RAM
* Keep selected *Enable storage* and *Create disk image...* - recomended size is 30GB or more.
* Click on *Forward*
* Select checkbox *Customize configuration before install*
* Click on *Finish*

Now we need to ajdust our configuration:

* ensure that your new guest is NOT running (use *Power Off* if it is running)
* switch to *Virtual hardware details* (Icon with "i")
* Click on *IDE Disk 1*
  * expand *Advanced*
  * change Disk bus to "VirtIO" and click on "Apply" - sometimes error appears - click on "OK" and try
    to switch between *Show the graphical console* and *Show Virtual hardware details*
* click on *Display Spice*
  * change *Type* from *Spice server* to *VNC Server*
* click on *Apply*
* click on *Video QXL*
  * change *Model* from *QXL* to *Cirrus*
* click on *Apply*
* click on *NIC: ...*
  * change *Device Model* to *VirtIO*
* click on *Apply*
* Remove *Sound: ich6*
* click on *Add hardware*
  * select *Storage* and select on *Device Type*: *CD-ROM Device*
  * Using *Manage...* Add your `virtio-win-*.iso` image
  * click on *Finish*
* on your both *IDE CD-ROMs* select checkbox *Shareable* and clik on *Apply*
* click on your *IDE CD-ROM1* and use *Connect* button to connect it to your Win7 Installation DVD
  (in may case that association in Wizard was lost for some reason)
* click on *Boot options* and add *IDE CDROM1* as First bootable device, click on *Apply*



Now you can finally click on toolbar *Power on virtual machine*
* click on *Show the graphical console* to see Windows boot
* After a while a window *Install Windows* should appear
* Click on *Next*
* click on *Install Now*

> NOTE: At any time you can yuse *Ctrl-Alt* to release mouse from KVM to X-Window

* Click agreement
* Click on *Custom (Advanced)* installation Type
* there would be warning `No drives were found`
  * click on *Load Driver*
  * click *Browse*
  * On driver labeled *win-virtio...* Expand path to `\viostor\w7\amd64`
  * confirm driver *RedHat VirtIO SCSI controller* clicking on *Next*
* now there should be visible *Disk 0 unallocated space*
* click on *Next* - Windows should start Copying and Expanding files

TODO:
* Network driver
* Graphics driver


##Resources

* [http://www.linux-kvm.org/page/Windows7Install](http://www.linux-kvm.org/page/Windows7Install)
