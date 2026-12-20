# Void Linux

Just recently discovered:
- https://docs.voidlinux.org/about/index.html

What is really nice:
- No systemd (runit)
- XFCE as default GUI
- offers also Musl (glibc alternative) - not yet tested

XFCE install is pretty fast - it basically unpacks tarball. However
there is still package manager (no need to build from source).

Tested:
- https://repo-default.voidlinux.org/live/current/void-live-x86_64-20230628-xfce.iso

Getting PDF manual:
- on installed system look at `/usr/share/doc/void/handbook.pdf`

Keeping system up-to-date:
```shell
# updating system
xbps-install -Su
# it will tell you to update xbps first:
xbps-install -u xbps
# now update other packages
xbps-install -Su
```

Search for packages:
```shell
# search for ALREADY INSTALLED package:
xbps-query -s bash
   [*] bash-5.2.21_1 GNU Bourne Again Shell
   [*] dash-0.5.12_2 POSIX-compliant Unix shell, much smaller than GNU bash
# search repositories for all (even not installed) packages
xbps-query -Rs tmux
   ...
   [-] tmux-3.3a_2               Terminal Multiplexer
```

Install selected package:
```shell
xbps-install -u tmux
```

What I install:
```shell
# CLI programs:
xbps-install -u tmux mc curl wget vim vim-colorschemes lynx pinfo
# When running as guest under KVM you should install Agent:
xbps-install -u qemu-ga
# Enable startup of QEMU Guest Agent:
ln -s /etc/sv/qemu-ga /etc/runit/runsvdir/default/qemu-ga
# GUI programs:
xbps-install -u xfce4-cpugraph-plugin xfce4-diskperf-plugin xfce4-netload-plugin
# To get accelerated graphics under KVM/spice/qxl:
xbps-install -u xf86-video-qxl
```

To play videos you can try:
```shell
xbps-install mpv celluloid vlc
```
Where `mpv` is CLI based player, `celluloid` is GUI frontend for `mpv` and `vlc` is another
popular player.

To play audio, try `xbps-install audacious audacious-plugins`

# Nouveau + NVidia GT218

Ensure that this is installed:
```shell
xbps-install mesa-nouveau-dri glu mesa-vaapi mesa-vdpau
```
However I was unable to get past:
```shell
 (+) Video --vid=1 (*) (h264 1280x720 30.000fps)
 (+) Audio --aid=1 (*) (aac 2ch 44100Hz)
libEGL warning: failed to get driver name for fd -1
libEGL warning: MESA-LOADER: failed to retrieve device information
libEGL warning: failed to get driver name for fd -1
```
Errors (with `mpv -vo=gpu VIDEO.mp4`)

In case of `vlc` I have to install firmware from Gentoo (missing `nouveau/nva8_fuc084`
firmware reported from kernel)

# Using LibVirt

When you will install libvirt with:
```shell
# run all commands as root:

xbps-install -u libvirt virt-manager
ln -s /etc/sv/libvirtd /etc/runit/runsvdir/default/libvirtd
ln -s /etc/sv/virtlogd /etc/runit/runsvdir/default/virtlogd
```

To be able to access global "libvirt system session" I added my user to `libvirt` group:
```shell
sudo usermod -aG libvirt `id -un`
```

And creating `~/.config/libvirt/libvirt.conf` with:
```ini
# see https://listman.redhat.com/archives/libvirt-users/2018-October/msg00067.html
uri_default = "qemu:///system"
```

> BEWARE: Void will not check for network collision! (it creates standard NAT network called `default`,
> but it will not check if there is collision and always use 192.168.122.0/24.
> I was hit by it because I used nested LibVirt - so Void VM was already on network 192.168.122.0/24 and
> suddenly found that nested VM is unable to access DNS or Internet at all.

# Support lvm-thin

I have installed Void on same disk as Proxmox VE that uses lvm-thin, but Void
does not preload required module causing initramfs init to fail and drop to
prompt (you can continue boot anyway by typing "exit" twice...)

To fix it, add to `/etc/dracut.conf`
```
force_drivers+=" dm-thin-pool "
```

And run `dracut -f` to regenerate initramfs

# Resources

* https://voidlinux.org
