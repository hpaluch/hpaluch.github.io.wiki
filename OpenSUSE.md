# openSUSE notes

# Fix NVidia GT218 (nouveau) support

When I installed Tumbleweed (Jun 26, 2024) with Plasma and Wayland - Wayland
was extremely slow (0.5fps - mouse pointer moved every 2 seconds!).

It turned out that following package was missing (Mesa is used for 3D acceleration):
```shell
zypper in Mesa-dri-nouveau
```
And reboot. Both X11 was faster and Wayland was fast enough to be usable...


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

