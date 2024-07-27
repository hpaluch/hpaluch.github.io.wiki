# openSUSE notes

# Fix NVidia GT218 (nouveau) support

When I installed Tumbleweed (Jun 26, 2024) with Plasma and Wayland - Wayland
was extremely slow (0.5fps - mouse pointer moved every 2 seconds!).

It turned out that following package was missing (Mesa is used for 3D acceleration):
```shell
zypper in Mesa-dri-nouveau
```
And reboot. Both X11 was faster and Wayland was fast enough to be usable...

# KDE Plasma issues

When using Tumbleweed 20240628 I encountered serious crash (Plasma + Wayland)
after addition of "Disk monitor" Widget to systray - when it started, whole
screen got corrupted followed by kernel freeze.

To fix it - I have to reset computer, login remotely via SSH and remove this part (you will likely 
to have replace number "27" with your sequence number:
```diff
--- ~/backups/plasma-org.kde.plasma.desktop-appletsrc	2024-06-30 14:42:27.361409257 +0200
+++ plasma-org.kde.plasma.desktop-appletsrc	2024-06-30 14:43:37.675844534 +0200
@@ -59,24 +59,6 @@
 highPrioritySensorIds=["cpu/cpu.*/usage"]
 totalSensors=["cpu/all/usage"]
 
-[Containments][2][Applets][27]
-immutability=1
-plugin=org.kde.plasma.systemmonitor.diskactivity
-
-[Containments][2][Applets][27][Configuration]
-CurrentPreset=org.kde.plasma.systemmonitor
-
-[Containments][2][Applets][27][Configuration][Appearance]
-chartFace=org.kde.ksysguard.linechart
-title=Hard Disk Activity
-
-[Containments][2][Applets][27][Configuration][SensorColors]
-disk/all/read=233,120,61
-disk/all/write=61,174,233
-
-[Containments][2][Applets][27][Configuration][Sensors]
-highPrioritySensorIds=["disk/all/write","disk/all/read"]
-
 [Containments][2][Applets][3]
 immutability=1
 plugin=org.kde.plasma.kickoff
@@ -118,7 +100,7 @@
 SystrayContainmentId=8
 
 [Containments][2][General]
-AppletOrder=3;4;5;6;7;19;20;24;26;27
+AppletOrder=3;4;5;6;7;19;20;24;26
 
 [Containments][8]
 activityId=
``

After above removal I was able to use KDE Plasma in Wayland mode again...

# Video codecs

To play video from YT (h264) in VLC (preinstalled) one has to switch codecs to free
Packman repository by following: https://en.opensuse.org/SDB:Installing_codecs_from_Packman_repositories

WARNING! You have to carefully follow above instructions to switch *codecs only*! There are many
stories that when one switches everything it often cuases trouble (for example Mesa breaking 3D rendering, etc...)

In my case I used these two commands:

```shell
zypper addrepo -cfp 90 'https://ftp.gwdg.de/pub/linux/misc/packman/suse/openSUSE_Tumbleweed/' packman
# accept packman key and then:
zypper install --allow-vendor-change --from packman \
  ffmpeg gstreamer-plugins-{good,bad,ugly,libav} libavcodec vlc-codecs
```

# Wicked


## Wicked - disable NIS

Wicked by default configures Sun NIS - on each perceived configuration change.
I'm not using NIS anywhere so I can disable it in:
```diff
diff -u etc/sysconfig/network/config{.orig,}
--- etc/sysconfig/network/config.orig   2024-07-24 19:35:00.190782422 +0200
+++ etc/sysconfig/network/config        2024-07-24 19:36:05.718029841 +0200
@@ -248,7 +248,7 @@
 # Defines the NIS merge policy as documented in netconfig(8) manual page.
 # Set to "" to disable NIS configuration.
 #
-NETCONFIG_NIS_POLICY="auto"
+NETCONFIG_NIS_POLICY=""
 
 ## Type:        string(yes,no,)
 ## Default:     "yes"
```

## Wicked - still reloading configuration

Thanks to installing `sysstat` package and running `pidstat -l 10` - I quickly
found that on IPv6 network Wicked reloads whole configuraiton on each RA (Router Announcement)
packget - which is waste of resources.


## Wicked - private IPv6

openSUSE (and Linux) in general prefer to spill your unique MAC address to
whole Internet (it is because permanent IPv6 address is required for Servers and some
other specific cases). But for typical (Workstation) use we should definitely switch to
temporary random IPv6 address (this address is even rotated in time).

To ensure that temporary IPv6 address is preferred we have to follow: https://en.opensuse.org/SDB:Native_IPv6#On_the_command_line

In my case I created file `/etc/sysconfig/network/ifsysctl-eth0` with contents:

```sysctl
# prefer random IPv6 address
# https://en.opensuse.org/SDB:Native_IPv6#On_the_command_line
net.ipv6.conf.eth0.use_tempaddr = 2
```

It is strongly recommended to use any of public IPv6 test websites to verify that temporary
address is really used (last 3 bytes should NOT match your MAC address, but be different).

# Network Manager

## Network Manager - private IPv6

Most Linux distributions use MAC based IPv6 address by default which is bad for privacy,
because MAC address is generally unique and there exists even Vendor database (network
card vendors get unique prefix for their MAC addresses).

If using NetworkManager we have to follow: https://wiki.archlinux.org/title/IPv6
to prefer private (temporary IPv6 address):
- I created file `/etc/NetworkManager/conf.d/60-ip6-privacy.conf` with contents:
  ```ini
  [connection]
  ipv6.ip6-privacy=2
  ```
- and reboot system
- after reboot visit, for example: https://test-ipv6.com/ (javascript required) and check
  that IPv6 address does not contains MAC address.

## Network Manager - avoid connection checks

Network manager polls openSUSE DNS servers (connect.opensuse.org) every few seconds just to show right
connection icon. To disable it create file `/etc/NetworkManager/conf.d/50-disable-connectivity-check.conf`
with contents:

```ini
[connectivity]
interval=0
```

And reboot.

