I recently bought [Microstick II][PIC Microstick II] demo board from [tme.eu][TME.eu Microstick II] - nice tiny and simple board for PIC24, dsPIC(33) and PIC32MX PDIP-28 micro-controllers.

Here are my 1st thoughts:

# USB cable

> Ensure that you are using *PROVIDED* USB cable only! When I tried old stock cable
> I got very weird errors (both timeouts and power suppply errors)

# Checking hardware connection for the 1st time.

I strongly recommend to start running `MPLAB X IPE` (v5.25 in my case) to verify that hardware
connection is working:

* install latest version of [MPLAB X IDE][MPLAB X IDE] (which contains also `MPLAB X IPE`).  Tested version `v5.25`
* ensure that switch is in `A` position on board
* there should be already placed `PIC32MX250F128B` in socket of board
* connect `Microstick II` to your PC using *provided* (from `Microstick II` package) USB cable.
* run `MPLAB X IPE`
* select:
  - family: `32-bit MCUs (PIC32)`
  - Device: `PIC32MX250F128B`
  - click on `Apply`
  - Tool: `Starter Kits (PKOB) S.No: BURxxxxx` (it should be already selected
* now click on `Connect`

You should see messages like:
```
Connecting to Starter Kit on Board...

Currently loaded firmware on Starter Kit on Board
Firmware Suite Version.....01.56.00
Firmware type..............PIC32MX
Programmer to target power is enabled - VDD = 3.250000 volts.
Target device PIC32MX250F128B found.
Device ID Revision = A1
```

# Import example project for PIC32MX

Ensure that you have installed
- latest [MPLAB X IDE][MPLAB X IDE] - you should confirm all additional environments (XC8, XC16, and XC32)
- for this PIC32MX example you alos need to install
  latest XC32 compiler from [XC compilers][XC compilers] download page.

NOTE:

If you installed compiler into non-default location you ikely need to register
it in `MPLAB X IDE`:
- run `MPLAB X IDE`
- go to `Tools` -> `Options` -> `Embedded` -> `Build tools`
- click on `Add...` and add path like `D:\APP\Microchip\xc32\v2.30\bin` in my example
- repeat above steps for all installed compilers.


Now you can proceed further
- exit `MPLAB X IPE` if it is still running (to avoid sharing conflict)
- download and unpack `MicroStickII PIC32 Code Example` from https://www.microchip.com/DevelopmentTools/ProductDetails/dm330013-2#additional-summary 
- run `MPLAB X IDE`
- click on `Start page` -> `Projects` -> `Import legacy`  to import above example project.
- when asked click on `Browse...` and select `BlinkLED.mcp`
- change device (!) to correct one: `PIC32MX250F128B` (the easiest way is to paste 
  full MCU name into `Device:` combo-box.
- on "Select tool" page select `Microchip kits` -> `Starter kits (PKOB)` -> `Microstick II SK`
- now select your `XC32` compiler on `Select compiler` page
- review and possibly change `Project Location:` (it will try to created it in original legacy project which
  is a bit odd).
- now click on Next and Finish



[XC compilers]: https://www.microchip.com/mplab/compilers
[MPLAB X IDE]: https://www.microchip.com/mplab/mplab-x-ide
[TME.eu Microstick II]: https://www.tme.eu/cz/details/dm330013-2/vyvojove-kity-pro-obvody-microchip/microchip-technology/
[PIC Microstick II]: https://www.microchip.com/DevelopmentTools/ProductDetails/dm330013-2