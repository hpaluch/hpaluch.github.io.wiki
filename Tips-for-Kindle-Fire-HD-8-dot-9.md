# Tips for Kindle Fire HD 8.9"

I'm owner of this device since June 2013. And I'd like to share some tips with you.

## Thinking about buying Kindle Fire Tablet?

I bout _Kindle Fire HD 8.9"_ for very simple reason - it was most cheap Tablet with full
HD display resolution (1080p). Such resolution comes very handy when reading PDF files (they can't be reformatted so high resolution is absolute must).

However I later found several unexpected limitations:
* No _Chrome browser_ available (Kindle has Amazons's browser called _Silk_)
* No _Google Play_ store access - you can easily access Amazon App Store only which contains
  only little fraction of Android applications
* Missing many national keyboards (Czech in my case)

> NOTE: some of above problem can be workarounded (for example you can install some _Google Play_
> apps to your mobile phone with Android OS and transfer it to Kindle - but it is unexpected mess.

## Easy non-root shell in Kindle

To start exploring your Kindle device - I recommend _QPython - Python on Android_
available from: https://www.amazon.com/gp/product/B00AP36S4Y/ (I have installed version 1.3.3)

* Launch this _QPython_ app
* Once Python logo appears (on black background) - swipe it to left
* Than click on _Console_
* You should get Python Console.

How to turn Python Console to shell Console:
1. If your console text start with something like:
   ```shell
   ..../qpython.sh && exit
   ```
   Then you can use this simple command to get shell:
   ```python
   exit(1)
   ```
   > NOTE: exit( non_zero ) is required to skip evil `&& exit` command which 
   > would otherwise close our console
2. If above thing does not work, you can try to invoke shell directly from python langugage using:
   ```python
   import os
   os.system('sh')

Once any of these command work, you can try for example:
* getting ARM CPU info:
  ```
  cat /proc/cpuinfo
      Processor       : ARMv7 Processor rev 10 (v7l)
      processor       : 0
      BogoMIPS        : 2982.32
      ...
  ```
* Getting memory info:
  ```
  cat /proc/meminfo
      MemTotal:         786084 kB
      ...
  ```
  Ooops, you can see that this kindle has just 780MB of RAM installed

     



