> WARNING: QXL Display driver is not working yet...

If you plan to install Windows 7 on KVM/Qemu Hypervisor you would need to resolve two problems:

* lockup on boot (ending with _Starting Windows_ and animated logo)
* need to have VirtIO disk and drivers for good IO performance

## Setup for Ubuntu 16.04 LTS 64-bit

Install at least following packages in Ubuntu:
```bash
sudo apt-get install virt-manager qemu-kvm libvirt-bin ubuntu-vm-builder bridge-utils virt-viewer 
```
> NOTE: You may need to Logout/Login after above installation to get membership in `libvirtd` group


# Requirements
To install Windows 7 you need:
* Windows 7 installation DVD in ISO file (licensed original of course!)
* VirtIO driver disk - download from [https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/archive-virtio/virtio-win-0.1.118-2/virtio-win-0.1.118.iso](https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/archive-virtio/virtio-win-0.1.118-2/virtio-win-0.1.118.iso) or look at
  [https://fedoraproject.org/wiki/Windows_Virtio_Drivers](https://fedoraproject.org/wiki/Windows_Virtio_Drivers) for recent version of VirtIO drivers

> NOTE: It is recommended to use VirtIO Win ISO version 0.1.103 or higher (older versions do not contain
> QXL graphics drivers)

# Creating Win7 VM

* Start *Virtual Machine Manager* (either from your favorite Desktop (LXDE), or issuing `virt-manager` from terminal).
* Click on Icon *Create a new virtual machine*
* Keep *Local install media...* selection and click on *Forward*
* Select *Use ISO image* and *Browse...* to your Win7 installation DVD

> NOTE: OS auto-detection failed in my case, so don't worry - you are not left alone

* Uncheck *automatically detect OS...*
* select in listboxes:
  * OS Type: *Windows*
  * Version: *Microsoft Windows 7*
* Click on *Forward*
* Use proper CPU and Memory for Win7, reasonable minimums are:
  * 1x CPU
  * 2048MB of RAM
* Keep selected *Enable storage* and *Create disk image...* - recommended size is 30GB or more.
* Click on *Forward*
  * change *Name:* to something reasonable
  * Select check-box *Customize configuration before install*
* Click on *Finish*

Now we need to adjust our configuration:

* Click on *IDE Disk 1*
  * expand *Advanced*
  * change *Disk bus* to *VirtIO*
  * click on "Apply"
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
  * select *Storage*
  * select *Device Type*: *CDROM Device*
  * click on *Finish*
* click on *IDE CDROM 1* and change:
  * click on *Connect* and select your Windows 7 installation DVD ISO
  * enable checkbox *Shareable*
  * click on *Apply*
* click on your *IDE CDROM 2* and change:
  * click on Connect and select your `virtio-win-0.1.118.iso`
  * enable checkbox *Shareable*
  * click on *Apply*

> NOTE: There is some rumor, that ordering DVD as Driver ISO First and OS ISO last will
> automatically load required drivers - but I had never such luck...

* click on *Boot options*
  * check *Enable Boot Menu*
  * enable and reorder these entries so that boot menu looks like:
    * IDE CDROM 1
    * VirtIO Disk 1
    * *...others...*
  * click on Apply

> Now we need to add (temporarily) secondary QXL adapater, otherwise the graphics drivers
> will be unable to install.

> However - primary adapter must be (temporarily) Cirrus - otherwise we would be unable to see
> Windows installation program...

Add QXL using:

* Click on *Add Hardware*
  * Select *Graphics*
  * Keep *Type:* to *Spice Server*
  * Click *Finish*
* again Click on *Add Hardware*
  * click on *Video*
  * Change *Model:* to *QXL*
  * click on *Finish*

_Finally_ you can click on *Begin installation*

* After a while a window *Install Windows* should appear
* Click on *Next*
* click on *Install Now*

> NOTE: At any time you can yuse *Ctrl-Alt* to release mouse from KVM to X-Window

* confirm license terms (but rather don't read them if you want to sleep well)
* Click on *Custom (Advanced)* installation Type

> NOTE: there _should_ be warning `No drives were found` - it is expected...

* do this to fix missing Disk Drive problem:
  * click on *Load Driver*
  * click on *Browse*
  * On driver labeled *win-virtio...* Expand path to `\viostor\w7\amd64`
  * confirm driver *RedHat VirtIO SCSI controller* clicking on *Next*
* now there should be visible *Disk 0 unallocated space*
* just click on *Next* - Windows should start Copying and Expanding files

After few reboots you should have Windows 7 desktop ready.
However there are few things that need to be fixed...

## Installing Network and other RedHat drivers

Windows 7 knows nothing about VirtIO (or KVM at all) - so you need to install network card driver.

* Open *Control Panel* (in Start menu)
* hold Win+R and type `devmgmt.msc` to Run box
* a *Device Manager* should appear
* Right-click on Other Devices -> Ethernet Controller (with question mark)
* Click on *Update Driver Software...*
* choice *Browse my computer for driver software*
* click on *Browse...* and choice your CD with *Win-VirtIO...* label
* ensure that *Include subfolders* is checked on - click on Next
* confirm, that RedHat driver is trusted.

Now you should have installed *RedHat VirtIO Ethernet adapter*

Repeate above steps for remaining *Other devices*:

1. *PCI Device* -> should install *VirtIO Balloon Driver*
2. *PCI Simple Communications Controller* -> *VirtIO-Serial Driver*

##Windows Guest Agent

In your windows guest run from your *virtio-win...* ISO CD Guest agent - in a path like
`\guest-agent\qemu-ga-64.msi`

## Accelerated Display Driver

> WARNING: Does not work yet...

* Run again Device Manager 
* On Display ->  *Standard VGA Graphics Adapater* choice *Update Driver Software...*
* choice *Browse my computer...*
* immediately choice *Let me pick from a list of device drivers*
* click on *Have Disk ...*
* enter path to your VirtIO driver ISO, for example `E:\qxl\w7\amd64\qxl.inf`
* confirm *RedHat QXL GPU* and click *Next*
* confirm with *Yes* driver Warning

> Oops ended with _the driver selected for this device does not support this version of Windows_


Also, download [http://www.spice-space.org/download/windows/spice-guest-tools/spice-guest-tools-0.100.exe](http://www.spice-space.org/download/windows/spice-guest-tools/spice-guest-tools-0.100.exe) and run them.


##Resources

* [http://www.linux-kvm.org/page/Windows7Install](http://www.linux-kvm.org/page/Windows7Install)
