# Adding RESET button to ispMACH 4256ZE Breakout Board

It may sound strange (especially for IT crowd :-) - but this board/circuit has no RESET pin nor
RESET button. It is expected to use one of Input pins for RESET if needed.

> WARNING: This article is work in progress..

To use this tutorial you should have working hardware and software
as described in [[Getting started with ispMACH 4256ZE Breakout Board]]

# Creating RESET button/circuit

TODO: photo/scheamtic

TODO: negative RESET signal is connecte dot IN 72



## Creating test project

Now when we have RESET button we should test it - we shall create trivial project
that would show:
* RESET state on LED D1
* inverted RESET state on LED D2

To create new project do the following:
* run _ispLEVER CLASSIC 2.0_
* click on _File_ -> _New Project..._
* Fill in:
  - Project Name: `res_test`
  - Location: `c:\projects\res_test`
  - Design Entry Type: `Verilog HDL`
  - Synthesis Tool: `Synplify`
  - Simulator Tools: `Active-HDL`
* click on `Next`
* select following:
  - Family: `ispMACH 4000`
  - Device: `LC4256ZE`
  - Speed Grade: `-5.8`
  - Package Type: `144TQFP`
  - Operating Conditions: `Commercial` (the only option in my case)
  - Part Name (just check): `LC4256ZE-5TN144C` (should be same as name of Lattice chip on PCB)
* click on `Next`

...


