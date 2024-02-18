# Fedora Notes

# Fedora 39

Installed Fedora 39 in default GUI as VM under Proxmox in UEFI
mode (I use UEFI because one bare-metal machine uses UEFI).

WARNING! Fedora 39 was extremely slow (both GUI and CLI and both as VM and bare metail).
For example just `dnf search ANYTHING` caused Python process to eat all CPU for several minutes (!).
I _think_ that these two things helped to restore normal peformance.

1. Disable CPU mitigations using:
   ```shell
   grubby --update-kernel=ALL --args=mitigations=off
   ```
2. Remove ZRAM nonsense (you should have regular swap partition):
   ```shell
   sudo dnf remove zram-generator zram-generator-defaults
   ```
3. Finally reboot using `sudo reboot`
4. In my case it helped to restore acceptable peformance of Fedora...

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

Enabling ZSTD for dracut:
- install ztsd:
  ```shell
  dnf install zstd
  ```
- create custom file `` with content:
  ```
  INITRD_COMPRESS=zstd
  ```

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

