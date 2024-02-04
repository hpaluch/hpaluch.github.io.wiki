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


# Resources

* https://voidlinux.org
