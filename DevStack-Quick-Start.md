# DevStack Quick start

> WARNING! Work in progress. Use Ubuntu 18 if you can to avoid troubles.
> Also GIT repositories at opendev.org are very slow and have very short connection timeouts.
> So I have trouble to execute DevStack installation at all...

> WARNING!
>
> I found that DevStack is simply not for me - it installs everything from source,
> which costs lot of download bandwidth and time.
>
> Also if the `stack.sh` script crashes (typically on network configuration) there
> is no short way to fix problem and to resume installation from that point.
> You just can run `stack.sh` which will again install everything from source,
> recreate and configure database - which is very time consuming...
>
> Thus I currently strongly recommend PackStack (also knowns as RDO) with CentOS 7
> (but NOT CentOS 8!)  - see [[PackStack Quick Start]] 

[DevStack][devstack-docs] is set of scripts that quickly installs
[OpenStack][openstack] in single VM - which is perfect for evaluation
and testing. [OpenStack][openstack] is open source cloud implementation (it
attempts to mimic AWS EC2 and other services where possible).


# Setup

At first look at available stable OpenStack releases
on [OpenStack Releases][openstack-rels] pages. In my case latest stable
release is called `Victoria`.

So we will try to follow [Victoria DevStack Guide][devstack-docs-victoria].
At first you should have VM running one of supported operating systems, to quote:

> Start with a clean and minimal install of a Linux system.
> DevStack attempts to support the two latest LTS releases of Ubuntu,
> the latest/current Fedora version, CentOS/RHEL 8 and OpenSUSE.
>
> If you do not have a preference, Ubuntu 18.04 (Bionic Beaver) is the most tested,
> and will probably go the smoothest.

To be sure that your OS is really supported you can look at line 224 of script `stack.sh`
for example:
- URL: https://github.com/openstack/devstack/blob/stable/victoria/stack.sh#L224
- says: `if [[ ! ${DISTRO} =~ (bionic|focal|f31|f32|opensuse-15.2|opensuse-tumbleweed|rhel8) ]]; then`

## Setup under Ubuntu18

After I failed installing devstack under CentOS 8 I decided to use Ubuntu18.04 which is recommended.

I downloaded and installed Ubuntu server from:
- http://ftp.linux.cz/pub/linux/ubuntu-releases/18.04/ubuntu-18.04.5-live-server-amd64.iso

I installed it  on ** bare metal dedicated server**:

* 1 x CPU AMD X2 (2 cores)
* 8GB RAM
* 480GB of disk space

WARNING! Do not use production server or your workstation for DevStack install!!!
It makes lot of substantinal changes to system!

Optional: I have created additionaly volume-group called
`stack-vg` - it will be used for block service `Cinder` (there will be
disk volumes attached to VM - like EBS on Amazon AWS).



If you have swap partition you can remove swap file (uuggh!):
```bash
sudo swapoff /swap.img
sudo rm /swap.img
sudo sed  -i.bak -e 's@^\(/swap.img\)@#\1@' /etc/fstab
```

Disable resume - why Ubuntu **server** uses Resume??? - from https://unix.stackexchange.com/a/583574:

```bash
echo 'RESUME=none' | sudo tee /etc/initramfs-tools/conf.d/resume
sudo update-initramfs -u
```

Disable OS prober for Grub:

```bash
sudo chmod a-x /etc/grub.d/30_os-prober
sudo update-grub2
```

I had removed some bloats:

```bash
# OPTIONAL: Disable/Remove some bloat from Ubuntu18
sudo apt-get remove --purge unattended-upgrades ureadahead irqbalance \
             bcache-tools open-iscsi open-vm-tools snapd \
             accountsservice ubuntu-release-upgrader-core apport \
             plymouth liblxc-common libx11-6

sudo apt-get autoremove --purge
sudo apt-mark hold snapd
sudo systemctl disable apt-daily.timer motd-news.timer apt-daily-upgrade.timer fstrim.timer
sudo systemctl mask apt-daily.timer motd-news.timer apt-daily-upgrade.timer fstrim.timer
```

Remove sluggish and noisy dynamic motd:

```bash
sed -i.bak -e 's/^\(session.*motd\.dynamic\)/#\1/' /etc/pam.d/login /etc/pam.d/sshd
```

Install updates - but DO NOT USE `dist-upgrade` - it would upgrade distribution
from `18.04` to `20.x` !!!
```bash
sudo apt-get update
sudo apt-get upgrade
```

WARNING! On your **client** machine (from which you connect using SSH)
comment out all `SendEnv` directives in `/etc/ssh/ssh_config` - 
otherwise very bad surprise may occur!


And then installed DevStack:

* at first install git (should be there):

  ```bash
  sudo apt-get install git
  ```
* clone Openstack project - I use GitHub mirror, because I have troubles using opendev.org GIT repo
  (slow download and often closed connection after GIT object transfer):

  ```bash
  mkdir ~/projects
  cd ~/projects
  git clone -b stable/victoria https://github.com/openstack/devstack.git
  cd devstack
  ```
* now create custom `local.conf` (in `~/projects/devstack` directory) with contents:

  ```ini
  [[local|localrc]]
  ADMIN_PASSWORD=secret321
  DATABASE_PASSWORD=secret321
  RABBIT_PASSWORD=secret321
  SERVICE_PASSWORD=secret321
  GIT_BASE=https://github.com
  GIT_DEPTH=1
  ```
  - I use `https://github.com` GIT mirror instead of `https://opendev.org` for all repositories.
  - The `GIT_DEPTH=1` clones GIT repo without history which is significantly faster.

* and finally run:

  ```bash
  ./stack.sh
  ```

TODO ...


## Setup under CentOS 8

Failed. Also please note that CentOS (as RHEL alternative) is gone:
- https://www.theregister.com/2020/12/09/centos_red_hat/

NOTE: You need to run these commands as non-privileged user that has right to run `sudo`
without password.

```bash
# keep system up-to-date
sudo  dnf makecache
sudo  dnf update
# install git so we can checkout DevStack
sudo  dnf install git-core
# these are required by DevStack/victoria but not installed
sudo dnf install systemd-devel gcc make wget

mkdir ~/projects
cd ~/projects
# NOTE: I use GitHub instead of devstack.org (I had troubles accesing it from slow Internet ISP)
# NOTE: I checkout branch "stable/victoria" - official docs use "master"
git clone -b stable/victoria https://github.com/openstack/devstack.git
cd devstack
```
Setup `local.conf` (in `~/projects/devstack` directory) with contents:
```ini
[[local|localrc]]
ADMIN_PASSWORD=secret
DATABASE_PASSWORD=$ADMIN_PASSWORD
RABBIT_PASSWORD=$ADMIN_PASSWORD
SERVICE_PASSWORD=$ADMIN_PASSWORD
```

Now it is best time to shutdown your VM create disk Snapshot and Power On such VM again.

Then start installation using:

```bash
cd ~/projects/devstack
./stack.sh
```

A bit unexpectly you will be asked for several passwords, for example:

```
################################################################################
ENTER A SERVICE_PASSWORD TO USE FOR THE SERVICE AUTHENTICATION.
################################################################################
This value will be written to /home/ansible/projects/devstack/.localrc.password file so you don't have to enter it 
again.  Use only alphanumeric characters.
If you leave this blank, a random default value will be used.
Enter a password now:
```
I always pressed ENTER to have generated random password

....

And try again;
```bash
./stack.sh
```

Go this error:
```
   <command-line>: error: missing binary operator before token "("
    systemd/_reader.c:41:5: note: in expansion of macro ‘LIBSYSTEMD_VERSION’
     #if LIBSYSTEMD_VERSION >= 229
         ^~~~~~~~~~~~~~~~~~
```
Possible explanation here: https://bugzilla.redhat.com/show_bug.cgi?id=1862714
It is caused by this define passed to gcc line:

```
-DLIBSYSTEMD_VERSION=239 (239-41.el8_3)
```
So we must replace `239 (239-41.el8_3)` (which is not valid `int` at all) with plain `239`
Apply this patch as workaround:

```diff
diff -u /usr/lib64/pkgconfig/libsystemd.pc{.orig,}
--- /usr/lib64/pkgconfig/libsystemd.pc.orig	2020-12-09 09:05:42.726000000 +0100
+++ /usr/lib64/pkgconfig/libsystemd.pc	2020-12-09 09:05:51.831000000 +0100
@@ -15,6 +15,6 @@
 Name: systemd
 Description: systemd Library
 URL: https://www.freedesktop.org/wiki/Software/systemd
-Version: 239 (239-41.el8_3)
+Version: 239
 Libs: -L${libdir} -lsystemd
 Cflags: -I${includedir}
```

And run `./stack.sh` again.

Now encountered this error:
- https://ask.openstack.org/en/question/128955/centos-8-stream-minimal-broute-incompatible-use-nft/


TBD...

## Poking around

To query configuration you need to do something like:

```bash
$ source ~/projects/devstack/openrc admin
$ openstack service list
$ openstack  subnet pool list
...
```


## Resources

* Very good guide (from archive.org)
  - https://web.archive.org/web/20190819054107/http://www.netlabsug.org/documentum/Openstack-Laboratory-Guide_v5.0.1-Pike-Release.pdf


[openstack-rels]: https://releases.openstack.org/
[openstack]: https://www.openstack.org/
[devstack-docs]: https://docs.openstack.org/devstack/latest/
[devstack-docs-victoria]: https://docs.openstack.org/devstack/victoria/

