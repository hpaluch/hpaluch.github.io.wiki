# Yubico YuibiKey

Recently I bought Yubico's `YubiKey 5 NFC` - "USB key" that can be used
for authentication.

I know nothing about it (there are SOO MANY shorctuts) so I decided to start
with: https://docs.fedoraproject.org/en-US/quick-docs/using-yubikeys/

Test OS: Fedora 43 Workstation (GNOME/Wayland) Beta in VM (ISO: `Fedora-Workstation-Live-43-20251004.n.0.x86_64.iso`)


# Local Login with U2F

I want to avoid Cloud of any kind so I will skip `pam_yubico` and
rather use `pam_u2f`, where U2F stands
for [Universal 2nd Factor](https://en.wikipedia.org/wiki/Universal_2nd_Factor).

I started with install (from docs):

```shell
# for PAM authentication
sudo dnf install pam-u2f pamu2fcfg
# for Key management: (not required for U2F, because it uses unique private key
# that never leaves YubiKey)
sudo dnf install yubikey-manager
```

Next I created `/etc/pam.d/u2f-required` with contents:


```
#%PAM-1.0
auth       required     pam_u2f.so
```

And also `/etc/pam.d/u2f-sufficient` with contents:
```
#%PAM-1.0
auth       sufficient     pam_u2f.so
```

Now insert your Yubikey to USB. If you are using VM like me you have
to do this in Virt-manager:
- select menu Virtual Machine -> Redirect USB device
- check on line with `Yubico.com Yubikey 4/5 OTP+U2F+CCID`
- invoke `lusb` inside guest, in my case there is:

```shell
$ lsusb | grep Yubi

Bus 001 Device 003: ID 1050:0407 Yubico.com Yubikey 4/5 OTP+U2F+CCID
```

To list detected YubiKey(s) (redacted SN):

```shell
$ sudo ykman list | sed 's/[0-9]*$/X/'

YubiKey 5 NFC (5.7.4) [OTP+FIDO+CCID] Serial: X
```

More detailed info (redacted SN):

```shell
$ sudo ykman info | sed '/Serial number:/s/[0-9]/X/g'

Device type: YubiKey 5 NFC
Serial number: XXXXXXXX
Firmware version: 5.7.4
Form factor: Keychain (USB-A)
Enabled USB interfaces: OTP, FIDO, CCID
NFC transport is enabled

Applications    USB     NFC    
Yubico OTP      Enabled Enabled
FIDO U2F        Enabled Enabled
FIDO2           Enabled Enabled
OATH            Enabled Enabled
PIV             Enabled Enabled
OpenPGP         Enabled Enabled
YubiHSM Auth    Enabled Enabled
```

Generating configuration for for PAM:
- do this as your target user that you want to authenticate
  with YubiKey
- run:
  ```shell
  mkdir -p ~/.config/Yubico
  pamu2fcfg > ~/.config/Yubico/u2f_keys
  # content is not sensitive, but it is better to tighten permissions
  chmod 600 ~/.config/Yubico/u2f_keys
  ```
- WARNING! Later command seems to freeze, but it is only because it want
  you to touch sensor on key (to verify that you knowingly want to
  authenticate)
- verify that sensor on your Yubico is flashing (green LED) and touch it
- this should make `pamu2cfg ...` command to finish.
- verify that your generated file is non-0 length with:

  ```shell
  $ ls -lo ~/.config/Yubico/u2f_keys

  -rw-r--r--. 1 X 196 Oct  7 16:27 /home/X/.config/Yubico/u2f_keys
  ```

As final thing we have to include our prepared PAM configuration to specific
service.

We will use `sufficient` which means that in case of failure user can
authenticate with another module (for example plain password).

I strongly suggest to backup your current `/etc/` with trivial but really handy:

```shell
sudo tar -cvzf /root/etc-`date '+%s'`.tar.gz -C / etc
```

I will start with local console login:
- make backup: `sudo cp -v /etc/pam.d/login{,.orig}`
- edit your `/etc/pam.d/login`
- insert `auth include u2f-sufficient` right BEFORE line: `auth       substack     system-auth`

How it works:
- switch to local console with Ctrl-Alt-F4 (try other Fx key if there is no login: prompt)
- login with your username (user that created `~/.config/Yubico/u2f_keys`
- once you press ENTER after specifying login name you should again see blinking
  green LED on you YubiKey. Touch sensor.
- right after touching sensor you should be logged in
- tip: if you login with user that has no valid file `~/.config/Yubico/u2f_keys` this authentication
  will fail, but PAM will allow to specify plain user's password (it will try next PAM module in chain)
  in such case thanks to `sufficient` keyword.

Using YubiKey with GDM (GNOME Login Manager):
- in my case I edited `/etc/pam.d/gdm-password`
- again, insert `auth include u2f-sufficient` right BEFORE line: `auth       substack     system-auth`
- and try login in GDM as your user - instead of asking for password you should see blank screen
  and your YubiKey should start blinking - touch sensor to login without password...

# Storing SSH private key on YubiKey


TODO: Study material
- https://docs.fedoraproject.org/en-US/quick-docs/using-yubikeys/#_using_the_yubikey_to_authenticate_against_openssh_servers
- or: https://docs.fedoraproject.org/en-US/quick-docs/using-yubikeys/#_alternative_for_keys_without_fido2_support
- https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html

