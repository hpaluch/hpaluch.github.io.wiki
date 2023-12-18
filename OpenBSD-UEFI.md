# OpenBSD on UEFI

Here is my _early_ experience with OpenBSD on UEFI.

# Common notes

Only `.img` (raw disk for USB stick, etc.) supports both BIOS and UEFI. In my example I used:
- https://cdn.openbsd.org/pub/OpenBSD/7.4/amd64/install74.img

> NOTE: OpenBSD ISO images work in BIOS mode only. You may not use them for UEFI.

## Fixing insane screen resolution

OpenBSD wscons by default switches to maximum available resolution - which is totally insane.
Here is what resolution is used under Proxmox 8.1-3:

```
# from dmesg:
efifb0 at mainbus0: 2048x2048, 32bpp
```

To fix it to mode 2 (800x600) under Proxmox you can use:

a) when in boot (prompt `boot>` loader try:
   ```
   # command below will list available modes
   machine gop
   # command below will force mode 2 (800x600):
   machine gop 2
   boot
   ```

b) to make this change persistent, try:
   ```
   # after boot run as root:
   echo "machine gop 2" >> /etc/boot.conf
   ```


# Hyper-V Generation 2

Does not work in my case (BOOTX64 appears fine, but no console visible)

# Proxmox VE

You have to create two disks (used Virtio BLK)
1. target disk for installation (used 25GB)
2. installation disk (1GB)

Here is output of `qm config VM_ID`:

```yaml
agent: 1
bios: ovmf
boot: order=virtio0;virtio1
cores: 1
cpu: host
efidisk0: local-lvm:vm-101-disk-0,efitype=4m,size=4M
hotplug: 0
ide2: none,media=cdrom
memory: 2048
meta: creation-qemu=8.1.2,ctime=1702896927
name: obsd74-uefi
net0: virtio=BC:24:11:F0:EA:5D,bridge=vmbr0
numa: 0
ostype: l26
scsihw: virtio-scsi-single
smbios1: uuid=60c7a4f6-c2ec-46ed-98d2-e923d3231a49
sockets: 1
vga: qxl
virtio0: local-lvm:vm-101-disk-1,cache=unsafe,discard=on,iothread=1,size=25G
virtio1: local-lvm:vm-101-disk-2,discard=on,iothread=1,size=1G
vmgenid: 5fd0f0fd-412c-433b-98c0-1aed5b4fd885
```

Important settings:
- BIOS: Use `OVMF (UEFI)` (the only UEFI mode)
- Machine: Use `i440fx`, found that when using `Q35` the keyboard is not working and you will
  be NOT able to type characters!
- all disks are of type `Virtio BLK`

Before install you have to:
- note empty installation disk - in our case it is this line:
  ```yaml
  virtio1: local-lvm:vm-101-disk-2,discard=on,iothread=1,size=1G
  ```
- copy `install74.img` to that disk, for example (when it is on `lvm-thin`):
  ```shell
  # DOUBLE CHECK of=.... name !!!
  dd if=iso/install74.img bs=1024k of=/dev/pveiron/vm-101-disk-2 status=progress
  ```

# LibVirt virt-manager

Similar to Proxmox:
- Chipset: `i440FX`
- Firmware: `UEFI x86_64 /usr/share/qemu/ovmf-x86_64-ms-code.bin`
- when VM is booted for the first time, press ESC to enter SETUP and
  turn OFF Secure Boot (it is enabled by default which is problem)
  - I did not find knob in Virt-Manager to do that outside VM...



