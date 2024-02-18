# GNOME

GNOME 3+ is most psychopatic GUI ever seen.

Why? Because you have exactly ONE choice how to do things. Any different
opinion is strictly forbidden, humiliated and punished to all available extent.
You have to resort to 3rd party extensions or tweaks to use it.

However sometimes you have no other choice and use it.

# Common GNOME tweaks

Stop hiding scroll-bars:
- right-top click (on power icon etc..)
- click on "Settings"
- click on "Accessibility"
- expand "Seeing"
- uncheck "Overlay Scrollbars"

Reduce wasteful animations
- go to "Accessibility" and "Seeing" as described above
- check "Reduce Animations"

How to stop automount (I have several disks with lot of volumes, so it is really annoying):
- official RedHat instructions: https://access.redhat.com/solutions/20107
- here is version for current GNOME user:
  ```shell
  gsettings set org.gnome.desktop.media-handling automount false
  gsettings set org.gnome.desktop.media-handling automount-open false
  sudo systemctl restart gdm
  ```
# Fedora 39 GNOME tweaks

Always install at least these tools:
```shell
sudo dnf install gnome-tweaks dconf-editor gnome-applets
```

I always enable "multiload" indicator (included with `gnome-applets`) - that
shows CPU, disk and other loads:
- HMM Missing in Fedora???



Stop hiding Dash:
- Dash (application launch bar) is by default hidden - you have to click at top-left to reveal it
- to fix this nonsense you have to do this:
  ```shell
  sudo dnf install gnome-shell-extension-dash-to-dock
  # IMPORTANT: Now Log-out and Log-in - otherwise extension will not be visible!
  # And then:
  gnome-extensions list
  gnome-extensions enable dash-to-dock@micxgx.gmail.com
  ```


