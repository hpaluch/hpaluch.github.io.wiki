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
- reliable **external** Power supply. Do NOT use any kind of USB
  supply (ST-LINK, Charger, or HS USB) - they will **appear** to work
  but there will be significant defects - see text below...
- USB A to Micro-B to program board
- but, again, do NOT use it Power board!

Before connecting board download manual from:
- homepage: https://www.st.com/en/evaluation-tools/32f769idiscovery.html
- manual link: https://www.st.com/resource/en/user_manual/um2033-discovery-kit-with-stm32f769ni-mcu-stmicroelectronics.pdf
- carefully study chapter `5.4  Power supply` and decide which EXTERNAL
  power supply (not usb) you will use.

# LCD Display warning!

If your display is Rev A9 - sticker `MB1166-A09` on display there are
**important** issues you have to solve:

> Original STM32CubeF7 applications will not work properly unless
> Program Code that is correctly modified for MB1166-A09 display!

Following modifications are required:
1. You must use firmware `STM32Cube_FW_F7_V1.17.1` or later:
   - go to page: https://www.st.com/en/embedded-software/stm32cubef7.html
   - and download both
     `en.stm32cubef7_v1-17-0.zip` and `en.stm32cubef7-v1-17-1.zip` and
     unpack them in that order overwriting older files...
1. Remove or un-define  macro `USE_STM32F769I_DISCO`  - IMPORTANT!
2. Enable preprocessor macro `USE_STM32F769I_DISCO_REVB03`
3. If your code directly calls OTM8001A_init() Following initialization change is required:

```c
// comment out line below
//   OTM8009A_Init(OTM8009A_COLMOD_RGB888, LCD_ORIENTATION_LANDSCAPE);
// add this line instead:
NT35510_Init(NT35510_FORMAT_RGB888, LCD_ORIENTATION_LANDSCAPE);
```

If your code calls rather `BSP_LCD_Init();` no other modification needed.
Good example is:
```
STM32Cube_FW_F7_V1.17.0\Projects\STM32F769I-Discovery\Examples\LCD_DSI\LCD_DSI_VideoMode_SingleBuffer\Src\main.c
```

Resources:
- https://community.st.com/t5/stm32-mcus-touch-gfx-and-gui/stm32f769i-disco-really-noisy-tft-lcd-display/td-p/55127
- https://community.st.com/t5/stm32-mcus-products/lcd-mb1166-a09-and-lcd-mb1166-a03/td-p/574834
- https://github.com/STMicroelectronics/STM32CubeF7/commit/6eed5bb15304480bbd7cde7a30208d579fbde9dc#diff-7f4e9ae42bf83eb3d8371345a2edafd6345f79f2d658eb863382f01c8a8f8ed4
- https://community.st.com/t5/stm32-mcus-touch-gfx-and-gui/stm32f469-discovery-looking-for-working-example-cubemx-touchgfx/td-p/199739

That was easy, but...

However there was second problem:
- after few minutes there are apparent several defects
- right 2/3 of display are darker than left 1/3
- even later display starts flickering and there are noticeable problems (garbage etc...)
- and even later it is blended and it looks like entry in tunnel
- RESET does not help - only power off for some time and power on again...

Partial Solution:
- I was intuitively feeling that it is power supply related issue - because after long
  power off it worked correctly for a while. While RESET or even short Power cycle
  did not help!
- So I changed Power Supply type to:
  - CN11 configured to `ext5v` (also valid for VIN)
  - connected lab PSU at 8V to VIN and GND on CN11
  - draw current at 8V is 0.4A
- it worked much longer
- but even then problems started again
- what I find that voltage regulator (nearby +5v connector)
  became quickly warm and even hot - and there is no sink

# Recommended BSP demo

There is nice BSP demo that does not require additional accessories and shows
most interesting hardware including display, audio codec, SD card and other
components test.

Required software:
* [STM32CubeProg][STM32CubeProg] tested v2.14.0 needed to store example
  audio data to Flash (IDE is able to store program only into flash)
* [STM32CubeIDE][STM32CubeIDE] tested v1.13.2
* [STM32CubeF7][STM32CubeF7] you need to download both
  main archive `en.stm32cubef7_v1-17-0.zip` and `en.stm32cubef7-v1-17-1.zip`.
  Unpack these archives into same (!) directory in specified order - the
  patch archive will overwrite few existing files.
  I use path `c:\Ac6\STM32Cube_FW_F7_V1.17.0`

How to build:
- we will use this example `c:\Ac6\STM32Cube_FW_F7_V1.17.0\Projects\STM32F769I-Discovery\Examples\BSP\SW4STM32\STM32769I-Discovery`
- if you have LCD display A09 revision you need to fix change
  macro.
- open file `.cproject` (from above location) in Text editor
- change line: `<listOptionValue builtIn="false" value="USE_STM32F769I_DISCO"/>
`
- to: `<listOptionValue builtIn="false" value="USE_STM32F769I_DISCO_REVB03"/>`
- now we can import this project to STM32CubeIDE
- run STM32CubeIDE
- click on Import ... -> General -> Import ac6 System Workbench for STM32
  Project
- select directory `c:\Ac6\STM32Cube_FW_F7_V1.17.0\Projects\STM32F769I-Discovery\Examples\BSP\SW4STM32\STM32769I-Discovery` (directory where
  are `.project` and `.cproject` Eclipse file.
- confirm Upgrade (original project are for previous IDE SW4STM32)
- now right-click on project and select `Build Project`
- ignore Warnings about `close()...` that are presented as error, however
  required .elf file is build anyway.
- now right-click on project and select Run As ... -> STM32 C/C++ Application
- Program target device

However to play audio sample we need to store it first to Flash memory:
- Run programmer IDE: STM32CubeProg
- select Download tab
- select file `c:\Ac6\STM32Cube_FW_F7_V1.17.0\Projects\STM32F769I-Discovery\Examples\BSP\Binary\audio_sample_tdm.bin`
- manually fill start address from readme.txt `0x08080000`
- and click Start Programming
- After programming push RESET button

Now watch display and follow instructions...

# How to start Full binary-only demo

> Does not work yet

Requires additional accessories to proceed beynd logo:
- USB penddrive for multi-media files (not sure about supported filesystem)
- USB micro A-Male to A-Female cable - required to connected USB pendrive
  directly to board

1. Download and install STM32CubeProg from: 
   https://www.st.com/en/development-tools/stm32cubeprog.html
   Tested version 2.14.0
2. Download and unpack somewhere ZIP with demo - tested url:
   https://www.st.com/content/ccc/resource/technical/binary_resources/compiled_demos/group0/73/8c/7f/19/ad/dd/42/e6/32F769IDISCOVERY_Demo/files/32F769IDISCOVERY_Demo.zip/jcr:content/translations/en.32F769IDISCOVERY_Demo.zip

Now:
1. Ensure that your board is properly powered - MUST use external
   Power supply (tested VIN, lab PSU 8V, 1A)
2. Connect your board to PC
3. Run STM32cubeProg
4. Now click on `Connect`
5. Ensure that ST-LINK was properly detected
6. You may be prompted that you have to upgrade ST-LINK firmware. 
   Answer yes and follow instructions
7. Before programming demo you have to enable "External Loader"
   Click on `EL` icon on the left and select `MX25L512G_STM32F769I-DISCO`
8. Before goind any furhter ensure that on right window
   "ST-LINK configuration" there is line "External loader: 
   MX25L512G_STM32F769I-DISCO". It must be there otherwise external
   Flash will be skipped and not programmed at all
9. now select tab "Download" (Download button)
10. and open in `File path` file `32F769IDISCOVERY_demo\Binary\STM32769I-DISCO_DEMO_V1.0.0_FULL.hex`
11. Check `Verify after programming` and check `Run afte programming`
12. Finally click on `Start programming`
13. Please be patient - it may easily take around 10-20 minutes...

# Simple Audio example

If you have no USB pendrive and "OTG opposite" cable (required for above full
demo to run) you can try simple Audio demo project:

1. open and build this project as usual using your favorite IDE
   (I tested CubeIDE importing SWT4 as `Import Ac6 workspace`)...

```
STM32Cube_FW_F7_V1.17.0\Projects\STM32F769I-Discovery\Examples\SAI\SAI_AudioPlay\SW4STM32\STM32F769I_Discovery
```
2. Program this project as usual (after build right-click on project
   and select Run As -> STM32 C/C++ Application
3. But it will not work YET!
4. You have to now open programmer (I use STM32CubeProg)
   - select Download
   - select file `STM32Cube_FW_F7_V1.17.0\Projects\STM32F769I-Discovery\Examples\SAI\SAI_AudioPlay\AudioFile\audio.bin`
   - manually fill start address from readme.txt `0x08010000`
   - and click Start Programming
5. When programming is finished you should hear guitar music
   using headphones or amplifier in Green 3.5mm jack CN7

Nice demo!

[STM32CubeIDE]: https://www.st.com/content/st_com/en/stm32cubeide.html
[STM32CubeF7]: https://www.st.com/en/embedded-software/stm32cubef7.html 
[STM32CubeProg]: https://www.st.com/en/development-tools/stm32cubeprog.html
