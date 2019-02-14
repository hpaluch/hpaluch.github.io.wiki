# Getting started with KeeYees USB Logic Analyzer

I was amazed by simplicity of simliar device
on article [Using the USB Logic Analyzer with sigrok PulseView]
and decided to order [KeeYees USB Logic Analyzer mit 12er 6 Farben Prüf Test Clips Set] from German Amazon.de.

# Setup 

I tested this device under Windows 10 Home N/amd64 OS.

All required software can be downloaded
from [sigrok Downloads] page. In my case
I downloaded [Windows - PulseView 0.4.1 (64bit)]

Then run downloaded `pulseview-0.4.1-64bit-static-release-installer.exe`.
The installation should went smoothly.

Now you need to assign `WinUSB driver` to your Analyzer:
* connect your Logical Analyzer to USB
* from Windows menu run `ZaDig (PulseView)`
* select your devie:
  - if it is now visible then click on `Options` -> `List all Devices`
  - and select device named `fx2lafw`
  - also you may verify `USB ID` - in my case it is `0925` and `3881`


[[files/driver-install.png|alt=ZaDig driver install]]

* then click on `Install Driver (WinUSB)`
* after a while there should appear message "The driver was instlled successfully"


# Running PulseView

Now you can run `PulseView` from Windows menu.
f you see `Saleae Logic` (!!!) in device name then your logic analyzer
is ready

# Gathering RS232 communication

Here is my setup:
* using `USB Console Cable #954` as UART

[[files/logic-analyzer-usb-console-954.jpg|alt=Analyzer w USB serial cable]]

Pin connections are:

|USB Console Cable #954|Logic Analyzer|
|----------------------|--------------|
|GND - black|GND|
|RXD - geen|CH1|
|TXD - white|CH2|


Here is result:


[[files/pulseview-uart-9600.png|alt=PulseView decoding UART]]


[Windows - PulseView 0.4.1 (64bit)]: https://sigrok.org/download/binary/pulseview/pulseview-0.4.1-64bit-static-release-installer.exe
[sigrok Downloads]: https://sigrok.org/wiki/Downloads
[Using the USB Logic Analyzer with sigrok PulseView]: https://learn.sparkfun.com/tutorials/using-the-usb-logic-analyzer-with-sigrok-pulseview/all
[KeeYees USB Logic Analyzer mit 12er 6 Farben Prüf Test Clips Set]: https://www.amazon.de/KeeYees-Logic-Analyzer-Farben-Arduino/dp/B07K6G55WG/
