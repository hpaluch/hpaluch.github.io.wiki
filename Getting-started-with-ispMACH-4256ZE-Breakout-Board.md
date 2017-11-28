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

## Guest USB pass-through

There is needed special setup to be able to access Kit from guest VM (our XP SP3).

You need to:
* connect your Kit to USB 2.0
* it should start immediately to run sample program:
  - green power LED should light on
  - red LEDs should flip-flop around 1s (in default demo there is intentional asymmetry in blinking interval)
* your host OS (Windows 7) should have no drivers installed (this eases things much, because this
  avoids problem with HW reservation for VirtualBox)

Now run `Oracle VM VirtualBox Manager`
* select you VM with Win XP SP3
* click on `Settings...`
* click on `USB`
* check on `Enable USB Controller`
* select radio button on `USB 2.0 (EHCI) Controller`
* click on right on USB Connector with `+` icon
* select (probably the only option) - `Lattice FTUSB Interface Cable [0700]`
* click on `OK` to confirm passthrough

Start your guest - Win XP SP3:
* there should be (even without attached device) installed USB Root and USB hub device automatically.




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

### ispVM installation

ispVM is used to program our CPLD device from JEDEC (*.jed file) - it is a bit tricky to run it under VirtualBox
successfully.

ispVM installation notes:
* please remmber only version 17.9 seems to work under VirtualBox
* please follow instructions from `ispMACH4256ZEBreakoutBoardEvaluationKitUsersGuide.PDF` (downloaded
  in "Kit Overview" section), chapter "Run the Demonstration Design"
* when asked to connect FTDI USB, do this:
  - on bottom VM toolbar right-click on USB Connector Icon and click on `Lattice FTUSB Interface Cable [0700]`
  - if there appears error bubble on Top - then just install drivers and we will remedy it later.

Booting Guest with USB passtrhough - it seems that this work well:
* shutdown guest VM
* disconnect Kit from USB
* ensure that `Oracle VM VirtualBox Manager` (but NOT VM!) is running
* connect Kit to USB
* run guest VM (XP SP3)
* while VM is booting right-click on USB connector on bottom toolbar and ensure
  that `Lattice FTUSB Interface Cable [0700]` menu entry is checked (try to select it again if not).

Testing programming of CPLD:
* in your VM run ispVM
* setup USB connection using guide `ispMACH4256ZEBreakoutBoardEvaluationKitUsersGuide.PDF`,
  chapter `Programming with ispVM`
  - when you are asked to specify JEDEC (*.jed) file please use `LC4256ZE_CTL\lc4256ze.jed`
    extracted from sample source archive - `ispMACH4256ZEBreakoutBoardEvaluationKitSource.ZIP`

* if the last step from PDF guide "Project -> Download" succeeds - your are ready to continue further

## ispLEVER Classic installation

ispLEVER and its plugins are used to Design function of our CPLD using higher level abstractions (the JEDEC file is very low level - basically just content of configuration FLASH memory).

Specific install notes:
* please uncheck `ispVM` component to avoid overwrite of already installed "ispVM 17.9" (the only version working in VirtualBox)

After install you need to:
* restart OS - otherwise you can get error `window registry is set improperly` (see http://www.latticesemi.com/en/Support/AnswerDatabase/2/8/3/2832)
* get `license.dat` file - ispLEVER does not run without this file:
  - run `CMD.exe` in your guest VM (Win XP SP3)
  - run `ipconfig /all` to see MAC address
  - NOTE: when you have more than one network card (our case) use MAC address of 1st Card!
  - go to http://www.latticesemi.com/Support/Licensing/ispLEVER%20Software%20Kits%20Licensing/ispLEVERClassic.aspx (free registraion required)
  - ensure that all information is correct
  - check-on `I verify ...` checkbox
  - click on `Generate License` button
  - you should receive `license.dat` to your mail (specified when registering on Lattice website)
* run `ispLEVERL` and specify your `license.dat` file - it should be accepted without problems.

## Rebuilding demo code

Theoretically it should be very simple, but - there are hardcoded paths in project
(and Synplify Pro seems to not work under XP).

Therefore unpack `ispMACH4256ZEBreakoutBoardEvaluationKitSource.ZIP` (77495 bytes)
exactly in:
```
c:\users\thscott\documents\projects\evaluation boards\breakoutboards\ispmach4000ze\lc4256ze_ctl\
```
After extraction there should exists project file:
```
c:\users\thscott\documents\projects\evaluation boards\breakoutboards\ispmach4000ze\lc4256ze_ctl\LC4256ZE_CTL\LC4256ZE.syn
```

There is error anyway
```
Error output EDIF file c:/users/thscott/documents/projects/evaluation boards/breakoutboards/ispmach4000ze/lc4256ze_ctl/lc4256ze_ctl/count_osc.edi
Error executing Synplicity VHDL/Verilog HDL Synthesizer with code 2

Done: failed with exit code: 0002.
```

TODO....

Run ispLEVER project Navigator double clicking on above file and then:
* select `LC4256ZE-5TN144C`
* in `Process ...` window right-click `Fit Design`


We will try to do something very simple:
- modifying original example (flip-flop of LEDs) to show binary value of 8-bit counter.

In your guest VM:
* extract somewhere demo source from `ispMACH4256ZEBreakoutBoardEvaluationKitSource.ZIP`,
  for example to `c:\PROJECTS\demo2\` so there should exists
  file `c:\PROJECTS\demo2\LC4256ZE_CTL\LC4256ZE.syn`
* double-click on `c:\PROJECTS\demo2\LC4256ZE_CTL\LC4256ZE.syn` to run ispLEVER project manager.
* right-clik on `[count_osc (lc4256ze.v)]`
* click on `Open` of context menu
* change source to

```
// 8-bit binary counter displayed directly on LEDs
module count_osc (led);

  output [7:0]  led;
  reg    [7:0]  c_delay;

  defparam I1.TIMER_DIV = "1048576";
  OSCTIMER I1 (.DYNOSCDIS(1'b0), .TIMERRES(1'b0), .OSCOUT(osc_clk), .TIMEROUT(tmr_clk));

  assign led[7:0] = c_delay ;

  always @(posedge tmr_clk) 
    begin
        c_delay <= c_delay + 1 ;
    end

endmodule
```
* click on `Save` (`Ctrl`-`S` or Floppy icon)
* back in `ispLEVER project navigator`
* click on `[count_osc (lc4256ze.v)]`
* in `Processes ...` window right click on `Synplify Synthetise Verilog file`
* click on `Start`

TODO: include errors
