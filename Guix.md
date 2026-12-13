# Guix

Guix is special package manager and also OS based on that package manager.
Unlike standard distributions every package has unique path based on its input,
so it is naturally possible to have many versions of same packages.

To use packages one has to create profile - which is basically folder with set
of links to active packages.

It has several advantages:
- coexistence of any number and any versions of packages - there is never path conflict - providing
  many (not all!) benefits of Containers **Without Containers**
- fully utilizing sharing files - shared libraries and even hard-linking duplicate files (because
  repository copy is always "read only"). Compare that with Ubuntu Snap that is unable to use
  shared libraries (Flatpack has partial support for "Runtimes").
- "hermetic" builds: all package dependencies must be declared to ensure that nothing is missing
- independent collections of packages ("profiles") - so you can have as many python versions as you
  want - not just single  (pointing on ArchLinux and/or Fedora - these are seriously affected by this
  limitation)
- real transactional updates - just symlink target changes when update or rollback is finished
- easy rollback to previous state (just symlink changes)
- concurrent work with package (not fully - you can search while installing, but not having
  concurrent `guix install ...` commands)

But there are also serious challenges:
- non-free firwmare disabled. That's *serious* problem - I'm unable to use even Intel Iris GPU
  with acceleration, because its firmware is closed-source. Even worse situation is on Raspberry
  Pi, where Guix system will left you with bare EFI Framebuffer - even resolution switching is problem.
- it is impossible to follow Linux filesystem standard that expects files in traditional locations
- packages that depend on specific absolute paths (runtime loaded shared libraries, or expecting
  data in hardcoded location) need tweaks and fixes
- this problem includes for example Icon path for Xfce launchers or for Audacious player (see
  below)

And controversy:
- there is no Firefox but rather IceCat browser (GNU Fork of Firefox). I have serious issues
  with installed plugin `Privacy Redirect` that intentionally redirects `youtube.com` to `inv.nadeko.net`.
  My opinion is that such redirects (even for sake of privacy) should never occur without clear user consent.

Homepage: https://guix.gnu.org/

It is similar to Nix (package manager) and NixOS (OS based on Nix packages and declarative
configuration). However Guix uses Lisp dialect (Guile as Scheme interpreter)

To better understand main 2 components of Guix using Nix glossary:

* Nix -  package manager -> Guix
* NixOS - operating system -> `Guix System` (formerly known as `GuixSD`), please
  see also: https://en.wikipedia.org/wiki/GNU_Guix_System

To understand how Guix packages works I strongly suggest following
Video: [YT:  Everyday Use of GNU Guix, Chris Marusich, SeaGL 2018 GNU archive unofficial 803 subscribers](https://www.youtube.com/watch?v=0berTO7d6gg)

# Package Manager example

Scenario: openSUSE LEAP 16 removed Audio player `audacious`. We
can install Guix package manager and install `audacious` as Guix
package without conflict with existing SUSE packages.

Here is example how to install just Guix package manager:

Host OS: `openSUSE LEAP 16.0`

Following: https://guix.gnu.org/manual/1.5.0/en/html_node/Binary-Installation.html
```shell
# as normal user
cd
sudo zypper in curl wget
curl -fLO https://guix.gnu.org/guix-install.sh
chmod +x guix-install.sh
sudo ./guix-install.sh
# answer lot of questions
guix pull
# ooops: In procedure getaddrinfo: Servname not supported for ai_socktype
```

Cause: SUSE's version of `/etc/services` contains rubbish placeholder (instead
of list of services).

Fix:
```shell
sudo zypper in netcfg # install /usr/etc/services
# make proper link replacing userless rubbish text placeholder
sudo ln -fs /usr/etc/services /etc/services
```

And run again:
```shell
guix pull
```
It should finish without error.

Now logout and login and verify that your PATH includes `~/.guix-profile/bin`:
```shell
$ echo "$PATH" | grep -o .guix-profile/bin

.guix-profile/bin
```

If yes you can now install and use Guix packages, for example:
```shell
# run as regular user that will run Audio player:
guix install audacious
# list installed packages:
guix package -I

  audacious       4.4.2   out     /gnu/store/fs0c5wnxz5958w8pn1girr4dph4d2ci0-audacious-4.4.2
```

Fix to see audacious application in Xfce:
```shell
# Application Lanucher
ln -s ~/.guix-profile/share/applications/audacious.desktop ~/.local/share/applications/
# Application Icon
mkdir -p ~/.local/share/icons/hicolor/scalable/apps
ln -s ~/.guix-profile/share/icons/hicolor/scalable/apps/audacious.svg ~/.local/share/icons/hicolor/scalable/apps/
```

WARNING! To get button icons for Audacious I resorted to:
```shell
guix install gnome-themes-extra
mkdir -p ~/.local/share/icons/hicolor/256x256/actions
cp /gnu/store/6c9pdg4hn4h26rcw69nxksy1b21qjj4m-gnome-themes-extra-3.28/share/icons/HighContrast/256x256/actions/* \
   ~/.local/share/icons/hicolor/256x256/actions
```

Now moment of truth - simply try running `audacious`  if it will work (requires GUI - X11).

One can solve similar LEAP 16 defect - missing 32-bit Wine (because SUSE totally removed
all 32-bit runtime). Fix with single command:
```shell
guix install wine
```

WARNING! If running `winecfg` command will throw error:

```shell
bash: /home/ansible/.guix-profile/bin/winecfg: cannot execute binary file: Exec format error
```

You need to install grub add-on that will enable kernel 32-bit ABI:

```shell
sudo zypper in grub2-compat-ia32
sudo reboot
# after reboot verify that following kernel boot parameter is active:
fgrep -o ia32_emulation=1 /proc/cmdline

  ia32_emulation=1
```

Any Wine command (including `winecfg`) should now run fine...

Replacing broken `virt-viewer`:
* both SUSE and RedHat removed SPICE protocol support from `virt-viewer`
  package (contains also `remote-viewer` that runs for `*.vv` launch
  file from Proxmox).
  So when you, for example, use `SPICE` link from Proxmox you will just
  get error `unsupported graphic type 'spice'`.

* Thanks to Guix solution is easy:
  ```shell
  sudo zypper remove virt-viewer # remove crippled version from SUSE
  guix install virt-viewer       # restore freedom - SPICE support
  ```

  Reference:
  * https://bugzilla.redhat.com/show_bug.cgi?id=1946939
  * and for SUSE (LEAP 16.0): https://lists.opensuse.org/archives/list/packaging@lists.opensuse.org/thread/NBFJDBKBFU4TDQPGPYLFYUQRDU4IRG4Y/ or

  ```shell
  $ rpm -q --changelog virt-viewer | head

  * Fri May 23 2025 carnold@suse.com
  - Disable spice for running on SLES16 (jsc#PED-12706)
    virt-viewer.spec
  ```


# Install notes

This applies only when installing `Guix System` (as operating system). Tested
`guix-system-install-1.5.0.x86_64-linux.iso`:

It hangs on NVidia GT218 (just black screen with blinking cursor - forever) - following PCI ID:
```
VGA compatible controller [0300]: NVIDIA Corporation GT218 [GeForce 210] [10de:0a65] (rev a2)
```
- I have to add `nouveau` to blacklist in GRUB menu to proceed.

# Updating system

> WARNING! You must always use shell profile for proper System command
> execution using one of:
> 1. `sudo -i` (-i) for login shell
> 2. when already root, run `source ~/.bash_profile`
> Otherwise it will result in nasty issues ("no parent commit" error, etc ...)

```shell
guix pull       # fetch all updates
source ~/.bash_profile # Important! Otherwise next command will see OLD content!
guix package -n -u # dry-run
# Tip: if there are reported some "packages to be build" you can exclude large
# ones form buing build on upgrade using:
  guix package --do-not-upgrade='(mullvadbrowser|.*-chromium)' -u

guix package -u # update packages
sudo -i guix system reconfigure /etc/config.scm # update system
sudo reboot
guix gc # remove obsolete packages, but see below
# optional - get more info on your system:
sudo -i guix system describe
sudo -i guix system list-generations
```

> WARNING! Commands below delete all previous generations (no rollback
> possible). See next paragraph for safer way how to delete only
> subset of generations.

```shell
# package cleanup: WARNING! Deletes all generations but latest
guix package --delete-generations # deletes just symlinks to generations
guix gc # really removes orphaned packages from store

# system cleanup:
sudo -i guix system list-generations # list all generations
sudo -i guix system list-generations 1..10 # filter list to 1 to 10
sudo -i guix system delete-generations 1..10  # delete only generations up to 10
# (without argument delete-generations will delete everything but last active)
guix gc # really removes orphaned packages from store

# same for pull
guix pull -l
guix pull -d # removes old generations!
guix gc
```

Note: to delete specific generations try:
```shell
$ guix package --list-generations

Generation 1    Apr 06 2026 12:48:48
  audacious     4.4.2   out     /gnu/store/y9fafk5msa4mbq9hqf3g38a8ly8qkzxb-audacious-4.4.2

Generation 2    Apr 06 2026 13:03:28
 + wine 10.0    out     /gnu/store/clax8pajhcs08735wva0mw9y1r5xxnac-wine-10.0

Generation 3    Apr 06 2026 13:06:41
 + keepass      2.57.1  out     /gnu/store/py6b1v1wvvh1gxv6axxz4mp9jc0cfli0-keepass-2.57.1

Generation 4    Apr 06 2026 13:55:42
 + adwaita-icon-theme   48.1    out     /gnu/store/24aiykiqlvk8njiqxd9wr5dq4pn4lyzv-adwaita-icon-theme-48.1
 + gnome-themes-extra   3.28    out     /gnu/store/6c9pdg4hn4h26rcw69nxksy1b21qjj4m-gnome-themes-extra-3.28

Generation 5    Apr 06 2026 13:55:53
 + adw-gtk3-theme       5.10    out     /gnu/store/gjh903p075rwj6r12nwm7pl9pwvisi5d-adw-gtk3-theme-5.10

Generation 6    Apr 06 2026 14:10:48

Generation 7    Apr 18 2026 12:53:27    (current)
 + gnome-themes-extra   3.28    out     /gnu/store/z0k8bl478sh7bk7kib7ydqc8c3c6ks8w-gnome-themes-extra-3.28
 + keepass              2.61    out     /gnu/store/qrbig2s73j08qb6y68ig5h3q3jsnlg2a-keepass-2.61
 + wine                 11.0    out     /gnu/store/igfi55f5rak4s47l8agr24cah4qd1hnf-wine-11.0
 + audacious            4.4.2   out     /gnu/store/mizy9ckcrhnav8k913py5rk0qnvm2hj6-audacious-4.4.2
 - gnome-themes-extra   3.28    out     /gnu/store/6c9pdg4hn4h26rcw69nxksy1b21qjj4m-gnome-themes-extra-3.28
 - keepass              2.57.1  out     /gnu/store/py6b1v1wvvh1gxv6axxz4mp9jc0cfli0-keepass-2.57.1
 - wine                 10.0    out     /gnu/store/clax8pajhcs08735wva0mw9y1r5xxnac-wine-10.0
 - audacious            4.4.2   out     /gnu/store/y9fafk5msa4mbq9hqf3g38a8ly8qkzxb-audacious-4.4.2

# keep 6 and 7
$ guix package --delete-generations=1..5

deleting /var/guix/profiles/per-user/hpaluch/guix-profile-1-link
deleting /var/guix/profiles/per-user/hpaluch/guix-profile-2-link
deleting /var/guix/profiles/per-user/hpaluch/guix-profile-3-link
deleting /var/guix/profiles/per-user/hpaluch/guix-profile-4-link
deleting /var/guix/profiles/per-user/hpaluch/guix-profile-5-link

$  guix package --list-generations

Generation 6    Apr 06 2026 14:10:48
  audacious             4.4.2   out     /gnu/store/y9fafk5msa4mbq9hqf3g38a8ly8qkzxb-audacious-4.4.2
  wine                  10.0    out     /gnu/store/clax8pajhcs08735wva0mw9y1r5xxnac-wine-10.0
  keepass               2.57.1  out     /gnu/store/py6b1v1wvvh1gxv6axxz4mp9jc0cfli0-keepass-2.57.1
  adwaita-icon-theme    48.1    out     /gnu/store/24aiykiqlvk8njiqxd9wr5dq4pn4lyzv-adwaita-icon-theme-48.1
  adw-gtk3-theme        5.10    out     /gnu/store/gjh903p075rwj6r12nwm7pl9pwvisi5d-adw-gtk3-theme-5.10
  gnome-themes-extra    3.28    out     /gnu/store/6c9pdg4hn4h26rcw69nxksy1b21qjj4m-gnome-themes-extra-3.28

Generation 7    Apr 18 2026 12:53:27    (current)
 + gnome-themes-extra   3.28    out     /gnu/store/z0k8bl478sh7bk7kib7ydqc8c3c6ks8w-gnome-themes-extra-3.28
 + keepass              2.61    out     /gnu/store/qrbig2s73j08qb6y68ig5h3q3jsnlg2a-keepass-2.61
 + wine                 11.0    out     /gnu/store/igfi55f5rak4s47l8agr24cah4qd1hnf-wine-11.0
 + audacious            4.4.2   out     /gnu/store/mizy9ckcrhnav8k913py5rk0qnvm2hj6-audacious-4.4.2
 - gnome-themes-extra   3.28    out     /gnu/store/6c9pdg4hn4h26rcw69nxksy1b21qjj4m-gnome-themes-extra-3.28
 - keepass              2.57.1  out     /gnu/store/py6b1v1wvvh1gxv6axxz4mp9jc0cfli0-keepass-2.57.1
 - wine                 10.0    out     /gnu/store/clax8pajhcs08735wva0mw9y1r5xxnac-wine-10.0
 - audacious            4.4.2   out     /gnu/store/y9fafk5msa4mbq9hqf3g38a8ly8qkzxb-audacious-4.4.2

# and finally release space
$ guix gc

note: currently hard linking saves    2.69 GiB
guix gc: freed 130 MiB
```

To list system-wide installed packages use trick with `describe`:
```shell
sudo -i guix system describe -I
```

# Setting up and running VM

Used example from https://stumbles.id.au/getting-started-with-guix-deploy.html

In my example you should first generate ssh keypair as `~/.ssh/id_rsa_guix`

```scheme:
;; Guix VM example. Modified version based on:
;; - Author: Ben Sturmfels
;; - Source: https://stumbles.id.au/getting-started-with-guix-deploy.html
;; Modification: enabled serial console
    (use-modules (gnu))
    (use-service-modules networking ssh)
    (use-package-modules bootloaders ssh)

    (operating-system
     (host-name "vm")
     (timezone "Etc/UTC")
     (bootloader (bootloader-configuration
                  (bootloader grub-bootloader)
                  (target "/dev/vda")
                  (terminal-outputs '(console))))
     (kernel-arguments (list "console=ttyS0,115200"))
     (file-systems (cons (file-system
                          (mount-point "/")
                          (device "/dev/vda1")
                          (type "ext4"))
                         %base-file-systems))
     (services
      (append (list (service dhcp-client-service-type)
                    (service openssh-service-type
                             (openssh-configuration
                              (openssh openssh-sans-x)
                              (permit-root-login #t)
                              (authorized-keys
                               ;; Authorise our SSH key.
                               `(("root" ,(local-file "../.ssh/id_rsa_guix.pub")))))))
              %base-services)))
```

Above SCM file ( with top-level `operating-system` ) can be used with one of:
1. `guix system image ...` - will build just disk image - outputs its name
2. `guix system vm ...` - will build both image and shell script to run vm - outputs its name

To build Image and VM script (script to run VM) you can use:
```shell
guix system vm --save-provenance --image-type=qcow2 --root=run-vm.sh --no-graphic gs-deploy.scm
```

Note: `--root` parameter will create symbolic link to command output:
- for `guix system image` output is Disk image (so using `--rooot=disk.qcow2` is sensible)
- for `guix system vm` output is QEMU Wrapper script (so using `--root=run-vm.sh` is reasonable)

You can run VM with symlink shell wrapper `./run-vm.sh`,
but we will enable SSH port forwarding (Host port 2222, target vm port 22):
```shell
./run-vm.sh -nic user,hostfwd=tcp::2222-:22
```

Now you can login using any of:

1. on console as `root` without password
2. or using command like `ssh -p 2222 -i ~/.ssh/id_rsa_guix root@127.0.0.1`

# Guix deploy example

Deploy expects SCM file in following format:
```
(list  (machine (operating-system %system) ... ) )
```
So there is no top-level `(operating-system ...)` but rather `(list ...)` of machines

TODO: ...

# Playing with REPL

Normally you shoud use `guix repl` so you will have available standard Guix modules
(not just Guile). See https://guix.gnu.org/manual/1.5.0/en/html_node/Using-Guix-Interactively.html
and https://www.futurile.net/2023/12/04/guile-repl-with-guix-package-repl-queries/, Example session:

Example: how to transform each string in list as "BEFORE X AFTER" - where "X" is string in list:
```shell
guix repl

scheme@(guix-user)> '("aaa" "bbb")

$1 = ("aaa" "bbb")

scheme@(guix-user)> (list "ccc" "ddd")
$2 = ("ccc" "ddd")

;; srfi-26 contains 'cut':
scheme@(guix-user) [1]> ,use (srfi srfi-26)
scheme@(guix-user) [1]> (map (cut string-append "BEFORE " <> " AFTER") $2)

$3 = ("BEFORE ccc AFTER" "BEFORE ddd AFTER")
```
I plan to use that to enumerate Xfce plugins (but we need to finally use `string->symbol` function)


```shell
guix repl

scheme@(guix-user)> ,use (gnu)
scheme@(guix-user)> ,binding
scheme@(guix-user)> ,module (gnu)
scheme@(gnu)> ,binding
try-use-modules         #<variable 7fbc97391f40 value: #<syntax-transformer try-use-modules>>
use-system-modules      #<variable 7fbcaccb0570 value: #<syntax-transformer use-system-modules>>
use-package-modules     #<variable 7fbcaccb0650 value: #<syntax-transformer use-package-modules>>
%public-modules         #<variable 7fbc991ccb80 value: ((gnu system) (gnu system mapped-devices) (gnu system file-systems) (gnu bootloader) (gnu bootloader grub) (gnu system keyboard) (gnu system pam) (gnu system shadow) (gnu system lin
...
```

Sooner or later you will be hit with weird error. Here is how you can use
REPL - interactive guile shell to find basic info:

TODO: outdated...
```
$ guile

;; must use absolute pathname to *.scm
scheme@(guile-user)> ,load "/home/ansible/os-deploy/gs-deploy.scm"

/home/ansible/os-deploy/gs-deploy.scm:12:26: warning: the 'target' field is deprecated, please use 'targets' instead

scheme@(guile-user)> ,pretty-print %base-file-systems
$2 = (#<<file-system> device: "none" mount-point: "/dev/pts" type: "devpts" flags: () options: "gid=996,mode=620" mount?: #t mount-may-fail?: #f ne>
      #<<file-system> device: "none" mount-point: "/sys/kernel/debug" type: "debugfs" flags: () options: #f mount?: #t mount-may-fail?: #f needed-f>
      #<<file-system> device: "tmpfs" mount-point: "/dev/shm" type: "tmpfs" flags: (no-suid no-dev) options: "size=50%" mount?: #t mount-may-fail?:>
      #<<file-system> device: "efivarfs" mount-point: "/sys/firmware/efi/efivars" type: "efivarfs" flags: () options: #f mount?: #t mount-may-fail?>
      #<<file-system> device: "/gnu/store" mount-point: "/gnu/store" type: "none" flags: (read-only bind-mount no-atime) options: #f mount?: #t mou)

Ctrl-D to exit guile
```

Note: it is common habit to prefix global variables with (%) - so
`%base-file-systems` should be global variable that we attempt to print.

To study:
* https://gist.github.com/kristianlm/089a6759a74dcd2e6f702847cf919ed2

# Guile scheme reference

It is hard to found, finally got something:
- https://www.gnu.org/software/mit-scheme/
- standard libraries: https://www.gnu.org/software/guile/manual/html_node/SRFI-Support.html

# My first Guix package

Create anywhere in your Home file `pil-git-scripts.scm` with contents:
```scheme
;; Guix package fo Pickering Git Scripts (pil-git-scripts) project from GitHub
;; Create and install package with: guix package --install-from-file=pil-git-scripts.scm
(use-modules (guix packages)
	     (guix download)
	     (guix gexp)
	     (guix git-download)
	     (guix build-system copy)
	     (guix licenses))
  (package
    (name "pil-git-scripts")
    (version "0.99.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
         (url "https://github.com/hpaluch-pil/pil-git-scripts.git")
         (commit "5f264ed4c5abd9ebfea59ed2f00cba3f0b58555e" )))
       (file-name (git-file-name name version))
       (sha256 (base32 "0k3baflv7mkf3gjsphbx8h3if5raifwnvqgdkx75zhzkk09lmia7"))
       ))
    (build-system copy-build-system)
    (arguments
     (list #:install-plan #~'(("scripts/push_branch.sh" "bin/push_branch.sh"))))
    (home-page "https://github.com/hpaluch-pil/pil-git-scripts")
    (synopsis "My Git scripts")
    (description "Set of Git scripts I found useful 2004.")
    ;; I use "MIT" license, but it is missing in guix/licenses.scm
    (license bsd-0))
```
- 1st hash (after commit) is simply git hash that I want to
  checkout: https://github.com/hpaluch-pil/pil-git-scripts/commit/5f264ed4c5abd9ebfea59ed2f00cba3f0b58555e
- 2nd hash (with `base32`) can be computed with:
  ```shell
  mkdir ~/src
  cd ~/src
  git clone https://github.com/hpaluch-pil/pil-git-scripts.git
  cd pil-git-scripts
  git branch -v # ensure that you use same commit as 5f264ed4...

    * master 5f264ed Added graph_log_simplified.sh to changelog

  guix hash -rx .

    0k3baflv7mkf3gjsphbx8h3if5raifwnvqgdkx75zhzkk09lmia7
  ```
- now build (and install!) this package with:
  ```shell
  guix package --install-from-file=pil-git-scripts.scm
  ```
- you can see all installed packages with:
  ```shell
  $ guix package -I

  ...
  pil-git-scripts 0.99.0          out     /gnu/store/i0qfk36zsyrz936bh3wizdx2n8g9b6h5-pil-git-scripts-0.99.0
  ```
- it will symlink following command (and even substitutes bash):
  ```
  ~/.guix-profile/bin/push_branch.sh
  ```

Note: there is some Guix discrepancy between:

1. directly installing package with `--install-from-file=` - because it must
   evaluate to `(package ...)`
2. with Channels - unfortunately in that case there must be `(define-public PACKAGE-NAME ...)`
   in package SCM file. (As trick in Cookbook you can call it on last line, but it is not common)

I plan to solve this by defining my own Channels repository.

Note: after `guix pull` package is gone - must be rebuild again (again Channels should solve that).

# VM and GUI

To enable clipboard intergration you need spice service - apply following diff to your `/etc/config.scm`:
```diff
--- orig/config.scm	2026-04-25 20:11:37.411836126 +0200
+++ config.scm	2026-04-25 20:16:09.554978524 +0200
@@ -10,7 +10,7 @@
 ;; Indicate which modules to import to access the variables
 ;; used in this configuration.
 (use-modules (gnu))
-(use-service-modules cups desktop networking ssh xorg)
+(use-service-modules cups desktop networking spice ssh xorg)
 
 (operating-system
   (locale "en_US.utf8")
@@ -36,6 +36,7 @@
                  ;; record as a second argument to 'service' below.
                  (service openssh-service-type)
                  (service cups-service-type)
+                 (service spice-vdagent-service-type)
                  (set-xorg-configuration
                   (xorg-configuration (keyboard-layout keyboard-layout))))
```
Next run `sudo guix system reconfigure /etc/config.scm` and reboot.

From Guix source: `guix/gnu/system/examples/vm-image.tmpl`

# GUI

I use Guix with XFCE. Here is list of important packages (for me):
* `audacious` (mp3 player)
* `keepass` (nice Windows version running on Mono .NET emulation)
* `mc`
* `vim`
Tricky situation: browser - no plain Firefox there, offered alternatives:
* `icecat` - I don't like link redirecting (caused by plugin `Privacy Redirect`), for example
  https://youtube.com will redirect you to `https://inv.nadeko.net` - I never asked for that!
  BTW: even Nadeko now requires JavaScript (that FSF considers evil) to avoid AI-scrappers - so
  what is benefit of that redirect?
* `mullvadbrowser` - I don't like that it uses its own DNS and VPN (how we can know
  what will happen to all our data there?)
* `nyxt` - browser written in SBCL (common lisp dialect), not yet tested (requires build)
* `midori` - ligth browser (I used it on RPi 1.B - only browser that was able to run on such
  underpowered machine)
* `dillo`  - not yet tested
* `ungoogled-chromium` - not yet tested (looks promising)

# Tips

Unsorted tips.

Customize `vimrc`:
- I wanted to add `set background=dark` to `vimrc`, but it was not easy, because
  once I did it, Vim ignored its `defaults.vim` skipping all standard settings
- with the help of https://unix.stackexchange.com/a/571514 I created following `~/.vimrc`:
  ```
  " see https://unix.stackexchange.com/a/571514
  unlet! skip_defaults_vim
  source $VIMRUNTIME/defaults.vim
  set background=dark
  ```
- that works fine (main addition is last line with `set background=dark`)

Listing installed services:
- from: https://unix.stackexchange.com/a/626469
  ```shell
  sudo herd status
  ```

To get runtime dependency graph - example for `tmux` package:
```shell
guix graph -t references tmux > tmux-ref.dot
dot -Tsvg tmux-ref.dot > tmux-ref.svg
```

Official Guix channel starts with 2020 year (even latest ISO!)
- if you look carefully, you will find that right after installation
  the initial commit is `9edb3f6` which shows:
  ```shell
  $ git show --pretty=reference 9edb3f6 | head -1

  9edb3f66fd8 (Merge branch 'master' into staging, 2020-05-26)
  ```
- when I grepped source I found this in `guix/channels.scm`:
  ```scheme
  (define %guix-channel-introduction
    ;; Introduction of the official 'guix channel.  The chosen commit is the
    ;; first one that introduces '.guix-authorizations' on the 'staging'
    ;; branch that was eventually merged in 'master'.  Any branch starting
    ;; before that commit cannot be merged or it will be rejected by 'guix pull'
    ;; & co.
    (make-channel-introduction
     "9edb3f66fd807b096b48283debdcddccfea34bad"     ;2020-05-26
     (openpgp-fingerprint                           ;mbakke
      "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA")))
  
  (define %default-channel-url
    ;; URL of the default 'guix' channel.
    "https://git.guix.gnu.org/guix.git")
  
  (define %default-guix-channel
    (channel
     (name 'guix)
     (branch "master")
     (url %default-channel-url)
     (introduction %guix-channel-introduction)))
  ```
- so if you are curious, why first `guix pull` is so slow (on old dual-core Opteron
  it takes 90 minutes). It is because it has to process data from 2020 to this year.

Missing option to skip packages without "substitutes" (binary packages = meaning that
package must be build from its source). There is opposite option (--no-substitutes),
but not what I want (skip updating packages that would build from sources). Related
discussion is on: https://lists.nongnu.org/archive/html/guix-devel/2019-08/msg00024.html

# Using non-open source firmware

As already stated - Guix does not allow using binary-only firmware - which is
nearly all consumer hardware including popular Raspberry Pi and even Intel
GPUs...

One example of refused request is on: https://issues.guix.gnu.org/35915

Possible workaround (not yet tested) is on: https://felsoci.sk/blog/installing-proprietary-firmware-on-guix.html

# Fatal errors

Various people (including me when using `nonguix` repo) are now experiencing
fatal doing enything related wth substitutes as shown on:

* https://guix.zulipchat.com/#narrow/channel/564622-general/topic/guix.20upgrade.20TIME-ERROR.20from.20substitute/near/644155038
* https://codeberg.org/guix/guix/issues/12864#issuecomment-28680835
* https://codeberg.org/guix/guix/pulls/12866#issuecomment-28696747


Error from: https://guix.zulipchat.com/#narrow/channel/564622-general/topic/guix.20upgrade.20TIME-ERROR.20from.20substitute/near/644155038
```
substitute: Backtrace:
substitute: In guix/ui.scm:
substitute:   2493:10 19 (run-guix-command _ . _)
substitute: In ice-9/boot-9.scm:
substitute:   1784:12 18 (with-exception-handler _ _ #:unwind? _ #:unwind-for-type _)
substitute:   1784:12 17 (with-exception-handler _ _ #:unwind? _ #:unwind-for-type _)
substitute: In guix/scripts/substitute.scm:
substitute:    320:26 16 (_)
substitute: In guix/substitutes.scm:
substitute:    433:27 15 (lookup-narinfos/diverse _ _ #<procedure 713c92c53c40 at guix/scripts/substitute.scm:277:8 (obj)> #:open-connection _ #:make-progress-reporter _)
substitute:    377:17 14 (lookup-narinfos "https://guix.bordeaux.inria.fr" ("/gnu/store/00hflfhfgd607zprn4d660x37za8kc96-ghc-witherable-0.5" "/gnu/store/00kv21z02zghpg3qr5zpcpzi7isk907n-semirings-0.7.tar.gz" "/gnu/store/00w24y8dvjlxqcswhjcd93lzq3ycnx1i-uvwasi-0.0.23-checkout" "/gnu/store/02bydpcsl6gy57lhrwg7kxx02cn6sxb2-ghc-strict-0.5.1" "/gnu/store/02zzdksc57hxvkhk6n7gappbfrcjwf9r-ghc-bifunctors-5.6.2" "/gnu/store/05q92sp0b5qm5g3i6gpzqds4is0kplc9-ghc-generically-0.1.1" "/gnu/store/06w7vigh0aa8g0zsw…" …) …)
substitute: In guix/combinators.scm:
substitute:     67:26 13 (fold2 #<procedure 713c92c53b20 at guix/substitutes.scm:377:23 (path cached missing)> _ _ _)
substitute: In guix/substitutes.scm:
substitute:     341:2 12 (_ "/gnu/store/02zzdksc57hxvkhk6n7gappbfrcjwf9r-ghc-bifunctors-5.6.2" () ("/gnu/store/02bydpcsl6gy57lhrwg7kxx02cn6sxb2-ghc-strict-0.5.1" "/gnu/store/00w24y8dvjlxqcswhjcd93lzq3ycnx1i-uvwasi-0.0.23-checkout" "/gnu/store/00kv21z02zghpg3qr5zpcpzi7isk907n-semirings-0.7.tar.gz" "/gnu/store/00hflfhfgd607zprn4d660x37za8kc96-ghc-witherable-0.5"))
substitute: In ice-9/boot-9.scm:
substitute:   1778:15 11 (with-exception-handler #<procedure 713c92c2d030 at ice-9/boot-9.scm:1882:7 (exn)> _ #:unwind? _ #:unwind-for-type _)
substitute: In ice-9/ports.scm:
substitute:    439:17 10 (call-with-input-file _ _ #:binary _ #:encoding _ #:guess-encoding _)
substitute: In guix/substitutes.scm:
substitute:    350:17  9 (_ _)
substitute: In srfi/srfi-19.scm:
substitute:     391:2  8 (time>? #<time type: time-monotonic nanosecond: 836685000 second: 1795785540> #<time type: time-utc nanosecond: 0 second: 1795531513>)
substitute:     170:6  7 (time-compare-check _ _ time>?)
substitute: In ice-9/boot-9.scm:
substitute:   1705:22  6 (raise-exception _ #:continuable? _)
substitute: In guix/ui.scm:
substitute:   1040:18  5 (_ _)
substitute: In ice-9/boot-9.scm:
substitute:   1705:22  4 (raise-exception _ #:continuable? _)
substitute:   1831:13  3 (_ #<&compound-exception components: (#<&error> #<&origin origin: time>?> #<&message message: "TIME-ERROR type ~A: ~S"> #<&irritants irritants: (incompatible-time-types (#<time type: time-monotonic nanosecond: 836685000 second: 1795785540> . #<time type: time-utc nanosecond: 0 second: 1795531513>))> #<&exception-with-kind-and-args kind: misc-error args: (time>? "TIME-ERROR type ~A: ~S" (incompatible-time-types (#<time type: time-monotonic nanosecond: 836685000 second: 1795785540…>)
substitute:   1705:22  2 (raise-exception _ #:continuable? _)
substitute: In guix/ui.scm:
substitute:   1040:18  1 (_ _)
substitute: In ice-9/boot-9.scm:
substitute:   1705:22  0 (raise-exception _ #:continuable? _)
substitute:
substitute: ice-9/boot-9.scm:1705:22: In procedure raise-exception:
substitute: In procedure time>?: TIME-ERROR type incompatible-time-types: (#<time type: time-monotonic nanosecond: 836685000 second: 1795785540> . #<time type: time-utc nanosecond: 0 second: 1795531513>)
guix upgrade: error: `/gnu/store/c37zr9dprxb7i6clqhbmj2ha48q1hagw-guix-command substitute' died unexpectedly
```

Possible workaround for broken Guix System:

- we need to get past commit: https://codeberg.org/guix/guix/commit/fd3fec4f38fcaf09b44d39bd8ff42611e7748b34
- posted on https://codeberg.org/guix/guix/pulls/12866#issuecomment-28703854
- use `--no-substitutes`:
  ```shell
  sudo -i guix pull --no-substitutes
  sudo -i guix system reconfigure --no-substitutes  /etc/config.scm
  sudo reboot
  ```

Another problem:
```
~$ sudo -i guix pull
Updating channel 'nonguix' from Git repository at 'https://gitlab.com/nonguix/nonguix'...
Updating channel 'guix' from Git repository at 'https://git.guix.gnu.org/guix.git'...
indexing objects  92% ▕███████████████████████████████████████████████████████████████████████████████████████▉       ▏guix pull: error: Git error: missing delta bases
```

Solution adapted from google for `root` user:
```shell
sudo -i bash
# must run directly as root to properly expand (~) and (*):
rm -rf ~/.cache/guix/checkouts*
guix pull
exit 
```

# Resources

* Scheme tutorial: https://files.spritely.institute/papers/scheme-primer.html
* [Ben Sturmfels: Getting started with Guix deploy](https://stumbles.id.au/getting-started-with-guix-deploy.html)
* [YT:  Everyday Use of GNU Guix, Chris Marusich, SeaGL 2018 GNU archive unofficial 803 subscribers](https://www.youtube.com/watch?v=0berTO7d6gg)
