# Fedora Notes

# Fedora 39 Server notes

WARNING! In my case Fedora installed useless grub manager called `sdubby`.
It is absolutely useless in BIOS mode - because it is hardcoded to to support EFI/systemd-boot only.
So I have to replace it with standard `grubby` using:

```shell
dnf install --allowerasing grubby
```

Hoping that it is bug (not ill intention):
>
> https://bugzilla.redhat.com/show_bug.cgi?id=2243872#c72
>
> > I thought with this bug resolved, grubby instead of sdubby will be installed by default.
> > But it's not true for all cases. Currently a clean install of Fedora-Server-dvd-x86_64-40-20240314.n.0
> > will install sdubby but Fedora-Server-dvd-x86_64-39-1.5 has grubby installed.
> > And I tried install Fedora 39, 40 and 41 on beaker machines, all cases have sdubby installed.


Then I could finally remove bloat arguments using commands:

```shell
dnf install --allowerasing grubby
grubby --update-kernel=ALL --remove-args=resume=UUID=YOUR_UUID_HERE
```

And add few optimizations:

```shell
# disable nagging disk resume (what's the use on Fedora *Server*???)
grubby --update-kernel=ALL --args=noresume
# disable mitigations to get back normal performance on Opteron G2
grubby --update-kernel=ALL --args=mitigations=off
# stop stupid renaming of network cards
grubby --update-kernel=ALL --args=net.ifnames=0
# if you don't need GUI:
grubby --update-kernel=ALL --args=nomodeset
```
WARNING! When using `net.ifnames=0` you should also rename files
and their content in `/etc/NetworkManager/system-connections` (!).
Only then you may reboot...

Set proper default editor:
```shell
dnf install --allowerasing vim-default-editor
```

# Translating LFS docbook

Trying to build HTML and pdf version of these docbooks:
- https://www.linuxfromscratch.org/lfs/download.html

Have to install these RPMs:
```shell
dnf install git-lfs java-17-openjdk-headless \
    make libxslt tidy docbook5-schemas \
    docbook5-style-xsl xml-common \
    docbook-dtds docbook-style-xsl docbook5-style-xsl 
```

Controversial:
- for PDF generation you can install fop just with `dnf install fop`
- but it will install lot of mad dependencise (including pipewire for sound support!)
- I rather downloaded tar.gz from https://xmlgraphics.apache.org/fop/download.html
  and unpacked it into /opt

Start is easy:
```shell
mkdir -p ~/projects
cd ~/projects
git clone https://git.linuxfromscratch.org/lfs.git lfs-git
cd lfs-git/
make book
# TODO: warning: 
# stylesheets/lfs-xsl/lfs-l10n.xml:2: warning: failed to load external entity "http://cdn.docbook.org/release/xsl-nons/current/common/l10n.dtd"
# l:i18n SYSTEM "http://cdn.docbook.org/release/xsl-nons/current/common/l10n.dtd"
# above is include in: docbook-style-xsl

# PDF version of LFS Book:
/opt/fop-2.9/fop/fop --help
PATH=/opt/fop-2.9/fop:$PATH make pdf
# look on: ~/public_html/lfs-book/LFS-BOOK.pdf

# Now trying BLFS:
cd ~/projects/
git clone https://git.linuxfromscratch.org/blfs.git blfs-git
cd blfs-git/
make html
# TODO: missing pdf target
```


# Fedora 39

Installed Fedora 39 in default GUI as VM under Proxmox in UEFI
mode (I use UEFI because one bare-metal machine uses UEFI).

> Speeding up Fedora 39 Workstation Installation under Proxmox VE + SPICE console:
>
> In my case Fedora 39 Workstation installation took forever (package installation was acceptable
> but following system configuration took more than 1 hour).
> 
> Why? Because in case of SPICE under Proxmox VE it will run as gnome-shell Wayland in software mode.
> Thus both `gnome-shell` and overloaded kernel DRI eat basically all CPU cycles causing saturated kernel
> (system) and user CPU.
>
> You can verify this by simply pressing Alt-F2 while installing Fedora Workstation - dialog
> "Run Command" Should appear - fill-in `gnome-terminal` and press ENTER. Then run `top` in terminal.
>
> In my case there was horrible scene - where `gnome-shell` + overloaded DRI kernel processes
> saturated VM to around 350% (load average around 3.5) - so for example `dracut` will take forever to finish
> creation of initrd. Poor `dracut` was unable to grab more than 3% of CPU (even when I tried to renice
> `gnome-shell` to provide space)....
>
> Workaround: press directly Ctrl-Alt-F3 (or use keyboard menu in SPICE console if needed) to witch
> back from GUI to normal console. Login prompt should appear. Enter username `liveuser` (no password needed).
> Now run `top` - and watch CPU usage - dracut should be finally able to finish in reasonable time...
>
> Once you see that there is no `dracut` and no `pigz` it should be safe to use Ctrl-Alt-F2 to switch back
> to `gnome-shell` GUI and finish installation by pressing Reboot button...

WARNING! Fedora 39 was extremely slow (both GUI and CLI and both as VM and bare metal).
For example just `dnf search ANYTHING` caused Python process to eat all CPU for several minutes (!).
I _think_ that these two things helped to restore normal performance.

1. Disable CPU mitigations using:
   ```shell
   grubby --update-kernel=ALL --args=mitigations=off
   ```
2. Remove ZRAM nonsense (you should have regular swap partition):
   ```shell
   sudo dnf remove zram-generator zram-generator-defaults
   ```
3. Finally reboot using `sudo reboot`
4. In my case it helped to restore acceptable performance of Fedora...

Optional: GRUB adjustemnt - I want to see boot messages:
```shell
sudo grubby --update-kernel=ALL --remove-args=rhgb
sudo grubby --update-kernel=ALL --remove-args=quiet
```


Important - disable OOMD - otherwise it will kill your Firefox or LibreOffice with
unsaved work:
```shell
sudo systemctl mask --now systemd-oomd
```

After reboot it was terribly slow
- `packagekitd` eating all CPU
- `gnome-software-center` eating all CPU
- `/usr/libexec/sssd/sssd_kcm` eating CPU - not all, but still considerable bloat

Tried:
```shell
# pin elfutils
sudo dnf install elfutils
sudo dnf remove abrt

dnf remove PackageKit gnome-software
# who needs logo on bootup that covers kernel messags?
dnf remove plymouth\*
```

In case of sssd it is risky, you have to:
```shell
dnf remove sssd-\*
reboot
# other stuff
sudo systemctl mask dnf-makecache.timer unbound-anchor.timer plocate-updatedb.timer raid-check.timer
```

On other side had to enable and start SSH server
```shell
systemctl enable --now sshd
```

Other bloat:
```shell
dnf remove bluez-obexd
# Swapping RAM to RAM...
dnf remove zram-generator zram-generator-defaults
# if you don't use wifi
dnf remove wpa_supplicant
dnf remove ModemManager fwupd-plugin-modem-manager
systemctl mask --now fwupd
```

Risky:
```shell
dnf remove sssd\*
# but rather reininstall:
# (binutils contains "strip" commands that removes debug and other data)
dnf install dracut-squash binutils
```
- WARNING - if you remove `sssd` you have to also comment-out all references to it
 under `/etc/pam.d/*` !

Enabling ZSTD for dracut:
- install ztsd:
  ```shell
  dnf install zstd
  ```
- create custom file `/etc/dracut.conf.d/custom.conf` with content:
  ```
  compress="zstd"
  ```
- WARNING! Even if I regenerate initramfs with `dracut -fv` the
  command below:
  ```shell
  $ file /boot/initramfs-`uname -r`.img
  
  /boot/initramfs-6.5.6-300.fc39.x86_64.img: ASCII cpio archive (SVR4 with no CRC)
  ```
- still shows CPIO archive (no compression)...

# GNOME tracks your location

Private:
- even if you disable Location services on GNOME "first run wizard" it will happily ignore you and still
  call location services (DNS query `location.services.mozilla.com`)
- see [[GNOME]] how to disable `geoclue` service.

But in case of Fedora - even after reboot GNOME is still contacting `fedoraproject.org` several times.
- Not sure if it is same as: https://discussion.fedoraproject.org/t/gnome-shells-outbound-connections-what-and-how-to-stop/73014/16

# Using sway

The only way to make F39 speed acceptable was to use rather Sway (simplest Wayland "compositor" = "X-Server" and Window Manager in one process).
And there is nice swaybar in `/usr/share/sway/config.d/90-bar.conf`
```
# Read `man 5 sway-bar` for more information about this section.
#
# Requires: waybar

bar {
    position top
    swaybar_command waybar
}
```

# SELinux - recovery

It may easily happen, for example when cloning Fedora with plain `cpio`, there there will be missing SELinux
contexts required for proper SELinux operation. Here is trick how to relabel otherwise unbootable filesystem
(enforce mode will quickly panic because missing critical permissions):

1. Boot kernel with `selinux=0` which completely disables SELinux. Now run `fixfiles ‐F onboot` (it will
   create file `/.autorelabel` telling boot scripts to relabel filesystem) and reboot
2. On reboot, boot kernel with `enforcing=0` parameter - this will enable SELinux in *permissive* mode - it is required
   to provide API to relabel filesystem (but we still may not use enforcing mode, because of missing permissions).
   The system may appear to hang, but it actually relabels whole filesystem - at the end it will automatically
   reboot.
3. Now just boot Fedora/SELinux normally - it should work again in fully enforcing mode.


