# Getting started with ST NUCLEO-F767ZI board

The [NUCLEO-F767ZI] is development board
with [STM32F767ZI]
belonging [ARM Cortex-M7] family.
The board has integrated USB [ST-LINK] programmer/debugger with
additional virtual COM port.  

I ordered my piece on [Amazon.de] to omit awful toll/tax paperwork if ordered
overseas.
         
Please see [STM32 Nucleo boards - Unified scalable offering] for "bird-view"
information.

NOTE: ARM Cortex has 3 major families:
* Cortex-M - smallest one also called "microcontroller" or "deeply embedded".
             No OS support (because there is no MMU), however some
             may run RT OS.
* Cortex-R - for Real-Time OS
* Cortex-A - "application" level - includes OS support. This one
             is most likely to be in your mobile phone.


# Setup

You need at least:
* [NUCLEO-F767ZI] development board
* PC Running Windows OS (tested Windows 10 Home N) - official ST-Link driver
  is for Windows only. Most development environments support also Linux.
* micro-USB cable to connect board to PC (NOT included with board)
* good Internet connection to download around 2GB of required software 

Please start with [Getting started with STM32 Nucleo board software development tools]
document for basic setup overview


Following steps are required to start development with Nucleo board:
* download ST-Link driver for Windows
* install ST Link drivers for Windows
* verify boards Jumpers 
* connect board
* download development environment
* download sample project
* build and run sample project

NOTE: If you become lost go to official [NUCLEO-F767ZI] as starting point. 

## Downloading ST-Link driver

NOTE: The driver should be installed **prior** connecting board to USB port
to ensure that ST's driver was not overshadowed by some generic Windows driver. 

* Go to page [STSW-LINK009]
* click on `Get Software` button at the bottom of page
* you will be asked for your `name` and `e-mail`
* once submitted you need to check your e-mail and click on `Download link`
  in your e-mail
  
NOTE: Do not close your browser Window - this will allow you to download
other programs without need to enter name and/or e-mail again.  

You should get file `en.stsw-link009.zip`

## Installing ST-Link drivers

* Extract zip file `en.stsw-link009.zip` downloaded in previous section.
* Run batch launcher `stlink_winusb_install.bat`
* confirm Windows UAC dialog
* and follow installation Wizard steps as usual - agree on everything and
  click Next, Next...
* confirm Security dialog
* the installation should finish without errors.

## Verify board Jumpers

The jumpers should be already in right position but it is OK to double-check.

According to [STM32 Nucleo-144 boards] to section `5.1 Getting Started`:
* JP1 PWR-EXT - `OFF` (open) 
* JP3 `ON` (closed) on U5V, other pins open
* JP5 IDD `ON`
* CN4 `ON` (there should be 2 jumpers closed)

## Connect board to PC

Now there is the 1st moment of truth - connect your board to PC using
micro-USB cable to connector *CN1* on board (on small ST-Link board).
Beware there is also "user" USB-connector `CN3` that
can be accessed from ARM CPU...

If everything is OK, you should see:

* LED *LD4* COM on (red light)
* LED *LD6* POWER on (green light)
* user LED *LD3* quickly blinking (red light)

If you press button *B1* USER you can toggle one of LEDs:
1. LED *LD2* slowly blinking - blue light
1. LED *LD1* very slowly blinking - green light
1. again LED *LD3* quickly blinking - red light


Now it is right time to prepare development environment.

# TODO
....                                                                        


[NUCLEO-F767ZI]: https://www.st.com/en/microcontrollers/stm32f767zi.html
[Amazon.de]: https://www.amazon.de/dp/B072MMZZBK/ref=pe_3044161_185740101_TE_item
[STM32 Nucleo boards - Unified scalable offering]:https://www.st.com/resource/en/flyer/flstm32nucleo.pdf
[STSW-LINK009]: https://www.st.com/content/st_com/en/products/development-tools/software-development-tools/stm32-software-development-tools/stm32-utilities/stsw-link009.html
[STM32F767ZI]: https://www.st.com/resource/en/datasheet/stm32f767zi.pdf
[ARM Cortex-M7]: https://community.arm.com/cfs-file/__key/telligent-evolution-components-attachments/01-2142-00-00-00-00-52-96/White-Paper-_2D00_-Cortex_2D00_M-for-Beginners-_2D00_-2016-_2800_final-v3_2900_.pdf
[Getting started with STM32 Nucleo board software development tools]: https://www.st.com/content/ccc/resource/technical/document/user_manual/1b/03/1b/b4/88/20/4e/cd/DM00105928.pdf/files/DM00105928.pdf/jcr:content/translations/en.DM00105928.pdf
[STM32 Nucleo-144 boards]: https://www.st.com/content/ccc/resource/technical/document/user_manual/group0/26/49/90/2e/33/0d/4a/da/DM00244518/files/DM00244518.pdf/jcr:content/translations/en.DM00244518.pdf