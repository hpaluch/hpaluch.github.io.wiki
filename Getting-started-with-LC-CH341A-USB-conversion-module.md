# Getting started with LC CH341A USB conversion module

Recently I bought [DollaTek CH341A USB zu UART/IIC/SPI/TTL/ISP Adapter EPP/MEM Parallelwandler]
with very promising features (from [CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]):

* parallel printer port, MEM and EPP interfaces
* standard UART port serial interface (supported by plain Windows as `COMx` port)
* I<sup>2</sup>C, SPI serial interface (supported by vendor driver)
* 5V and 3,3V modes
* indicator LEDs for UART and SPI/I2C communication



> However be warned that lot of information and software is mostly in Chinese language.

The Dollatek is actually only seller. Adapter Vendor is [Shenzhen LC technology co., LTD]
and USB board support page is [CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter].

NOTE: There is link to [Technical info] to download `LC-TTL-CH341A_EN.zip` but it points to Baidu storage page requiring Baidu login (all in Chinese).

Fortunately the driver is provided by [Vendor CH341 Search page] where most important links are:
* [CH341SER.ZIP] - USB driver for CH341 chip in Serial mode (I2C, SPI)
* [CH341PAR.ZIP] - USB driver for CH341 chip in Parallel mode (EPP, MEM)

Basic documentation is available on these vendor pages:
* [CH341DS1.PDF] - introductory data sheet in English
* [CH341DS2.PDF] - advanced data sheet including timing diagrams for EPP and MEM modes

NOTE: Google Translator can do quite good job - it is strongly recommended for use :-)

[CH341DS2.PDF]: http://www.wch.cn/downloads/file/24.html
[CH341DS1.PDF]: http://www.wch.cn/downloads/file/16.html
[CH341PAR.ZIP]: http://www.wch.cn/downloads/file/7.html
[CH341SER.ZIP]: http://www.wch.cn/downloads/file/5.html
[Vendor CH341 Search page]: http://www.wch.cn/search?t=all&q=ch341
[Technical info]: https://pan.baidu.com/s/1KpKl6mXmcWPbwBXPX1WiCA
[Shenzhen LC technology co., LTD]: http://www.chinalctech.com/index.php?_m=mod_static&_a=view&sc_id=6
[CH341A USB to UART/IIC/SPI/TTL/ISP adapter EPP/MEM Parallel converter]:http://www.chinalctech.com/index.php?_m=mod_product&_a=view&p_id=1220
[DollaTek CH341A USB zu UART/IIC/SPI/TTL/ISP Adapter EPP/MEM Parallelwandler]:https://www.amazon.de/gp/product/B07DJZDRKG/

