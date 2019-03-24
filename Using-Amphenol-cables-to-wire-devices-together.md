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

## Ordering Amphenol cables and connectors

All parts were ordered from tme.eu:

TODO...




[ExpressPCB]: https://www.expresspcb.com/expresspcb/
[Connecting LC CH341A USB Adapter to I2C Digital Temperature sensor LM75A]: https://github.com/hpaluch/i2c-cjmcu-75/tree/master/ch341-i2c-lm75a
