Quite often I solve problem how to connect many pins from devices to bread-board.
Finally I decided to use Amphenol cables as shown on picture
below (from [CH341A to LM75A project][Connecting LC CH341A USB Adapter to I2C Digital Temperature sensor LM75A]):

![Wiring CH341A, CJMCU-75 and Logical Analyzer together](https://github.com/hpaluch/i2c-cjmcu-75/blob/master/ch341-i2c-lm75a/assets/wiring-cjmcu75-ch341a-la.jpg?raw=true)

What you need
* suitable PCB - breakout-board for Amphenol connector and pins compatible with bread-board
* Amphenol cables and connectors

## PCB for Breakout-board

I designed trivial PCB using my favorite tool [Express PCB classic][ExpressPCB].
Design picture is below:

[[files/amphenol/my_pcb_orders.png|alt=Amphenol breakout-board]] 

Design file is here: [ExpressPCB design file](files/amphenol/my_pcb_orders.pcb "Amphenol breakout-board PCB")

NOTE: Design file contains also some supplemental breakout-patterns:
* 1x PLC44 socket for Xilinx XC9536XL CPLD
* 2x SOIC 8-pin with 0.05" pitch 

Feel free to replace them with any your design.

PCB Ordering notes:
* it is easy (order and pay directly from ExpressPCB program)
* WARNING! Ensure that your entered phone number is short as possible
  (I used country prefix and spaces which caused last digit to be missing on package label - source of troubles!).
  It seems that the limit is around 11 characters - after removal of `+` and spaces ` ` - so be careful. Probably
  omitting country prefix is the only way how to fit into limit (because our mobile number has 9 digits
  and country prefix at least 3 digits - total 12 characters).
* used [ExpressPCB - MiniBoard Standard][ExpressPCB - MiniBoard Standard]
* shipping price to Czech Republic is prohibitive (around `150 USD` => `3 400,- CZK` board + UPS
  shipping and add another `1 100,- CZK`
  for 21% VAT and `300,- CZK` Clearance fee (not toll fee) => total
  price around `4500,- CZK` => around `200 USD`). 

  NOTE: There is no toll paid (for packages under `150 EUR` only VAT is paid) which is this case, but
  the package must be proceed through clearance anyway).

## Ordering Amphenol cables and connectors

All parts were ordered from [tme.eu]:

* 2x5 pin - suitable for [KeeYees USB Logic Analyzer][KeeYees USB Logic Analyzer mit 12er 6 Farben Prüf Test Clips Set]:
  * cable 15cm length: [AMPHENOL FC10150-0][AMPHENOL FC10150-0]
  * connector for through-hole PCB: [T821110A1S100CEU][T821110A1S100CEU]
* 2x8 pin - suitable for [LC CH341 USB adapter][DollaTek CH341A USB zu UART/IIC/SPI/TTL/ISP Adapter EPP/MEM Parallelwandler]:
  * cable 15cm length: [AMPHENOL FC16150-S][AMPHENOL FC16150-S]
  * connector for through-hole PCB: [AMPHENOL T821116A1S100CEU][AMPHENOL T821116A1S100CEU]
* 2x20 pin - planned use for dumb [LCD3906][LCD3906] display (used in project [ispMach LCD][ispMach LCD])
  * cable 15cm length: [AMPHENOL FC40150-S][AMPHENOL FC40150-S]
  * connector for through-hole PCB: [AMPHENOL T821140A1S100CEU][AMPHENOL T821140A1S100CEU]

[AMPHENOL T821140A1S100CEU]: https://www.tme.eu/en/details/t821-1-40-s1/idc-connectors/amphenol/t821140a1s100ceu/
[AMPHENOL FC40150-S]: https://www.tme.eu/en/details/fc40150-s/ribbon-cables-with-idc-connectors/amphenol/
[ExpressPCB - MiniBoard Standard]:  https://www.expresspcb.com/miniboard-standard/
[ispMach LCD]: https://github.com/hpaluch/ispMach-LCD
[LCD3906]: http://richardstary.wz.cz/fel/10/scs/sem/LCD3902.pdf
[AMPHENOL T821116A1S100CEU]: https://www.tme.eu/en/details/t821-1-16-s1/idc-connectors/amphenol/t821116a1s100ceu/
[AMPHENOL FC16150-S]: https://www.tme.eu/en/details/fc16150-s/ribbon-cables-with-idc-connectors/amphenol/
[DollaTek CH341A USB zu UART/IIC/SPI/TTL/ISP Adapter EPP/MEM Parallelwandler]:https://www.amazon.de/gp/product/B07DJZDRKG/
[T821110A1S100CEU]: https://www.tme.eu/en/details/t821-1-10-s1/idc-connectors/amphenol/t821110a1s100ceu/
[AMPHENOL FC10150-0]: https://www.tme.eu/en/details/fc10150-0/ribbon-cables-with-idc-connectors/amphenol/
[KeeYees USB Logic Analyzer mit 12er 6 Farben Prüf Test Clips Set]: https://www.amazon.de/KeeYees-Logic-Analyzer-Farben-Arduino/dp/B07K6G55WG/
[tme.eu]: https://www.tme.eu/en/
[ExpressPCB]: https://www.expresspcb.com/expresspcb/
[Connecting LC CH341A USB Adapter to I2C Digital Temperature sensor LM75A]: https://github.com/hpaluch/i2c-cjmcu-75/tree/master/ch341-i2c-lm75a
