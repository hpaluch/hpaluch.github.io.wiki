# NuttX

> Status: early work in progress

NuttX is popular RT system for small embedded controllers (for example STM32 Cortex-M family).

What is even more important there exists open source Simulink clone called "pysimCoder" which
is able to generate code for NuttX.

I'm newbie to both projects but I want to learn how control systems are designed.

Project Homepages:

- https://nuttx.apache.org
- https://github.com/robertobucher/pysimCoder


# Setup

There are generally needed two systems:
* Host OS for development (usually Linux)
* Target where NuttX is run (usually small embedded controller with ARM Cortex-M7)


# Setup Host OS

- Tested Host OS: Debian 12, Mar 2024
- following: https://nuttx.apache.org/docs/latest/quickstart/install.html

Installing required packages:
```shell
# first we have to install most of development environment:
sudo apt install \
  bison flex gettext texinfo libncurses5-dev libncursesw5-dev xxd \
  gperf automake libtool pkg-config build-essential gperf genromfs \
  libgmp-dev libmpc-dev libmpfr-dev libisl-dev binutils-dev libelf-dev \
  libexpat-dev gcc-multilib g++-multilib picocom u-boot-tools util-linux

# Now we need kconfig (Kernel config - reused for this project) frontends
sudo apt-get install kconfig-frontends-nox

# Finaly we need to install cross-compilers for Targets:
sudo apt install gcc-arm-none-eabi binutils-arm-none-eabi
```

Now we will follow instructions to get required sources from git:
```shell
mkdir ~/nuttxspace
cd    ~/nuttxspace
sudo apt-get install git
git clone https://github.com/apache/nuttx.git nuttx
git clone https://github.com/apache/nuttx-apps apps
```

Building for target:
- following https://nuttx.apache.org/docs/latest/quickstart/compiling_make.html

List available targets:
```shell
cd nuttx
# command below takes lot of time!
./tools/configure.sh -L | tee ~/boards.txt
```

## Example: STM32F7 Nucleo F767ZI

Target: [STM NUCLEO-F767ZI][STM NUCLEO-F767ZI]

> TODO: I have to bring back my board to test it

Here is list for my board STM32 Nucelo F767ZI:
```
fgrep 767 ~/boards.txt 

  nucleo-144:f767-evalos
  nucleo-144:f767-netnsh
  nucleo-144:f767-nsh
```

NSH is nut-shell - nice interface controlled over UART.

NOTE: If you are daring you can even try `netnsh` target (using LAN interface
on F767ZI board - I don't use it)

Trying:
```shell
cd ~/nuttxspace/nuttx
./tools/configure.sh -l nucleo-144:f767-nsh
# easy wasy to customize:
make menuconfig
```
In menu config try:
- Modifed version from: `https://www.youtube.com/watch?v=heSkSd-_70g`
- Device Drivers -> LED Support:
  - Enable: LED driver
  - Enable: Generic Lower Half LED Driver
- Application Configuration -> Examples:
  - Enable: LED driver example
  - TODO: which LEDs to enable
- Application Configuration -> NSH Library -> Disable Individual commands
  - ensure that "Disable printf" is NOT checked

Now you can go to Exit as long as you exit from menuconfig.
To build binary for target:
```shell
# may take lot of time...
make
```
Above command should build target bitstream: `nuttx.bin`

Flashing
- https://nuttx.apache.org/docs/latest/quickstart/running.html
```shell
sudo apt-get install openocd
```

And then:
```shell
cd ~/nuttxspace/nuttx/
# TODO: verify
# files are under: /usr/share/openocd/scripts
# Note that for STM32F7 we have to use stm32f7x.cfg instead of stm32f1x.cfg!
# However stlink-v2 is same (ST Link V2 programmer)
openocd -f interface/stlink-v2.cfg -f target/stm32f7x.cfg -c 'init' \
  -c 'program nuttx/nuttx.bin verify reset' -c 'shutdown'
```

TODO: Console:
```shell
picocom -b 115200 /dev/ttyUSB0
```

## Example: pic32mx

There are two PIC classes supported:
- SAM - Cortex-M originally Atmel
- PIC32MX and PIC32MZ

I have two boards with PIC32MX (MicrostickII and Curiosity 470MX). There

```shell
fgrep pic32mx ~/boards.txt 

  pic32mx7mmb:nsh
  pic32mx-starterkit:nsh
  pic32mx-starterkit:nsh2
  sure-pic32mx:nsh
  sure-pic32mx:usbnsh
```

Trying:
```shell
mkdir ~/nuttxspace/pic32mx
cd ~/nuttxspace/pic32mx
# trick to save bandwidth:
git clone  ~/nuttxspace/apps
git clone  ~/nuttxspace/nuttx
```

Actually most close board is here:
- `~/nuttxspace/pic32mx/nuttx/boar~/mips/pic32mx/mirtoo/configs/nsh/defconfig`
- Microstick II uses `PIC32MX250F128B` while `mirtoo` uses `PIC32MX250F128D`
- targets:
  ```
  mirtoo:nsh
  mirtoo:nxffs
  ```

- trying:

```shell
cd ~/nuttxspace/pic32mx/nuttx
./tools/configure.sh -l mirtoo:nsh
make menuconfig
make
Oops:
```

Problem: requires: `mips-elf-gcc`
- but there is one in: https://aur.archlinux.org/packages/mips-elf-gcc
- trying modified build from PKBUILD:

```shell
mkdir ~/gcc
cd ~/gcc
git clone https://aur.archlinux.org/mips-elf-gcc.git
# we will use build instructions from this:
cat mips-elf-gcc/PKGBUILD

cd ~/gcc
pkgver=12.2.0
curl -fLO https://ftp.gnu.org/gnu/gcc/gcc-$pkgver/gcc-$pkgver.tar.xz
tar xf gcc-$pkgver.tar.xz
```

# Resources

Here are popular videos on these topics:


* NuttX
  * https://www.youtube.com/watch?v=heSkSd-_70g&list=PLd73yQk5Fd8JEsVD-lhwYRQKVu6glfDa8 
    Discovering NuttX's Features (playliest) 
  * https://www.youtube.com/watch?v=mbHbJ4P8QBg (in Czech)
* pysimCoder
  * https://www.youtube.com/watch?v=IwX_-FsSyVI
    - most important - from original author !
    - live demo of "inverted pendulum" (a bit resembles Segway).

[STM NUCLEO-F767ZI]: https://www.st.com/content/st_com/en/products/evaluation-tools/product-evaluation-tools/mcu-eval-tools/stm32-mcu-eval-tools/stm32-mcu-nucleo/nucleo-f767zi.html
