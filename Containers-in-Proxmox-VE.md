# Containers in Proxmox VE

It should be easy but there are few quirks.

First you need to get suitable "Template" (tarball with container content) as describe on:
- https://pve.proxmox.com/wiki/Linux_Container

For example:

```shell
pveam update
pveam available --section system
pveam download debian-11-standard_11.3-1_amd64.tar.zst
pveam download local debian-11-standard_11.3-1_amd64.tar.zst
pveam list local
```
Next you have to enable content type `rootdir` so it will be offered
as storage. In my case I simply did this:
```shell
pvesm status
cat /etc/pve/storage.cfg 
# ensure that you do NOT remove any existing content type:
pvesm set local --content iso,vztmpl,backup,rootdir,images
cat /etc/pve/storage.cfg 
```

# Using dir storage "chroot"

Normally recent Proxmox allows you to use only Volumes (images
formatted with filesystem) from GUI, as pointed out on:
- https://forum.proxmox.com/threads/pct-create-size-0-on-gui.42217/

Creating subdir storage is possible from CLI only, for example:
```shell
pct create 402 /var/lib/vz/template/cache/debian-11-standard_11.3-1_amd64.tar.zst \
    --hostname deb11-ct --rootfs local:0 --password SecurePassword
```

You can verify that VM filesystem is real subdirectory using command like this:
```shell
ls -l /var/lib/vz/images/402/subvol-402-disk-0.subvol/
```
