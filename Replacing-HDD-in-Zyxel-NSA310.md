I decided to replace factory default drive (500GB) with brand new 2TB SATA drive on my _Zyxel NSA310_.


# Replacing HDD

I was unable to find reliable guide in official docs. So here is my DIY version:
* unscrew bottom screw using suitable coin (1 CZK works for me) or screwdriver - as in photo below:
  
  [[files/nsa310-screw1.jpg|alt=NSA310 unscrew 1st level]]

* now unscrew 4 screws in corners - only these! as shown below:

  [[files/nsa310-screw2.jpg|alt=NSA310 unscrew 2nd level]]
  
* finally unscrew the last one (but not least!) which hold HDD itself:

  [[files/nsa310-screw3.jpg|alt=NSA310 unscrew 3rd level]]

* insert new HDD and screw all screws in reverse order
* boot your NSA310
* login to web admin interface
* go to _Storage_ -> _Volume_  and click on _Create SATA Volume_
* confirm volume creation on Wizard pages
* after a while that new volume should be ready for use



