# Getting started with ST NUCLEO-F767ZI board

The [NUCLEO-F767ZI] is development board
with []
belonging [ARM Cortex-M7] family.
The board has integrated USB [ST-LINK] programmer/debugger with
additional virtual COM port.  

I ordered my piece on [Amazon.de] to omit awful toll/tax paperwork if ordered
overseas. 
         
         
Please see [STM32 Nucleo boards - Unified scalable offering] for "bird-view"
information.

# Setup

You need at least:
* [NUCLEO-F767ZI] development board
* PC Running Windows OS (tested Windows 10 Home N) - official ST-Link driver
  is for Windows only. Most development environments support also Linux.
* micro-USB cable to connect board to PC (NOT included with board)
* good Internet connection to download around 2GB of required software 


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
         
                                                                          


[NUCLEO-F767ZI]: https://www.st.com/en/microcontrollers/stm32f767zi.html
[Amazon.de]: https://www.amazon.de/dp/B072MMZZBK/ref=pe_3044161_185740101_TE_item
[STM32 Nucleo boards - Unified scalable offering]:https://www.st.com/resource/en/flyer/flstm32nucleo.pdf
[STSW-LINK009]: https://www.st.com/content/st_com/en/products/development-tools/software-development-tools/stm32-software-development-tools/stm32-utilities/stsw-link009.html



 