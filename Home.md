Welcome to the Henryk's Wiki Knowledge Base (KB)!

Here shall be published my tips manuals and tutorials.

## My Gists

- [.tmux.conf](https://gist.github.com/hpaluch/cf0634ae1a9e4d9f69e9c88771dafb09)

## My KB Wiki Pages and projects

* Android
  * [[Tips for Kindle Fire HD 8.9|Tips for Kindle Fire HD 8 dot 9]]

* Data recovery

  * [[LuksWrapMbrPartition]] - how to wrap partition-less LUKS partition to fake MBR partition table - so Windows
    VM can access exFAT on LUKS (that is supported on Linux Host only) as apparent partitioned disk.
    Similar tactics can be used for LV on LVM (that also does not contain nested partition table)

* [[AlmaLinux8]] [[AlmaLinux9]] [[AlmaLinuxHardenedWP]] [[Firewalld in Azure]] - hardening Alma Linux 9 for
  WordPress
* [[AppArmor]]
* [[Arch Linux]] [[Arch Linux NVIDIA GT218]] [[Arch Linux LUKS]]
* [[Audit]]
* [[BPF]]
* [[Clonezilla]]
* [[DebianDebugSymbols]]
* [[Gentoo]] (Linux) [[Gentoo setup]] [[Gentoo rpi]] and alternative - [[Funtoo]]
* [[VoidLinux]]
* [[KDE]]
* [[GNOME]] [[DBus]]
* [[Linux on Desktop]]
* [[Wayland]]
* [[MicroOS]] [[Podman]]
* [[CoreOS]]
* [[TcpDump]]
* [[LinuxFromScratch]]
* [[MintLinux]] - binary NVidia drivers without pain.
* [[OpenSUSE]] [[OpenSUSE OBS]] [[LEAP RPi4B]]
* [[IPv6]]
* [[Alpine]] [[Alpine chainloaded]] [[Alpine on RPI1B]]
* [[OmniOS]] - Open Solaris
* [[P9]] - Plan9
* [[Inferno]]
* [[Buildroot]] - Building image of embedded Linux
* [[VanillaOS]]
* [[Yocto]] - Yocto project (alternative to Buildroot)
* [[Qubes]]
* [[XFCE]]
* [[Fedora]] [[Fedora I3]] [[Fedora k8s]] [[Fedora k8s kind]] [[Fedora Rawhide]] [[Hetzner]]
* [[NetworkManager]]
* [[T2SDE]] - Linux distribution
* [[Emacs]] - list of basic key shortcuts using Emacs.
* [[GDB]]
* [[Wine]]
* [[Systemd Homed]]
* [[Guix]] [[Guix on LVM]] [[Guix RPi4B]] [[Guix LUKS]]
* [[LUKS]]
* [[NixOS]] [[NixOS on LVM]]
* [[xHCI]]
* [[QEMU ARM]]

* ARM Development with [32F769IDISCOVERY](https://www.st.com/en/evaluation-tools/32f769idiscovery.html#documentation)
  * [[Getting started with 32F769IDISCOVERY]]
* ARM development with [ST NUCLEO F767ZI Board](https://www.st.com/content/st_com/en/products/evaluation-tools/product-evaluation-tools/mcu-eval-tools/stm32-mcu-eval-tools/stm32-mcu-nucleo/nucleo-f767zi.html)
  * [[Getting started with ST NUCLEO F767ZI Board]]
  * [Measuring temperature with STM32F7 and LM35](https://github.com/hpaluch/stm32-lm35-temp)
  * [Controlling Nucleo LEDS via UART](https://github.com/hpaluch/nucleo-uart-leds)
  * [How to access Microwire EEPROM 93LC66C](https://github.com/hpaluch-pil/nucleo-93cxx)
  * [Connecting I2C EEPROM 24C01C to STM NUCLEO-F767ZI board](https://github.com/hpaluch/stm32-i2c-24c01c) - also
    this is my 1st project using [STM32CubeMX] code generator (in practice the only way how
    to initialize complex peripherals)
  * [USB CDC (Virtual COM port) example for STM32F7 NUCLEO-F767ZI board](https://github.com/hpaluch-pil/stm32-usb-cdc1)
  * [STM32 Interrupt latency test](https://github.com/hpaluch/stm32-latency-test)

* ARM Development with DSP - to study:
  - [Digital Signal Processing with STM32, software expansion for STM32Cube AN4841](https://www.st.com/en/embedded-software/x-cube-dspdemo.html) also
    known as `X-CUBE-DSPDEMO`
  - full Demo (DAC -> ADC -> FFT, FIR, ...
  - requires `STM32746G-Discovery` or `STM32F429I-Discovery` board.
  - see https://www.st.com/resource/en/application_note/an4841-digital-signal-processing-for-stm32-microcontrollers-using-cmsis-stmicroelectronics.pdf for details
  - and do not forget to download source packages: https://www.st.com/content/ccc/resource/technical/software/firmware/group0/dc/73/e8/70/e1/7a/4e/ec/x-cube-dspdemo/files/x-cube-dspdemo.zip/jcr:content/translations/en.x-cube-dspdemo.zip

* ARM development with Raspberry PI
  * [Connecting CMJCU-75 board with I2C LM75A to Raspberry PI ](https://github.com/hpaluch/pi-lm75a)


* AWS (Cloud)
  * [[Run Ubuntu on AWS m1.small as spot instance|Ubuntu as AWS Spot]]
  * [HashiCorp's Terraform examples for AWS](https://github.com/hpaluch/terraform-examples):
    * [Create S3 static website with logging](https://github.com/hpaluch/terraform-examples/tree/master/s3-website-w-logging)

* BSD
  * [[BSD Dump Restore]]
  * [[FreeBSD]] and [[FreeBSD UEFI]] [[FreeBSD remote install]] [[FreeBSD on ZotacNano]] [[FreeBSD on Cubi]]
  * [[NetBSD]]
    * [[NetBSD UEFI]] 
    * [[NetBSD CURRENT]]
    * [[NetBSD Clone Disk]]
    * [[NetBSD on ZotacNano]]
    * [[NetBSD GitLab]] - early experiment
    * [[NetBSD gnats]]
    * [[NetBSD Qemu Edu]]
    * [[NetBSD kernel coredumps]]
  * [[OpenBSD]]
    * [[OpenBSD i8254 trap]]
    * [[OpenBSD UEFI]]

* Cloud
  * [How to publish serverless app on CloudFlare using Wrangler](https://github.com/hpaluch/wrangler-hello)

* Debian
  * [[Configure basic UFW firewall on Debian]]
  * [[Configure nginx on Debian]]
  * [[Running ProdigyView examples on Debian]]
  * [[Install Ceph Poc on Debian]]
  * [[Skip Xen Partitions in Grub OS Prober]]
  * [[Local repo on Debian]]
  * [[Debian LXC with Firewalld]]

* Documentation tools
  * [[Antora Quick Start]]
  * [Docusaurus v1 Quick Start](https://hpaluch.github.io/howto/2020/12/22/docusaurus-quick-start.html)
  * [[Gollum (local editor for GitHub Wiki Pages)|Gollum]]
  * [[Generating PDF manuals]]

* General
  * [[ACPI]]
  * [[Git copy master to gh-pages|Git copy master to gh pages]]
  * [[Git branch from working directory]]
  * [[Efibootmgr]]
  * [[Nginx root vs alias]]
  * [[Replacing HDD in Zyxel NSA310]]
  * [[EDID]]
  * [[Firefox]]
  * [[GitHub MFA]] - how to enable MFA on GitHub (openSUSE Linux)
  * [[HDD bad-block remap]]

* Projects with `Digilent Analog Discovery 2` scope:
  * [AM Demodulator](https://github.com/hpaluch/digilent-ad2-demodulator)

* General Electronics projects
  * [[Audio Codecs]]
  * [[Getting started with LC CH341A USB conversion module]]
  * [[Getting started with KeeYees USB Logic Analyzer]]
  * [Connecting TLC5916 to 2-digit 7-segment LED display](https://github.com/hpaluch/tlc5916-two-digit-display)
  * [[Using Amphenol cables to wire devices together]]
  * [[Soldering tiny SMD with wick]]

* Industrial/Regulation
  * [[NuttX]]

* Languages
  * [[Haskell]]

* Lattice CPLD

  > WARNING!
  >
  > Recently Lattice scrapped free licenses of `ispLEVER` as commented on:
  > - https://hackaday.com/2020/06/05/lattice-semiconductor-targets-bitstream-reverse-engineering-in-latest-propel-sdk-license/#comment-6251870
  >
  > You can also look at official Lattice page for confirmation:
  > - http://www.latticesemi.com/licensing
  >
  > Therefore please verify that you have valid `ispLEVER` license before buying
  > anything from Lattice!

  * [[Getting started with ispMACH 4256ZE Breakout Board]]
  * [[Adding RESET button to ispMACH 4256ZE Breakout Board]]
  * [Connecting LCD to ispMACH 4256ZE Breakout Board](https://github.com/hpaluch/ispMach-LCD)
  * [[Solder 0.1in pins with ease|Solder tenth inch pins with ease]]
  * [Using ispMACH 4256ZE Breakout Board as UART](https://github.com/hpaluch/ispMach-uart)
  * [Learn Verilog HDL on ispMACH 4256ZE Breakout Board](https://github.com/hpaluch/ispMach-learn-verilog)
    learn _Verilog HDL_ by example - 5 lessons written so far
* Lattice FPGA
  * [[Getting started with Lattice ECP3 Versa Dev Kit]]

* PC Hardware
  * [[SSD]]
  * [[ZotacNano]]
  * [[Cubi]]
  * [[Lenovo]]
  * [[YubiKey]]

* PIC MCUs
  * Sep 2023: [Measure temperature with LM35 and PIC16F1579](https://github.com/hpaluch/PIC16F1579-LM35-Temp)
  * [ADC and PWM on PIC16F88](https://github.com/hpaluch/pic16f88-adc-pwm) - NEW!
  * [PIC16F88 Demo in ASM](https://bitbucket.org/hpaluch/pic16f88-demo.x) and
    [PIC16F88 Demo in C](https://bitbucket.org/hpaluch/pic16f88-c-demo.x) - LED driven from USB serial port.
    Both ASM and C code provided for comparison
  * [PIC16F88 Comparator and CCP demo](https://github.com/hpaluch/pic16f88-comp-ccp-ex.X)
  * [PIC USB Serial](https://bitbucket.org/hpaluch/pic-usb-serial) - software UART implementation 
    (transmit only) using PIC10F206
  * [PIC16F630 Temperature meter](https://bitbucket.org/hpaluch/temp_meter_16f630) with DS18B20 temperature sensor
  * [Motor w PIC10F206](https://bitbucket.org/hpaluch/motor_pic10f206) control motor with software
    PWM on PIC10F206
  * [Sound 10F206](https://bitbucket.org/hpaluch/sound10f206.x) simple sound and blinking LEDs - introductory
    project with PIC10F206 - heavily inspired by [Gooligum PIC tutorials - intro to baseline PIC & MPASM](http://www.gooligum.com.au/tutorials.html)
  * Debugging support for PIC10F206 - you have to look at this page:
    - https://www.microchip.com/wwwproducts/DevTool/PIC10F206
    - this PIC has no ICD (In-Circuit Debugger) so you have to use so
      called "AC Header board" - in this example AC162059. However
      you also need right debugger tool (today only ICD4)....
  * [[Microstick II board notes]]
  * Microstick II projects:
    - [USB CDC (Virtual COM port) demo](https://github.com/hpaluch/pic24fj-usb-cdc-mcc.X)
      - virtual COM port on USB using PIC24FJ64GB002
    - [PIC24FJ Thermometer with DS18B20 and 4-digit LED](https://github.com/hpaluch/microstick2-projects#project-pic24fj-thermometer)
    - [PIC24FJ with SPI Olimex LCD3310 display demo](https://github.com/hpaluch/microstick2-projects#project-pic24fj-with-lcd3310)
    - [Intro blinking LED projecs for PIC24FJ and PIC24HJ](https://github.com/hpaluch/microstick2-projects#trivial-projects)
      input signal frequency
    - [dsPIC33FJ LED Blinking introductory demo](https://github.com/hpaluch/dsPIC33fj-hello.X)
    - [dsPIC33FJ DSP gradual tutorial](https://github.com/hpaluch/dsPIC33fj-tutorial)
    - PIC32MX projects:
      - [PIC32MX Temperature meter with TC74](https://github.com/hpaluch/pic32mx-tc74-temperature)
        my first project utilizing MCC Harmony Core libraries (Debug, Console, I2C and others)
      - [PIC32MX LED Blinking introductory demo](https://github.com/hpaluch/pic32mx-blink)
      - [PIC32MX LED PWM introductory demo](https://github.com/hpaluch/pic32mx-pwm)
      - [PIC32MX Comparator](https://github.com/hpaluch/pic32mx-comp) using comparator to measure
  * dsPIC33CH (Dual Core) Curiosity board projects:
    - [dsPIC33CH Curiosity demos](https://github.com/hpaluch/dsPIC33CH-Curiosity) - including ADC, PWM,...
    - old Demos: https://github.com/hpaluch-pil/dsPIC33CH-Curiosity-Demo
    - Q15 math demo: https://github.com/hpaluch-pil/dspic-q15-demo.X
    - Timers and Synchronized PWM: https://github.com/hpaluch/dsPIC33CH-Curiosity-Timers
    - please see also SMPS notes below (Curiosity board supports Buck and Boost DC to DC converters)

* [PIC32MX470-Curiosity DM320103](https://www.microchip.com/en-us/development-tool/dm320103)
  and [PIC32 Audio Codec Daughter Board WM8904 AC328904](https://www.microchip.com/en-us/development-tool/ac328904
) boards:
  - Getting started - https://github.com/hpaluch/PIC32MX470-Curiosity - work in progress

* PIC and Switch Mode Power Supply  (SMPS):
  - really good introduction: https://www.microchip.com/webinars.microchip.com/WebinarDetails.aspx?dDocName=en528010 - you can download both slides and text on http://www.microchip.com/stellent/groups/SiteComm_sg/documents/Training_Tutorials/en528010.pdf 
    Described:
    - DC to DC converters:
      - Buck (step-down)
      - Boost (step-up)
      - Push-Pull
    - AC to DC converters:
      - Fly-back
      - 2 switch forward
      - Push-Pull
      - Half-Bridge
      - Full-Bridge
  - microchipdeveloper.com - links that will be soon gone
    - https://microchipdeveloper.com/pwr3201:fundamental-concepts-of-control-theory
    - http://microchip.wikidot.com/pwr3101:analog-design-review
    - https://microchipdeveloper.com/pwr3101:transition-to-digital-number-c
    - https://microchipdeveloper.com/8bit:slopecomp
    - https://microchipdeveloper.com/led:led-lighting-smps-topologies

* QNX Neutrino RTOS 7
  * [Demonstrate flock(2) pitfalls on some QNX RTOS 7 filesystems](https://github.com/hpaluch/flock_demo)

* RHEL/CentOS
  * [[Missing NVidia Network driver]]
  * [[Detect Virtualization Type in guest OS]]
  * [[Quick GitLab setup]]

* Ubuntu
  * [[Ubuntu debloat]]
  * [[Fix printing on LaserJet 1100A]]
  * [[Using autofs to mount ISO images]]
  * [[Using free OCR in Ubuntu]]
  * [[Caching DNS requests]]
  * [[NTP tips]]
  * [[Grafana InfluxDB and Telegraf]]
  * [[Ubuntu k8s]] [[Ubuntu LXD Cluster]] [[Ubuntu MAAS KVM]] [[Ubuntu Core on SUSE]]
  * [[BTRFS]]
  * [[ZFS]] [[ZFS Proxmox]]

* Virtualization
  * [[LibVirt]]
  * [[Install Windows7 on KVM Qemu]]
  * [[Linux guest under KVM]]
  * [[PVE Proxmox Tips]]
  * [[Installing XP SP3 under Proxmox VE]]
  * [[Installing Windows 7 under Proxmox VE]]
  * [[Containers in Proxmox VE]]
  * [[Proxmox in Azure]] - work in progress (WIP)
  * [[Quick ESXi 6.5 review]]
  * [[Ovftool]]
  * [[Xen]] - Xen Hypervisor - first open source virtualization for Linux
  * [[XenServer 7.4]] - Xen based distribution from Citrix
  * [[XCP ng]] - another Xen based distribution - alternative to Xen Server from Vates
  * [[oVirt 4]]
  * [[Simple MySQL benchmarks]]
  * [[Simple MySQL benchmarks 2023]] - working on new, revised tests
  * [[Hypervisor Memory overcommit tests]]
  * [[Running Hyper-V Server on K9N Platinum]]
  * [[Windows Admin Center]] - 
  * [[Hyper-V Server 2016 setup]]
  * [[Hyper V]] common notes on Hyper-V
  * [[VM Image to bare-metal disk]]
  * [[ESXi 5.1 tips]]
  * [[ESXi 6 AHCI]] and [[AHCI]] page in general.
  * OpenStack
    * please see lot of presentations on:
      * https://docs.openstack.org/infra/publications/
    * [[DevStack Quick Start]] [[DevStack 2 interfaces]]
    * [[OpenStack from Scratch]] - single script OpenStack setup including LinuxBridge, ML2/OVS and ML2/OVN
      variants. Or go to directly to repostiory: https://github.com/hpaluch/osfs  
    * [[PackStack Quick Start]]
    * [[OpenStack from Scratch]]
    * [[OpenStack AIO in Azure]]
    * [[OpenStack StarlingX]]
    * [[Microstack]]
    * [[OVN]]
    * [[OVS]]
  * [[OpenNebula]]
  * [[ApacheCloudStack]]

* Webapps
  * [[NextJS]] comments on React and Next.js tutorial from Vercel (how to run local PostgreSQL db on Fedora)
  * [[Ruby on Rails]]
  * [[Vue]]
  * [[SymphonyCMS]]

* Windows related
  * [[AtlasOS]] - make your Windows 10+ great again!
  * [[RDP from Linux]]
  * [[Create dll example in VisualStudio 2015]]
  * [[WSO2 EI Introduction]]
  * [[Connecting HP LaserJet 1100 to USB]]
  * [[Experience with Edge Browser]]
  * [[WordPad - hidden treasure]]
  * [[Installing Media Player in Windows N]]
  * [[Favorite programs for Windows]]
  * [[gVim printing in Fixedsys font]]
  * [[Active Directory tips]]   
  * [[Linux exFat traps]]
   
* Video
  * [[FFmpeg examples]]

* Xilinx projects
  * [[Xilinx]] - random Xilinx notes - for AC701 and Basys3
  * CoolRunner II projects:
    * [Introductory project for CoolRunner-II CPLD Starter Board](https://github.com/hpaluch/crnr-ii-intro) - this
      version contains project files which is convenient, but may cause issues
    * [TCL generated: Introductory project for CoolRunner-II CPLD Starter Board](https://github.com/hpaluch/crnr-ii-intro-tcl) - project is genreated from TCL script - should be portable
    * CoolRunner-II project sandbox on: https://github.com/hpaluch/crii-sandbox
    * [Decimal counter on CoolRunner-II](https://github.com/hpaluch/crii-count10-tcl) - 4-digit decimal counter,
      noteworthy my [BCD counter Verilog module](https://github.com/hpaluch/crii-count10-tcl/blob/master/uptime.v)
      supports any number of BCD digits (here used 4)
  * Basys 3 projects:
    * [MMCM basic 8 MHz clock example](https://github.com/hpaluch/basys3_mmcm_tcl)
# Resources

* [Henryk's Development Blog](https://hpaluch.github.io)
* [[Henryk's website|http://www.henryx.info]]
* [[Henryk's GitHub repositories|https://github.com/hpaluch]]
* [[Henryk's BitBucket repositories|https://bitbucket.org/hpaluch]]

[STM32CubeMX]: https://www.st.com/content/st_com/en/products/development-tools/software-development-tools/stm32-software-development-tools/stm32-configurators-and-code-generators/stm32cubemx.html
