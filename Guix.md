# Guix

Guix is special package manager and OS based on package manager.
Unlike standard distributions every package has unique path based on its contents,
so it is naturally possible to have many versions of same packages.

To use packages one has to create profile - which is basically folder with set of links
to active packages.

Homepage: https://guix.gnu.org/

It is similar to Nix (package manager) and NixOS (OS based on Nix packages and declarative
configuration). However Guix uses Lisp dialect (Guile as Scheme interpreter)

TODO: ...

# Install notes

It hangs on nvidia GT218 - I have to add `nouveau` to blacklist in GRUB menu to proceed.

# Updating system

```shell
guix pull       # fetch updates
guix package -u # update packages
sudo guix system reconfigure /etc/config.scm # update system
sudo reboot
guix gc # remove obsolete packages
# optional - get more info on your system:
guix system describe
guix system list-generations
```

# Setting up and running VM

Used example from https://stumbles.id.au/getting-started-with-guix-deploy.html

In my example you should first generate ssh keypair as `~/.ssh/id_rsa_guix`

```scheme
;; https://stumbles.id.au/getting-started-with-guix-deploy.html
;; with serial console enabled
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

To build image AND vm script (script to run VM) you can use:
```shell
guix system vm --save-provenance --image-type=qcow2 --root=run-vm.sh --no-graphic gs-deploy.scm
```

You can run symlink `run-vm.sh`, but we will enable SSH port forwarding (Host port 2222, target vm port 22):
```shell
./run-vm.sh -nic user,hostfwd=tcp::2222-:22
```

Now you can login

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

Sooner or later you will be hit with weird error. Here is how you can use
REPL - interactive guile shell to find basic info:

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

