PVE Proxmox is Linux + KVM (or LXC) virtualization. It is freely
available from: https://www.proxmox.com/en/downloads

## Putty SSH ciphers error

If you get error SSH connection error like
`Couldn't agree a client-to-server cipher ...`
then you need  to upgrade your Putty client (had success with `putty-64bit-0.70-installer.msi` from https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html)


## List and download PVE LXC appliances

To use Linux containers (LXC based) you need to download appliance filesystem archive

Use this command to list LXC appliances:
```bash
pveam available
```
Use this command to download specific appliance:
```bash
pveam download local debian-9.0-standard_9.3-1_amd64.tar.gz
```
> NOTE:
>
> The `local` argument is your storage name. You can list available storages using command:
> ```bash
> pvesm status
> ```

You can then create new LXC "VM"

## Quick Download of ISO vm

To have new VM you typically need installation ISO. You can use either
web UI to upload ISO this way:
* logon to your Proxmox Web UI at `https://IP_ADDRESS:8006`
* expand/click on "Datacenter" -> "pve" -> "local"
* clock on "Upload" on right-pane to Upload your ISO

Or you can download ISO image directly to your proxmox storage:
* SSH to your Proxmox
* cd to ISO directory and download installation ISO image, for example:

```bash
/var/lib/vz/template/iso
wget http://ftp.linux.cz/pub/linux/debian-cd/9.4.0/amd64/iso-cd/debian-9.4.0-amd64-netinst.iso
```
> NOTE: If your download fail you can continue it (without need to download whole file again)
> using `-c` argument for example:
> ```bash
> wget -c http://ftp.linux.cz/pub/linux/debian-cd/9.4.0/amd64/iso-cd/debian-9.4.0-amd64-netinst.iso
> ```

Now you can create your first VM using this ISO.


