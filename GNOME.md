# GNOME

GNOME 3+ is most psychopatic GUI ever seen.

Why? Because you have exactly ONE choice how to do things. Any different
opinion is strictly forbidden, humiliated and punished to all available extent.
You have to resort to 3rd party extensions or tweaks to use it.

However sometimes you have no other choice and use it.

# Common GNOME tweaks

Stop hiding scroll-bars:
1. CLI:
   ```shell
   gsettings set org.gnome.desktop.interface overlay-scrolling false
   ```
1. or in GUI
   - right-top click (on power icon etc..)
   - click on "Settings"
   - click on "Accessibility"
   - expand "Seeing"
   - uncheck "Overlay Scrollbars"

Reduce wasteful animations
1. CLI:
   ```shell
   gsettings set org.gnome.desktop.interface enable-animations false
   ```
2. or in GUI:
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

# Building Ubuntu System Load Indicator under Fedora 39

NOTE: Indicator is an application that will show something on Top Bar.

I really like Ubuntu `System Load Indicator` (it will chart various kinds of system load - on top bar).
So i decided to build it for Fedora.

Official Ubuntu page with downloads is here:
- https://launchpad.net/indicator-multiload/+download

Do this to build and install it:
```shell
mkdir src
cd src/
curl -fLO https://launchpad.net/indicator-multiload/stable/0.4/+download/indicator-multiload-0.4.tar.gz
tar xvf indicator-multiload-0.4.tar.gz
cd indicator-multiload-0.4/
#dnf grouplist
sudo dnf groupinstall "Development Tools"
# dependencies to build this Indciator
sudo dnf install libgnome-devel
#dnf provides intltool-update ...
sudo dnf install intltool libgtop2-devel glib-devel cairo-devel \
                 libappindicator-gtk3-devel
./configure
make
sudo make install
```

Because there is only one way how to do things in GNOME we need to first install and enable
AppIndicator Extension:
```shell
sudo dnf install gnome-shell-extension-appindicator
# from /usr/share/doc/gnome-shell-extension-appindicator/README.md
gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com
```

To quote above README.md
> This extension integrates Ubuntu AppIndicators and KStatusNotifierItems
> (KDE's blessed successor of the systray) into GNOME Shell. Including support for legacy tray icons.

Now simply click on Apps and click on `System Load Indicator` - it should magically
appear on right-top.

To enable more load charts simply right-click on CPU chart and select Preferences...
I prefer color scheme `XOSView` (it is name of very old X-Window program that did same thing).


# Enable bold font in GNOME Terminal

It was first deprecated and then removed. Because supreme GNOME God decided that it was wrong(!).
For details see:
- https://bugzilla.gnome.org/show_bug.cgi?id=762247
- https://gitlab.gnome.org/GNOME/gnome-terminal/-/issues/201
- https://gitlab.gnome.org/GNOME/vte/-/issues/323


