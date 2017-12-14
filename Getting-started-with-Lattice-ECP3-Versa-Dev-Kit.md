Here is an guide how to get started using [Lattice ECP3 Versa Dev Kit][]

Hardware requirements:
* having [Lattice ECP3 Versa Dev Kit][] card and USB to Mini cable
  (note that USB Mini connector is less common - today most devices hav USB Micro)
* having PC (or PC with VirtualBox) with at least:
  * USB 2.0 port
  * 2GB RAM or more
  * 30GB of free disk space or more

In my case I used:
* For Host:
  - [ZOTAC CI327 Nano](https://www.zotac.com/us/product/mini_pcs/ci327-nano) passive cooled PC
    with 4GB RAM, 32GB SSD, and external 1TB USB disk (for VirtualBox images)
  - Windows 10 Home N, 64-bit 
* SW for virtualization:
  - [VirtualBox 5.2.2](http://download.virtualbox.org/virtualbox/5.2.2/VirtualBox-5.2.2-119230-Win.exe)
    from [VirtualBox Download Page][]
  - [VirtualBox 5.2.2 Oracle VM VirtualBox Extension Pack](http://download.virtualbox.org/virtualbox/5.2.2/Oracle_VM_VirtualBox_Extension_Pack-5.2.2-119230.vbox-extpack)
    required for USB 2.0 Passthrough
* SW for guest OS:
  Windows 7, 64-bit 

= Software setup

Download and install [Diamond 3.10 64-bit for Windows](http://www.latticesemi.com/view_document?document_id=52192)
to your guest OS. Keep all components selected.

Request [Diamond LatticeECP3 Versa Kit Free License](http://www.latticesemi.com/Support/Licensing/DiamondAndiCEcube2SoftwareLicensing/Versa.aspx).
You should receive `license.dat` (valid for 1-Year) to your registration e-mail.

Copy your `license.dat` to `todo`.

= USB Passthrough setup

If you are using VirtualBox VM (recommended for flexibility and easy backups) then you need to prepare
USB 2.0 Passthrough:
* Do **NOT** insert Dev-Kit Card into PC (PCI Express slot! - leave that card alone
* Connect 12V Power Supply to Dev-Kit Card (it is included in Dev-Kit)
* Connect Card to USB 2.0 port via USB Mini cable (it is included in Dev-Kit)

In VirtualBox:
* select your VM and click on `Settings`
* click on `USB`
* check-on `Enable USB`
* select `USB 2.0 (EHCI) Controller`
* click on `USB Socket` icon with `+`
* select device `FTDI Dual RS232-HS [0700]` (this is our Dev-Kit card)

= Installing FTDI Drivers

* Disconnect your Dev-Kit Card from USB
* Start your Guest OS
* From Start Menu run `All Programs` -> "Lattice Diamond 3.10 (64-bit)` ->
  `Accessories` -> `Install&Uninstall Cable Drivers`
* Use same Setup as in [[Getting started with ispMACH 4256ZE Breakout Board]], that is:
  - xxxxx




















[Lattice ECP3 Versa Dev Kit]:http://www.latticesemi.com/ecp3versa "Lattice ECP3 FPGA Versa Dev Kit"
[VirtualBox Download Page]:https://www.virtualbox.org/wiki/Downloads "VirtualBox Download Page"