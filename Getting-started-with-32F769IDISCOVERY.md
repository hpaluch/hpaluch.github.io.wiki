# Getting started with STM 32F769IDISCOVERY

I went to:
- https://www.st.com/en/evaluation-tools/32f769idiscovery.html
clicked on "Direct order" and ordered "32F769IDISCOVERY Discovery kit"
- it was dispatched from Mouser and delivered by FedEx overseas
- I'm looking forward to play with color LCD touche display, Codec,
  SD card, USB and all other funny stuff

> WARNING!
> It is early document - I did not test board because of missing
> "reverse" USB cable...

Required additional accessories:
- USB A to Micro-USB cable to power and program board - NOT INCLUDED with board.

# How to build and deploy simple project with LCD

So far, only working demo (but 2/3 of screen are more grayed somehow...):
```
STM32Cube_FW_F7_V1.17.0\Projects\STM32F769I-Discovery\Examples\LCD_DSI\LCD_DSI_CmdMode_DoubleBuffer\SW4STM32
```

# How to start Full binary-only demo

> Does not work yet

Required additional accessories:
- USB penddrive for multi-media files (not sure about supported filesystem)
- USB micro A-Male to A-Female cable - required to connected USB pendrive
  directly to board


WARNING! Because of USB1.1 standard freshly connected device
may sink only up to 100 mA. Only when Driver finds it can
enable up to 500 mA on USB1.1 connector. Therefore you should
ensure that that proper driver is installed.

One way to install it is to go to page of "STM32CubeProg":
- https://www.st.com/en/development-tools/stm32cubeprog.html
- and download appropriate version (I tested 
`STM32CubePrg-W64` version 2.14.0

I connected board to PC using:
- `When You power on board - by connecting PC to Micro-USB`

But nearly nothing happened. Only these LEDs were on:
- `LD6 RED 5 V Power`
- `LD8 RED/GREEN STLINK COM` - RED

Now it is time to download some usable demo.
- go to: "STM32F7 performance software expansion for STM32Cube"
- on: https://www.st.com/en/embedded-software/x-cube-32f7perf.html
- and download `X-CUBE-32F7PERF 	STM32F7 performance software expansion for STM32Cube (AN4667)`
- and unpack it somewhere.

Now do this:
- Run STM32CubeProg
- click on TODO (File)
- select `....\32F769IDISCOVERY_demo\Binary\STM32769I-DISCO_DEMO_V1.0.0_FULL.hex`
- click on Connect button to connect to STM32 programmer
- finally on tab where .hex file is opened click on `Download` button
- it will take several minutes to Download .hex files to board.
- once finished click on Disconnect
- only when programmer is disconnected the ST-LINK activity LED will
  stop blinking and turn RED
Now we have to follow `32F769IDISCOVERY_demo\readme.txt`
- connect and format USB pendrive (preferably with FAT32)
- copy content of `32F769IDISCOVERY_demo\Media\` to USB pendrive
- safely remove USB drive from PC
- connect USB pendrive to Discovery board using Micro-A mail to
  A-female cable.

TODO:
