# NixOS notes

# Nix package examples

Searching for packages 

- officially you should use dedicated website - https://search.nixos.org/packages -  for package search (which is ridiculous)
- but you can try this command (Warning! It allocates around 6GB for RAM!):

```shell
$ nix-env --query -a ncdu

...
lot of warnings...
...

ncdu-1.23.0
ncdu-2.13.0
```

To install it for specific user do this:
```shell
nix-env --install ncdu
ncdu # should work...
```

To see locally installed packages (for specific user):
```shell
$ nix-env --query

ncdu-2.13.0
```

# NixOS examples

After you change `/etc/nixos/configuration.nix` you should run as root:

```shell
# nixos-rebuild switch
```

List generations:
```shell
# nixos-rebuild list-generations 

Generation  Build-date           NixOS version            Kernel   Configuration Revision  Specialisation  Current
1           2026-12-26 21:17:23  26.11.3468.a70507a5bf7d  6.18.70  Unknown                 []              True
```

Upgrade:
```shell
nixos-rebuild --upgrade-all dry-run
nixos-rebuild --upgrade-all switch
nixos-rebuild list-generations 

  Generation  Build-date           NixOS version            Kernel   Configuration Revision  Specialisation  Current
  2           2026-12-26 21:37:27  26.11.3468.a70507a5bf7d  6.18.70  Unknown                 []              True
  1           2026-12-26 21:17:23  26.11.3468.a70507a5bf7d  6.18.70  Unknown                 []              False
```

BTRFS - adding compression to subvolumes for "/" and "/home":
- literally following wiki: https://nixos.wiki/wiki/Btrfs#Compression

```
# add to /etc/nixos/configuration.nix:

   fileSystems = {
      "/".options = [ "compress=zstd" ];
      "/home".options = [ "compress=zstd" ];
    };
```

And usual `nixos-rebuild switch`... - verify that `/etc/fstab` now contains
both `subvol...` and new `compress=zstd` (could be with `:3` suffix, which is
default compression level).

