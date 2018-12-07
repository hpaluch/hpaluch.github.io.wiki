I decided to replace factory default drive (500GB) with brand new 2TB SATA drive on my _Zyxel NSA310_.


# Replacing HDD

I was unable to find reliable guide in official docs. So here is my DIY version:
* unscrew bottom screw using suitable coin (1 CZK works for me) or screwdriver - as in photo below:
  
  [[files/nsa310-screw1.jpg|alt=NSA310 unscrew 1st level]]

* now unscrew 4 screws in corners - only these! as shown below:

  [[files/nsa310-screw2.jpg|alt=NSA310 unscrew 2nd level]]
  
* now eject _carefully_ and _partially_ (!) the metal holder with disk.
  Be careful to NOT cut FAN wires - they allow to eject roughly 1/3 of the holder.
* finally unscrew the last one (but not least!) which hold HDD itself:

  [[files/nsa310-screw3.jpg|alt=NSA310 unscrew 3rd level]]

* insert new HDD and screw all screws in reverse order
* boot your NSA310
* login to web admin interface
* go to _Storage_ -> _Volume_  and click on _Create SATA Volume_
* confirm volume creation on Wizard pages
* after a while that new volume should be ready for use

# Copying data from old drive to new drive

* Attach your old drive to NSA310 via USB to SATA adapter.

  > WARNING! If your old drive has greater size then 1TB then the USB adapter may change
  > sector size from 512 to 4096 which screws everything! 
  > This was not problem in my case (there is no reason to do this translation on 512GB drive)

* Unfortunately NSA310 does not recognize filesystem (with exeption of SYS volume) on this old drive connected
  externaly  because it is mapped under software RAID.

* at first you need to enable root telnet access using trick
  from https://nweightman.wordpress.com/2014/04/25/nsa310-using-ssh/
  generally you need to replace your url after `/adv,` wich `/cgi-bin/remote_help-cgi?type=backdoor`
* then login via telnet on IP of your NSA310 - use `root` login and your administrator's password.
* now we need to activate software RAID partition on this external USB drive using (partially
  (from https://kb.zyxel.com/KB/searchArticle!gwsViewDetail.action?articleOid=013308&lang=EN):
  ```bash
  mdadm -A -f /dev/md1 /dev/sdb2
      mdadm: /dev/md1 has been started with 1 drive.
  ```
* and mount partition from this drive (rather read-only):
  ```bash
  mkdir /mnt/x
  mount -r /dev/md1 /mnt/x
  df -h /mnt/x
   Filesystem                Size      Used Available Use% Mounted on
   /dev/md1                458.0G    384.3G     73.7G  84% /mnt/x
  ```
* now we can copy all data - in this example from orig. `public` volume to target `public` volume:
  ```bash
  cd /mnt/x/public
  tar cf - ./ | tar xvpf - -C /i-data/xxxxxxxx/public/
  ```
* NOTE: replace `xxxxxxxx` with your volume id (probably sytem dependent)
* after copying everything you want you can release this USB drive using:
  ```bash
  cd /
  umount /mnt/x
  mdadm --stop /dev/md1
  ```
* and finally eject this USB drive from Admin web page



--hp
