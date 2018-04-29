oVirt is virtualization backed by RedHat (some people say that it is Open Source vCenter, but be rather alert).

oVirt consists of:
* one `Engine` node that contains all management software and web portal and database
* `Nodes` - there are run virtual machines (VMs). Nodes are managed primarily using 
   daemons called [VDSM](https://www.ovirt.org/develop/developer-guide/vdsm/vdsm/).
  There are two VDSM daemons for security reasons:
  - `vdsmd.service` is main unprivileged VSDM
  - `supervdsmd.service` is running as root and is called by VDSM for privileged tasks (mounting filesystems etc.)
* Recommended: shared storage (NFS, iSCSI, FC...) for ISOs and VMs. Shared storage is the only
  options supported in clusters. But for single host you can still use _Local storage_ with
  some gotchas...

Local storage requirements:
* be sure to have at least 2 empty disk partitions formatted to supported filesystem - I used `ext4`
  - partition use as `ISO` type for installation isos
  - partition use as `Data` type for VM data (is it correct?)

My sample setup is:
* `ovirt-mng.example.com` - oVirt Engine. Run as VM in VirtualBox. Installed in top of CentOS 7.4,
  1x CPU, 1.8GB RAM (because of host PC constraints), 8GB swap, 60GB VirtualDisk (currently used ~6GB).
  Installed using guide on https://www.ovirt.org/documentation/quickstart/quickstart-guide/#install-ovirt-engine
* `ovirt-node1.example.com` - oVirt Node with local storage. Installed on bare metal AMD X2, 6GB RAM, 200GB SATA disk.
  Again CentOS 7.4 (with EPEL's `forcedeth` network driver - see [[Missing-NVidia-Network-driver]]). Prepared using guide
  on https://www.ovirt.org/documentation/install-guide/chap-Enterprise_Linux_Hosts/
  I used following partition layout - GPT:
  - `biosdev boot` 1MB (compatibility layer to allow old MBR based BIOS to boot from GPT disk)
  - /boot, ext4, 1GB
  - LVM, swap, 8GB
  - LVM, /, 50GB for node installation
  - LVM, /mnt/vms, 90GB for future VMS (on storage setup this partition must be un-mounted and removed from `/etc/fstab`)
  - LVM, /mnt/isos, 40GB for future ISO library (on storage setup this partition must be un-mounted and removed from `/etc/fstab`)

Setup outline:
* _oVirt Engine_ install:
  * installed CentOS 7.4 for _oVirt Engine_ in VirtualBox
  * added host entries to `/etc/hosts`, double checked hostnames, using `hostnamectl set-hostname` for fix
  * disabled setlinux in `/etc/sysconfig/selinux`
  * prepare for setup:
    ```bash
    yum update -y
    init 6 # rebooting new kernel
    yum install http://resources.ovirt.org/pub/yum-repo/ovirt-release42.rpm
    yum -y install ovirt-engine
  * recommended: Snapshot of VM, or even export - for easy rebuild
  * run `engine-setup` to create oVirt portal

* _oVirt Node_ install
  * installed CentOS 7.4 for _oVirt Engine_ on bare-metal Hardware
  * added host entries to `/etc/hosts`, double checked hostnames, using `hostnamectl set-hostname` for fix
  * disabled setlinux in `/etc/sysconfig/selinux`
  * preparing for host addition:
    ```bash
    yum update -y
    init 6 # rebooting new kernel
    yum install http://resources.ovirt.org/pub/yum-repo/ovirt-release42.rpm
    ```
* Adding my new Host `ovirt-node1.example.com` in _oVirt portal_
  * TIP: You can go to _Events_ menu in _oVirt portal_ to to see detailed progress of adding New Host
* Creating two basic storages (Warning! `Data` must be created first! It's the only option in beginning):
* Create Local *Data* storage on Host `ovirt-node1`:
  I did following preparation on `ovirt-node1`:
  ```bash
  df /mnt/vms # note mount point
     /dev/mapper/centos_ovirt--node1-mnt_vms
  chown vdsm:kvm /mnt/vms/
  umount /mnt/vms
  vi /etc/fstab # comment out line with `/mnt/vms`
  ```
  In _oVirt portal_ specify following on storage creation:
  - Storage type: `POSIX compliant FS`
  - Path: `/dev/mapper/centos_ovirt--node1-mnt_vms`
  - VFS Type: `ext4`
  - Name: `node1-vms`
  * Try OK - oh now it works!
  * Wait until your storage become _Active_
* Create Local *ISO* storage on Host `ovirt-node1` - similar setup:
  ```bash
  df /mnt/isos # note mount point
     /dev/mapper/centos_ovirt--node1-mnt_isos ...
  chown vdsm:kvm /mnt/isos/
  umount /mnt/isos
  vi /etc/fstab # comment out line with `/mnt/isos`
  In _oVirt portal_ specify following on storage creation:
  - Domain Function: `ISO` - do not forget this!!!
  - Storage type: `POSIX compliant FS`
  - Path: `/dev/mapper/centos_ovirt--node1-mnt_isos`
  - VFS Type: `ext4`
  - Name: `node1-isos`
  * Try OK - oh now it works!
  * Wait until your storage become _Active_

* Upload CentOS 7.4 install ISO to _Local ISO storage_ - because of bugs bellow use directly
  SCP to `/rhev/data-center/mnt/_dev_mapper_centos__ovirt--node1-mnt__isos/fcad81a3-e9fa-4730-903c-6b9be46ee31b/images/11111111-1111-1111-1111-111111111111/` on `ovirt-node1`.
  (Warning! you path may differ a bit)
* Create first VM with CentOS 7.4
* Installed `virt-viewer.exe` if using _oVirt portal_ from Windows - to have working SPICE connection.
Done.

# POSIX Compliant FS problems

I had only one oVirt Node (from CentOS 7.4 minimal with added repository - as pointed out on https://www.ovirt.org/documentation/install-guide/chap-Enterprise_Linux_Hosts/). But I was unable
to add local `POSIX Compliant FS` - random permission errors.

WARNING! The code bellow is hack - tested on `vdsm-python-4.20.23-1.el7.centos.noarch`

I just skipped mount device permission checks, because they seem to not work on links (and my USB storage
is using `/dev/mapper`) so I used this small patch:
```python
--- /usr/lib/python2.7/site-packages/vdsm/storage/fileSD.py.orig        2018-04-29 10:05:41.434137826 +0200
+++ /usr/lib/python2.7/site-packages/vdsm/storage/fileSD.py     2018-04-29 10:07:01.320707727 +0200
@@ -77,14 +77,14 @@
 def validateDirAccess(dirPath):
     try:
         getProcPool().fileUtils.validateAccess(dirPath)
-        supervdsm.getProxy().validateAccess(
-            constants.VDSM_USER,
-            (constants.VDSM_GROUP,), dirPath,
-            (os.R_OK | os.W_OK | os.X_OK))
-        supervdsm.getProxy().validateAccess(
-            constants.QEMU_PROCESS_USER,
-            (constants.DISKIMAGE_GROUP, constants.METADATA_GROUP), dirPath,
-            (os.R_OK | os.X_OK))
+        #supervdsm.getProxy().validateAccess(
+        #    constants.VDSM_USER,
+        #    (constants.VDSM_GROUP,), dirPath,
+        #    (os.R_OK | os.W_OK | os.X_OK))
+        #supervdsm.getProxy().validateAccess(
+        #    constants.QEMU_PROCESS_USER,
+        #    (constants.DISKIMAGE_GROUP, constants.METADATA_GROUP), dirPath,
+        #    (os.R_OK | os.X_OK))
     except OSError as e:
         if e.errno == errno.EACCES:
             raise se.StorageServerAccessPermissionError(dirPath)
```

After this change you must restart VSDM super (VSDM part running with elevated rights as root):
```bash
systemctl restart supervdsmd
```

I also "fixed" (make most relaxed) permissions to both disk device and mounted directory.
In my case I have:
```bash
ls -l /dev/mapper/ST340016_A_0016A2222222-0\:0p1
  lrwxrwxrwx 1 root root 7 Apr 29 10:09 /dev/mapper/ST340016_A_0016A2222222-0:0p1 -> ../dm-1
# chown taken from http://lists.ovirt.org/pipermail/users/2017-March/080671.html
chown vdsm:kvm /dev/dm-1
ls -l /dev/dm-1
  brw-rw---- 1 vdsm kvm 253, 1 Apr 29 10:09 /dev/dm-1
```

The partition was formatted with ext4 filesystem.

WARNING! You need to mount this partition somewhere and change permissions to root directory.
I used this (dangerous:-):
```bash
mount /dev/mapper/ST340016_A_0016A2222222-0\:0p2 /mnt/x
chmod a+rwx /mnt/x
umount /mnt/x
```
After this I was finally able to craete local storage in oVirt portal:
* click on _Storage_ -> _Domains_
* click on _New Domain_
* select/fill:
  - Domain Functions: select what you need (Data or ISO etc)
  - Type: POSIX Compliant FS
  - Path: `/dev/mapper/ST340016_A_0016A2222222-0:0p2`
  - VFS Type: `ext4`
  - Name: anything you want - but it is mandatory.

Ufff - that is...

# Creating VM in oVirt

You need at least two storages:
- ISO storage
- Data storage

You need to upload OS install ISO using these commands (from https://www.ovirt.org/documentation/quickstart/quickstart-guide/#uploading-iso-images) on *oVirt Engine*:
```bash
engine-iso-uploader  list
   Please provide the REST API password for the admin@internal oVirt Engine user (CTRL+D to abort):
   ISO Storage Domain Name   | ISO Domain Status
   rellay-isos               | ok

# download install ISO if you have none:
cd
wget http://ftp.linux.cz/pub/linux/centos/7.4.1708/isos/x86_64/CentOS-7-x86_64-Everything-1708.iso

engine-iso-uploader upload -i rellay-isos CentOS-7-x86_64-Minimal-1708.iso
   Please provide the REST API password for the admin@internal oVirt Engine user (CTRL+D to abort):
   Uploading, please wait...
   ERROR: mount.nfs: Failed to resolve server /dev/mapper/ST340016_A_0016A2222222-0: Name or service not known
   mount.nfs: Operation already in progress
```
*Uuufffff!!! It seems that they support only NFS for ISO storage*

According to https://bugzilla.redhat.com/show_bug.cgi?id=1065726 SSH should work:
```bash
engine-iso-uploader upload --ssh-user=root -i rellay-isos CentOS-7-x86_64-Minimal-1708.iso
   Please provide the REST API password for the admin@internal oVirt Engine user (CTRL+D to abort):
   Uploading, please wait...
   INFO: Start uploading CentOS-7-x86_64-Minimal-1708.iso
   ERROR: Unable to copy CentOS-7-x86_64-Minimal-1708.iso to ISO storage domain on rellay-isos.
   ERROR: Error message is "unable to test the available space on 0p2"
```
Hahaha...

If you add `-v` option you can clearly see that even SSH mode is completely confused and broken (it blidnly expects
that device name contains hostname before `:` like NFS):
```
DEBUG: /usr/bin/ssh -p 22  root@/dev/mapper/ST340016_A_0016A2222222-0 "/usr/bin/test -e 0p2/79db3e12-f2d5-4a7a-a597-b07aec166ef5/images/11111111-1111-1111-1111-111111111111/CentOS-7-x86_64-Minimal-1708.iso"
```
Hmmm...

But Wait! It just uploaded `CentOS-7-x86_64-Minimal-1708.iso` to (nearly) above 
`/rhev/data-center/mnt/_dev_mapper_ST340016__A__0016A2222222-0\:0p2/79db3e12-f2d5-4a7a-a597-b07aec166ef5/images/11111111-1111-1111-1111-111111111111/` directory using WinSCP to *oVirt Node*.

And then checked it out in oVirt portal:
* click on _Storage_ -> _Domain_
* click on your ISO domain (in my case _really-isos_
* click on _Images_
* Voilà! I can see my CentOS iso there.

Your ISO Domain should be already in state `Attached` (in my case). If not you 
can try https://www.ovirt.org/documentation/install-guide/appe-Attaching_the_Local_ISO_Domain_to_a_Data_Center/

Creating VM:
* it is quite intuitive with one exception:
  - ISO is selected/attached on "Boot Mode" tab (you may need to click on "Advanced" to see it).

Warning! By default it uses SPICE for console - you need therefore `virt-viewer` for Windows
(it will be associated with `*.vv` extension - downloaded when you click on `Console`

Warning! 64-bit virt-viewer crashes on my Win 10/64-bit, but 32-bit version `virt-viewer-x86-6.0.msi`
seems to work.



