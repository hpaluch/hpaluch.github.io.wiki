# Getting started with LC CH341A USB conversion module

Recently I bought [DollaTek CH341A USB zu UART/IIC/SPI/TTL/ISP Adapter EPP/MEM Parallelwandler]
with very promising features (from [CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]):

* standard parallel printer port (LPT) interface
* parallel MEM and EPP interfaces (supported by vendor driver)

* standard UART port serial interface (supported by plain Windows as `COMx` port)
* I<sup>2</sup>C, SPI serial interface (supported by vendor driver)
* 5V and 3,3V modes
* indicator LEDs for UART and SPI/I2C communication

> However be warned that lot of information and software is mostly in Chinese language.

Here are close up pictures of my piece:

[[files/ch341-5v-i2c-spi.jpg|alt=Factory default settings of CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]]

[[files/ch341-bottom.jpg|alt=bottom of CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]]


The Dollatek is actually only seller. Adapter Vendor is [Shenzhen LC technology co., LTD]
and USB board support page is [CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter].

Key file is now available as [LC-TTL-CH341A_EN.zip]  on
board vendor page [CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]. NOTE: It seems that after site update the link is now lost, but
that download fortunately still works.


This ZIP file contains following directories:
* `Datasheet\` - both `CH341DS1.PDF` and `CH341DS2.PDF` (note: in Chinese lang.)
* `Drivers\`   - drivers for Windows/Linux/Android/Mac
* `Schematic\` - schematic PCB layout and Bill of Material of this USB board
* `Tools\` - lot of demos and tools
* file `CH341A USB Convert Module.doc` - Word document - basic introduction
  (jumpers, modes, pins...)


However you can also try driver provided by [Vendor CH341 Search page] where most important links are:
* [CH341PAR.ZIP] - USB driver for CH341 chip in Parallel mode (EPP, MEM)
                   **and also for I2C and SPI**
* [CH341SER.ZIP] - USB driver for CH341 chip in UART mode (not needed
                   in most Windows except antique Win9x/ME)
> NOTE:
> 
> For `UART` mode or `Parallel printer (LPT)` mode you
> need NOT these drivers. Windows in such case provides stock
> drivers for these devices.


Basic documentation is available on these chip vendor pages:
* [CH341DS1.PDF] - introductory data sheet in English
* [CH341DS2.PDF] - advanced data sheet including timing diagrams
  for EPP and MEM modes - only in Chinese

NOTE: Google Translator can do quite good job - it is strongly recommended for use :-)


# UART Setup

This is most simple setup useful for introduction.
Ensure that your jumpers are at:

* UART (jumper `I2C/SPI` or `UART`)
* optional `3.3V` - both voltage jumpers in 3.3V position.

See picture below for example:

[[files/ch341-3v3-uart.jpg|alt=3.3V UART mode of CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]]

Setup is very easy:
* connect your CH341A USB adapter to USB
* wait until Window install a driver
* in `Device Manager` you should see
  entry in `Ports (COM & LPT)` -> `USB-SERIAL CH341A (COMx)`
* also there should be lighting **blue LED** on USB board.

> NOTE: Sometimes windows does not install driver on 1st attempt
> (there will be `Unknown device` in `Device Manager`.
> In such case disconnecting and connecting USB adapter again should
> resolve this problem.

Now you can use any suitable tool (for example Putty in Serial mode)
to test USB UART mode. When you press nay key there should be
**RED LED** blinking while transmission is in progress.

NOTE: Actual UART data are on following pins:

|PIN|Description|
|---|-----------|
|GND|common ground|
|TXT|transmit (CH341 Output pin)|
|RXD|receive  (CH341 input pin)|
|VCC|supply voltage +3.3V (output provided by board)|

Transmit was verified using
my guide from [[Getting started with KeeYees USB Logic Analyzer]]

# SPI Example

Following projects are available:
* [SPI shift register example for CH341 USB adapter]
* [Accessing Microwire EEPROM 93LC86 from LC CH341A USB using SPI mode] - now
  can both READ and WRITE data to EEPROM.

# I2C Example

* [How to access I2C EEPROM 24C01C from LC CH341A USB Adapter](https://github.com/hpaluch/ch341-i2c-24c01c) - good
  example for beginner because it uses stock EEPROM routines already provided by `CH341DLL.DLL` library.
* [Using I2C CJMCU-75 board with digital temperature sensor LM75A](https://github.com/hpaluch/i2c-cjmcu-75)
  see [VS2010 project](https://github.com/hpaluch/i2c-cjmcu-75/tree/master/ch341-i2c-lm75a)  


# MEM Example

TODO: In queue


[Accessing Microwire EEPROM 93LC86 from LC CH341A USB using SPI mode]: https://github.com/hpaluch/ch341-spi-93lc86
[LC-TTL-CH341A_EN.zip]: http://www.mediafire.com/file/r9yjxqp7k753jei/LC-TTL-CH341A_EN.zip/file 
[SPI shift register example for CH341 USB adapter]: https://github.com/hpaluch/ch341-spi-shift-reg
[CH341DS2.PDF]: http://www.wch.cn/downloads/file/24.html
[CH341DS1.PDF]: http://www.wch.cn/downloads/file/16.html
[CH341PAR.ZIP]: http://www.wch.cn/downloads/file/7.html
[CH341SER.ZIP]: http://www.wch.cn/downloads/file/5.html
[Vendor CH341 Search page]: http://www.wch.cn/search?t=all&q=ch341
[Technical info]: https://pan.baidu.com/s/1KpKl6mXmcWPbwBXPX1WiCA
[Shenzhen LC technology co., LTD]: http://www.chinalctech.com/index.php?_m=mod_static&_a=view&sc_id=6
[CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]: http://www.chinalctech.com/cpzx/Programmer/Serial_Module/2019/0124/266.html
[DollaTek CH341A USB zu UART/IIC/SPI/TTL/ISP Adapter EPP/MEM Parallelwandler]:https://www.amazon.de/gp/product/B07DJZDRKG/

