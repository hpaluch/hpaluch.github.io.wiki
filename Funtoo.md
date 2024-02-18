# Funtoo

Funtoo is [[Gentoo]] alternative. I'm now discovering it. See homepage: https://www.funtoo.org/Welcome

One appealing feature is that Funtoo is supposed to be more "release" like than pure "rolling" Gentoo.
This should make it easier to manage. However last time there was no upgrade path:
 
> https://forums.funtoo.org/topic/5159-14-release-is-being-retired-in-2024/
>
> We are officially retiring 1.4-release in 2024, which means that if you have not yet done so,
> now is the time to upgrade to next-release. The official way to do this is to do a REINSTALL of Funtoo.
> You may be able to in-place upgrade from 1.4-release to next-release but THIS IS NOT OFFICIALLY SUPPORTED
> so if you can't get it to work, you can ask on Discord for help unofficially but if you can't work
> through the various quirks you WILL need to reinstall.
>
> Really, a reinstall should be done unless you have a very specific reason why you can't. 
> ...


However Funtoo is more opinionated than Gentoo. For example, if you disable Fonts support in Grub
the `ego boot update` will simply crash with Python stacktrace.

Following more or less:
- https://www.funtoo.org/InstallPrintable

What is different:
- Install CD - there is helper command `fchroot` that do all necessary steps to prepare and enter chroot.
- only OpenRC is supported (no S-word allowed :-)
- While Gentoo uses Profile + USE flags. Funtoo has more categories - arch, build, subarch, flavor
  and mixins. Please see https://www.funtoo.org/Install/Profiles for details.
- Funtoo uses binary Debian kernel as default
- `emerge-webrsync` is replaced with `ego sync`
- grub configuration is updated with ` ego boot update`

# Builserver

I always use build server (Debian12 host with Funtoo in chroot) to avoid building
same binaries again and again...

On Debian 12 host I install nginx and certbot and acquire Let's Encrypt https certificate.
Then I add to `/etc/nginx/sites-available/default`
```nginx
       location /funtoo/portage {
                alias /srv/funtoo/AZ-SRV/var/cache/portage;
        }
```
My Funtoo chroot is right under `/srv/funtoo/AZ-SRV`.


There is official docs regarding building and consuming binary packages:
- https://www.funtoo.org/How_to_set_up_a_binary_package_server 

Differences from Gentoo:
- Funtoo uses `/var/cache/portage/packages` instead of `/var/cache/binpkgs`

I'm currently testing this `/etc/portage/make.conf`:
```shell
CFLAGS="-mtune=generic -O2 -pipe"
CXXFLAGS="${CFLAGS}"
MAKEOPTS="-j4"
USE="mmx sse sse2"
LINGUAS="en en_US"
# for Server:
FEATURES="buildpkg userfetch"
EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --buildpkg-exclude 'acct-*/* virtual/*'"
# for Client
#FEATURES="buildpkg userfetch getbinpkg"
#EMERGE_DEFAULT_OPTS="${EMERGE_DEFAULT_OPTS} --usepkg-exclude 'acct-*/* virtual/*'"
#PORTAGE_BINHOST="https://FQDN_OF_BUILD_SERVER/funtoo/portage/packages"
```

# Fixing ncdu: Illegal instruction

When I build `ncdu` (tested `sys-fs/ncdu-2.3:0`) on Host with CPU that is incompatible with client I will get:

```shell
$ ncdu

Illegal instruction

$ sudo dmesg

traps: ncdu[1995] trap invalid opcode ip:23bd81 sp:7fff83e84e70 error:0 in ncdu[220000+5b000]
```

It is because `ncdu` is written in Zig language that ignores CFLAGS et al. and rather by default
optimizes code for current (= build server's) CPU - which is problem for me...

Try this workaround:
```shell
# run command below on build server:
ZIG_FLAGS="-Doptimize=ReleaseFast -Dcpu=x86_64" emerge -a ncdu
# after build run this command on client:
emerge -agk sys-fs/ncdu
# and run (-x does not enter volumes)
ncdu -x
# Wow! No longer "Illegal instruction"
```

Resources:
- https://zig.news/kristoff/how-to-release-your-zig-applications-2h90

# Metalog - dedicated firewall log

Metalog is only official logger. By default it logs everything to `/var/log/everything/current`.
I want to log firewall (nftables - basically same as in [[Gentoo-setup]]) to dedicated files but not
else. 

Firewall messages have this characteristics:
- comes from kernel
- contains literal string `[NFT]`

I added this to `/etc/metalog.conf`
```
# My rule - must be first
Kernel firewall :

    facility = "kern"
    regex    = "\[NFT\]"
    logdir   = "/var/log/firewall"
    break    = 1

# Original rules follow
Everything important :
...
```
# Dual-boot with NetBSD

I have following 2nd disk layout using MBR + BIOS scheme:
- `/dev/sdb1` - NetBSD disklabel
- `/dev/sdb2` - Funtoo Linux /boot
- `/dev/sdb3` - Funtoo Linux swap
- `/dev/sdb4` - Funtoo Linux /

Grub is installed into MBR `/dev/sdb` (and it also occupies few blocks before start of `/dev/sdb1`).

To add NetBSD to GRUB menu I appended to `/etc/boot.conf`:
```
"NetBSD" {
	type win7
	params  root=/dev/sdb1
}
```

And run `ego boot update`. Using `type win7` under hood uses "chainloader"
(grub simply loads specified sector from `/dev/sdb1` to RAM and jump to it
(chains) to continue booting OS from /dev/sdb1)

You can look into generated config at standard location `/boot/grub/grub.cfg`

What is weird that although there is in `/usr/share/ego/python/funtoo/boot/extensions/grub.py`:
```python
if mytype in ["win7", "win8"] or mytype == "win10" and self.uefiboot is False:
        boot_menu.lines.append("  chainloader " + mychainloader) if mychainloader else boot_menu.lines.append(
                "  chainloader +4"
        )
elif mytype in ["vista", "dos", "winxp", "haiku"]:
        boot_menu.lines.append("  chainloader " + mychainloader) if mychainloader else boot_menu.lines.append(
                "  chainloader +1"
        )
elif mytype in ["win10"]:
        boot_menu.lines.append("  chainloader " + mychainloader) if mychainloader else boot_menu.lines.append(
                "  chainloader /EFI/Microsoft/Boot/bootmgfw.efi"
        )
```
It works (I should rather choice OS with chainloader `+1` instead of `+4`) - it is mystery that it works.

# Example of changes

Here is my experiment - maintaining "srv" (aka "core") edition of Funtoo Linux and seeing, how much updates are there.

Doing
```shell
ego sync
# on server:
emerge -auDN @world
# on client append -gk to use binaries

# carefully study output:
emerge -ac
# on server only: (clean obsolete binaries):
eclean -dp packages
# review list and then run:
eclean -d packages
```

* 2024-02-03:
  - previous update (not tracked here)
* 2024-02-12:
  - 8 packages:
    ```
    [ebuild     U  ] sys-libs/ncurses-6.4_p20240210 [6.4_p20240127]
    [ebuild     U  ] app-misc/ca-certificates-20240203 [20230311]
    [ebuild     U  ] app-editors/vim-core-9.1.0076 [9.1.0059]
    [ebuild     U  ] dev-vcs/git-2.43.1 [2.43.0]
    [ebuild     U  ] dev-lang/rust-bin-1.76.0 [1.75.0]
    [ebuild     U  ] virtual/rust-1.76.0 [1.75.0]
    [ebuild     U  ] dev-db/postgresql-16.2 [16.1]
    [ebuild     U  ] app-editors/vim-9.1.0076 [9.1.0059]
    ```
  - please note that only Rust binary takes 481MB installed...


# Bugs

Unable to emerge Ruby on Rails
```shell
emerge -an dev-ruby/rails

emerge: there are no ebuilds to satisfy ">=dev-ruby/sprockets-3.0.0:*[ruby_targets_ruby31(-)]".
(dependency required by "dev-ruby/sprockets-rails-3.2.2::ruby-kit[-test,ruby_targets_ruby31]" [ebuild])
(dependency required by "dev-ruby/rails-6.1.4::ruby-kit[ruby_targets_ruby31]" [ebuild])
(dependency required by "dev-ruby/rails" [argument])
```

Already happened in the past (but different versions):
- https://bugs.funtoo.org/browse/FL-8955


