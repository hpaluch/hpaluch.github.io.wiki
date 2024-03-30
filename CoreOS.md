# Fedora CoreOS

> Status: work in progress - not finished.

Similar to [[MicroOS]] - minimal distribution for containers.

However unlike SUSE, Fedora does not say that Firewall is useless (see https://forums.opensuse.org/t/no-firewall-in-aeon-microos/168791/5 or https://bugzilla.opensuse.org/show_bug.cgi?id=1213627).

Visisted:
- https://fedoraproject.org/coreos/download?stream=stable#arches

Trying under Proxmox:

```shell
curl -fLOJ https://builds.coreos.fedoraproject.org/prod/streams/stable/builds/39.20240309.3.0/x86_64/fedora-coreos-39.20240309.3.0-qemu.x86_64.qcow2.xz
xz -d fedora-coreos-39.20240309.3.0-qemu.x86_64.qcow2.xz
qemu-img info fedora-coreos-39.20240309.3.0-qemu.x86_64.qcow2 


image: fedora-coreos-39.20240309.3.0-qemu.x86_64.qcow2
file format: qcow2
virtual size: 10 GiB (10737418240 bytes)
disk size: 1.58 GiB
...
```
Important is `virtual size 10 GiB`

Now I created VM in Proxmox:
- OS:
  - DVD: Do not use any media
- System:
  - GPU: SPICE
  - Firmware: BIOS, Q35
  - enable Qemu Agent
- 1 CPU (I have only 2 cores on hose, otherwise you should use more cores)
  - `host` CPU passthrough
- Disks:
  - SCSI (Virtio SCSI single)
  - Storage `local` (needed for QCOW2)
  - Size: 10GB (to match image size)
  - Format: qcow2
  - Cache: `writeback (unsafe)`
  - Discard
- CPU
  - 1 core (I use Host cores - 1)
  - Type: `host`
- Memory: 4GB
- Network
  - VirtIO
  - disabled firewall

When empty VM is created we will
```shell
VMID=125 # replace with your VMID!
ls -lh /var/lib/vz/images/$VMID/vm-$VMID-disk-0.qcow2
cp fedora-coreos-39.20240309.3.0-qemu.x86_64.qcow2 /var/lib/vz/images/$VMID/vm-$VMID-disk-0.qcow2
qm rescan

VM 125 (scsi0): size of disk 'local:125/vm-125-disk-0.qcow2' updated from 32G to 10G
# you can see that I create 32GB image instead of 10GB, but dont' mind
```

Now before first boot we have to expand Fedora disk (it will resize FS automatically)
```shell
qm disk resize $VMID scsi0 30G
```

Now very important:
- create snapshot until it is too late!
- CoreOS allows configuration only on first boot - including setting up Users...
- If ignition fails for any resaon you have to start from begining - now
  you will find snapshot handy

```shell
# create snapshot called 'before-boot'
qm snapshot $VMID before-boot

  snapshotting 'drive-scsi0' (local:125/vm-125-disk-0.qcow2)

qm listsnapshot $VMID

  `-> before-boot                 2024-03-30 09:14:06     no-description
   `-> current                                            You are here!
```

But we are NOT done:
- there is no SSH account available until you provide credentials using so called Ignition
- https://docs.fedoraproject.org/en-US/fedora-coreos/producing-ign/
- https://coreos.github.io/ignition/examples/#add-users

And finally start VM:
```shell
qm start $VMID
```


