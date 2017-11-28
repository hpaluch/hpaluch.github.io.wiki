# Getting started with ispMACH 4256ZE Breakout Board

The [ispMACH 4256ZE Breakout Board](http://www.latticesemi.com/Products/DevelopmentBoardsAndKits/ispMACH4256ZEBreakoutBoard.aspx) is one of most simple (and thus very cheap) ispMach Evaluation Kit
available from Lattice.

It offers you everything you need to start and explore _complex programmable logic device_ (CPLD):
* [LC4256ZE-5TN144C](http://www.latticesemi.com/~/media/LatticeSemi/Documents/Solutions/Packaging%20Solutions/ispMACH4000ZE%20Family%20Data%20Sheet1022.pdf) CPLD with 96 I/O Pins
* 8x red LED for trivial I/O Output
* on-board FTDI [FT2232HL](http://www.ftdichip.com/Products/ICs/FT2232H.html) for
  CPLD programming via JTAG protocol using USB 2.0 connection

> DISCLAIMER
>
> The guide bellow attempt to install required software in VirtualMachine (inside VirtualBox)
> to allow much easier maintenance and enhance possible project
> lifetime (unfortunately both hardware and software
> is aging very quickly - it is very hard after to after 10 years to be able to reprogram old
> CPLD - something like "digital trap").
>
> Thus all information here is provides without any warranty!

## Kit Overview

Please download following to get basic information about this kit and demo source:
* [ispMACH 4256ZE Breakout Board Evaluation Kit User's Guide](http://www.latticesemi.com/view_document?document_id=40500) - this PDF contain very useful introduction including 
  software installation guide and schematics etc.
* [ispMACH 4256ZE Breakout Board Evaluation Kit Source](http://www.latticesemi.com/view_document?document_id=40506)
  Introductory project for Kit (used later in this guide) - NOTE: free registration required.

> WARNING:
>
> The above source project `ispMACH4256ZEBreakoutBoardEvaluationKitSource.ZIP` seems
> to differ a bit from what is described in PDF guide (see later) and already programmed on CPLD

## Host computer setup

Your host (physical "bare metal") computer should at least have:
* USB 2.0 port to connect this Kit (FTDI chip seems to no longer support USB 1.1)
* CPU with Hardware virtualization support (tested old AMD X2)
* 2GB RAM or more (tested 6GB)
* OS: tested Windows 7, 64-bit

Please download and install following:
* [VirtualBox 5.2.2 platform packages - Windows hosts](http://download.virtualbox.org/virtualbox/5.2.2/VirtualBox-5.2.2-119230-Win.exe) tested
  version 5.2.2 (file `VirtualBox-5.2.2-119230-Win.exe`) - install traditionally via double-click on exe file
* [VirtualBox 5.2.2 Oracle VM VirtualBox Extension Pack](http://download.virtualbox.org/virtualbox/5.2.2/Oracle_VM_VirtualBox_Extension_Pack-5.2.2-119230.vbox-extpack) (file `Oracle_VM_VirtualBox_Extension_Pack-5.2.2-119230.vbox-extpack`) - install it after VirtualBox - just double clicking on this file.

> NOTE: Extension pack is _required_ to support USB 2.0 pass-through (to make Kit visible inside guest VM).
> Plain VirtualBox supports USB 1.1 only, which does not work with recent FTDI chip.

## Guest Virtual Machine (VM) setup

It is recommended to have XP SP3 as guest operatin system.

> NOTE: You need Win XP SP3 installation ISO (tested in this setup), unfortunately there
> is no public link :-O

Basic setup:
* Run Oracle VM VirtualBox Manager
* click on `New ...` icon on toolbar
* if you use XP as name, VirtualBox should automatically select proper guest `Type:` and `Version:`
* following guest HW was used:
  * 1xCPU
  * 1GB RAM
  * 30GB dynamic disk (plenty of space)
  * you need to add/mount XP SP3 installation ISO
  * 2x network card (for easy access to VM):
    1. `NAT` (used to access Internet from XP VM)
    2. 'Host-only' (used to access XP VM from Host - unlike VMplayer the NAT (nor "NAT network") is not
        accessible from Host, unless "Port forwarding" (which is pain) is used).
  * please ensure following in VM `Settings...`:
    - System -> Chipset: `PIIX3`
    - System -> Pointing Device: `PS/2 Mouse` (it is better than defualt `USB Tablet`)

Please install XP SP3 as usual. Also it is recommended to install `VirtualBox Guest Additions` (available
in Guest VM menu).

## Install Lattice software

You need at least following software to successfully explore/program you Kit:
* `ispVM System 17.9 for Windows`. This software accept JEDEC file (`*.jed`) on input and programs
  you CPLD device
* `ispLEVER Classic 1.8 Base Module`. This program allows you to use Higher level abstraction for CPLD
   programming and generate JEDEC file needed for `ispVM`

> IMPORTANT Notes:
>
> * It seems that exactly `ispVM` version `17.9` works in VirtualBox. I had no luck with other versions
>   (for example version 18)
> * Please avoid `ispLEVER Classic 1.4` or older. There is following problem:
>   - demo project `ispMACH4256ZEBreakoutBoardEvaluationKitSource.ZIP` requires 
>     `Synplify Pro` plugin to be successfully opened. However it is not included in 
>      `ispLEVER Classic` <= 1.5 and it is available only via Form Request (not direct download provided).
>   - thus you save lot of hassle using `ispLEVERL Classic` 1.6 or later (tested version 1.8)

Here are links for recommended software - install them inside XP SP3 guest VM:
* [ispVM System 17.9 for Windows](http://www.latticesemi.com/view_document?document_id=8129) - free registration required
* [ispLEVER Classic 1.8 Base Module ](http://www.latticesemi.com/view_document?document_id=50719) - free registration required

ispVM installation notes:

todo


