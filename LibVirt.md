# Common tips for LibVirt

## Connect to system

By default when you run any libvirt command it will use your private User connection (called "session"). So all
networks and disks and VMs will be available to you only (and data stored under `$HOME/.local`)

To use always shared global (called `system`) connection you have to:

1. Add yourself to `libvirt` group using:
   ```shell
   sudo /usr/sbin/usermod -G libvirt -a $USER
   ```
2. Create file `~/.config/libvirt/libvirt.conf` with following content:
   ```ini
   # see https://listman.redhat.com/archives/libvirt-users/2018-October/msg00067.html
   uri_default = "qemu:///system"
   ```

Remember that you should logout and login to ensure that you are member of group `libvirt`.
Then you can for example try listing networks or pools:
```shell
$ virsh net-list

 Name      State    Autostart   Persistent
--------------------------------------------
 default   active   yes         yes

$ virsh pool-list

 Name   State   Autostart
---------------------------
```

If there is no pool you can follow guide from [[Ubuntu MAAS KVM]].
Run as you (non-privileged user)
```shell
virsh pool-define-as default dir - - - - "/var/lib/libvirt/images"  
virsh pool-autostart default  
virsh pool-start default
virsh pool-list

   Name      State    Autostart
  -------------------------------
   default   active   yes

virsh pool-dumpxml default

   ...
```

