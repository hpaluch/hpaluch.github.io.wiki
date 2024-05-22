# Mint Linux

Mint Linux is currently the only distribution that still supports my old NVidia GT218 card
with proprietary driver version 340. However you may only use Mint up to 20 (including)
as pointed on:
- https://forums.linuxmint.com/viewtopic.php?t=413778

I tested this version:
- https://mirrors.nic.cz/linuxmint-cd/stable/20.3/linuxmint-20.3-xfce-64bit.iso

And yes - after install just invoked "Driver Manager" as described on:
- https://linuxmint-installation-guide.readthedocs.io/en/latest/drivers.html

And verified with `inxi -G --display`:
```
Graphics:  Device-1: NVIDIA GT218 [GeForce 210] driver: nvidia v: 340.108 
           Display: x11 server: X.Org 1.20.13 driver: nvidia unloaded: fbdev,modesetting,nouveau,vesa 
           resolution: 1440x900~60Hz 
           OpenGL: renderer: GeForce 210/PCIe/SSE2 v: 3.3.0 NVIDIA 340.108 
```

So my first impression: Thumbs up, for Mint!

Also because it is basically fork of Ubuntu one can utilize most experience with Ubuntu and
Debian - good old `apt` is there. And nobody coerces you to use snap...

