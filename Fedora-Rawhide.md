# Fedora Rawhide tips

Fedora Rawhide is bleeding edge version of Fedora (in scope similar
to openSUSE Tumbleweed).

- Docs are on: https://docs.fedoraproject.org/en-US/releases/rawhide/
- Latest ISO can be downloaded from https://dl.fedoraproject.org/pub/fedora/linux/development/rawhide/Workstation/x86_64/iso/

I tested: https://dl.fedoraproject.org/pub/fedora/linux/development/rawhide/Workstation/x86_64/iso/Fedora-Workstation-Live-x86_64-Rawhide-20250125.n.0.iso


# NVIDIA GT 218 tips

I have following card on old PC (output from`lspci`):
```
VGA compatible controller: NVIDIA Corporation GT218 [GeForce 210] (rev a2)
```

If you boot latest rawhide you will likely need this hack if Login screen will not appear:
- press Ctrl-Alt-F3 to get working text console
- login as `root` without password (there is also `liveinst` user but it has unknown password)
- append to your `/etc/environment`:

  ```shell
  MUTTER_DEBUG_USE_KMS_MODIFIERS=0
  ```

- restart GDM with `systemctl restart gdm`
- you may need to press Alt-F1 (you should see blinking text cursor) and
  then Alt-F2 (you should see blank screen and few seconds later Login screen)
- now you can try login as `Live User` (no password  required on GDM).

Screen corruption after Login:
- in my case there was completely screwed screen *after login* - just random garbage on top, nothing
  else visible
- it somehow caused by some settings of user `liveuser`

To fix it
- again press Ctrl-Alt-F3 to get working console:
- to workaround that I have to create new user (`aa`) in example:

  ```shell
  /usr/sbin/useradd -G wheel aa
  passwd aa
  ```

- now again press Alt-F1 and later Alt-F2 to get GDM login screen
- login as user `aa` with your password
- GNOME should work normally
- press Win+A to get Application search
- type `term` - show show "Terminal" application
- click on `Terminal` to run terminal
- inside terminal simply run `liveinst`
- you will be asked for your password to proceed
- now `liveinst` should normally proceed
- after installation but *before* reboot remember to copy your working environment:
  ```shell
  cp /etc/environment /sysimage/etc/
  # confirm overwrite
  ```
- now you can safely reboot

