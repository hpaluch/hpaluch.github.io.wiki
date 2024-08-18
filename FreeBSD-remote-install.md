# Enable SSHd access on FreeBSD installer

I want to perform main FreeBSD installation remotely via SSH, because I need to copy
& paste lot of commands from https://wiki.freebsd.org/RootOnZFS/GPTZFSBoot (I
want to use ZFS on root, but I want to use only portion of disk - which Auto
install option does NOT support).

NOTE: You still need local console access to boot "Live system" from it - and
issue several commands listed below to enable SSHd.

So I wrote to USB stick (decompressed !) media:
- https://download.freebsd.org/releases/amd64/amd64/ISO-IMAGES/14.1/FreeBSD-14.1-RELEASE-amd64-memstick.img.xz

After boot select "Live CD".

But there is problem - whole `/` filesystem is readonly - including `/etc/ssh`. Thanks to USB stick
we can make it read-write :-) with:

```shell
mount -u -o rw /
```

WARNING! This will make persistent change to your USB stick image! - If you want
back your original image you should write .img to it again...

Now normally use `vi /etc/ssh/sshd_config` and set `PermitRootLogin yes`

To configure IP address via DHCP do this:
```shell
ifconfig # find your network interface
dhclient nfe0 # nfe0 is for MCP55 NVidia ethernet
```

Finally set root password and start sshd:
```shell
passwd
# we must use RC script to generate Host keys required to start sshd
echo sshd_enable=YES >> /etc/rc.conf
/etc/rc.d/sshd start
```

And now you can simply run `ssh root@FREEBSD_IP` on your Client
machine to get SSH access to your FreeBSD installation.

Note: to log everything I do on client machine:
```shell
script ~/bsd-install.log
ssh root@FREEBSD_IP
....
```

When you are ready to continue FreeBSD installation - run `bsdinstall`

In my case of ZFS on Root install I will now follow:
- https://wiki.freebsd.org/RootOnZFS/GPTZFSBoot

At the end just logout using `exit` and again issue `exit` (this time on your client machine - to exit
login session).

On local FreeBSD console issue command `reboot`.

--hp

