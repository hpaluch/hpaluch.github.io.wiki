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

* create initial Verilog HDL file `c:\projects\res_test.v` with this content:
```
// trivial RESET button test
module res_test (led,nrst);
  output [1:0] led;
  input nrst;

  assign led[0] = nrst;
  assign led[1] = !led[0];

endmodule
```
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
* click on `Add Source...` button
  * select file `c:\projects\res_test.v`
  * keep "Type of Source": `Verilog Module`
  * click on `OK`
* check on `Copy Source to Work Directory`
* click on `Next`
* click on `Finish` to confirm project information

Defining Input & Output PINS:
* Ensure that of "Yellow chip icon" is elected
* In Process window double-click on "Constraint Editor"
* wait a while (it will compile our Verilog HDL file first) until Constraint Editor appears
* to connect Input PIN to our RESET circuit:
  *  expand `res_test` -> `Input Pins` -> `nrst` - and double-click on `nrst`
     - type `72` in `Pin` cell 
     - I/O type should be already `LVCMOS18` (our bank Vcc is connected to 1.8V on board- so it is only valid option)
     - on "Pull" select `OFF` (we have our own Pull-UP resistor in RESET Circuit)
* to connect output LED D1:
  * expand and double-click
    on `res_tests` -> `Output Pins` -> `led(1:0)` -> `led_0_`
  * fill in:
    - Pin: 71 (see `ispMACH4256ZEBreakoutBoardEvaluationKitUsersGuide.PDF`
      "Figure 6. J1 Header Landing and LED Array Callout" to verify.
    - Pull: OFF (maybe not needed?)
* to connect output LED D2:  
  * expand and double-click
    on `res_tests` -> `Output Pins` -> `led(1:0)` -> `led_1_`
  * fill in:
    - Pin: 70 (see `ispMACH4256ZEBreakoutBoardEvaluationKitUsersGuide.PDF`
      "Figure 6. J1 Header Landing and LED Array Callout" to verify.
    - Pull: OFF (maybe not needed?)

  






