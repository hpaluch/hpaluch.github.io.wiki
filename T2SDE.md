# T2 SDE Linux

By chance - finding YT video about Wayland issues with VirGL [TESTED: Qemu VirGL - what could possibly go wrong? OpenSource Mesa 3D](https://www.youtube.com/watch?v=6VqsATmqgso)
I found T2 Linux.

Personally I see it as something between Arch (binary packages) and Gentoo
(build from source) and Buildroot (custom build system based on Bash). There
are some unique features (cross-building on other system etc...)

Homepage: https://t2sde.org/ - please read T2 description there.

Download:
- go to: https://dl.t2sde.org/binary/2025/
- in my case I downloaded:

  ```shell
  curl -fLO https://dl.t2sde.org/binary/2025/t2-25.1-x86-64-base-wayland-glibc-gcc-nocona.sha256
  curl -fLO https://dl.t2sde.org/binary/2025/t2-25.1-x86-64-base-wayland-glibc-gcc-nocona.iso
  sha256sum -c t2-25.1-x86-64-base-wayland-glibc-gcc-nocona.sha256 
  ```

Installation:
- please follow Author's Video [Installing T2 SDE Linux, 5 minutes](https://www.youtube.com/watch?v=dQee4IDoUow)

> [!WARNING!]
>
> I encountered error when installing GRUB - it looks for weird target
> `i368-ieee1275` while correct is `i386-pc`. To fix it I did:
> - press Ctrl-Alt-F2 to switch to free console
> - enter proper command to install grub: `chroot /mnt /usr/sbin/grub2-install --target i386-pc /dev/vda`
> - switch back with Alt-F1 to installation
> - more to `Continue` and press ENTER

NOTE: It will reboot using `kexec` (Kernel Exec) mechanism to installed system,
however `kexec` was never designed for that (`kexec` purpose is to on main
kernel crash just boot another "safe" kernel to dump crashed kernel and halt).
So I recommend to do full reboot later.

Example creating user `user`:
```shell
useradd -m -G wheel,kvm,video,audio -s /bin/bash user
passwd user
```

Building and installing additional packages
- NOTE: I use latest packages from source - for experienced users only!
- example (SVN URLs are from page https://t2sde.org/download/continue.html):
- please see also: https://t2sde.org/kb/8/

```shell
# I start as non-privileged user 'user'
mkdir -p ~/projects
cd ~/projects
svn co https://svn.exactcode.de/t2/trunk t2-trunk
cd t2-trunk/
su # enter root's password

# now run these commands as root:
./t2 config  # you can keep defaults and exit
./t2 find btop
./t2 install btop

# finally try to run 'btop' command...
```

If you selected 'Full install` you can also run sway (your user must be in group `video` to proceed).
Just type `sway`. Most important commands:
- Win+ENTER - runs terminal
- Win+NUMBER - switch (or create and switch) to workspace NUMBER
- Win+Arrows - focus to other Window in arrow direction
- Win+S Win+W Win+E - will switch differnet Windows layouts
- Win+Shift+E - Exit (must confirm Yellow mesage at the top to exit)

# Notes

Non-privileged user does not see processes of other users - so you have to run `top` or `btop` as root
to see all processes.

Editing run-levels: example for `acpid` service:
```shell
# run as root:
stone runlevel edit_srv acpid
```

