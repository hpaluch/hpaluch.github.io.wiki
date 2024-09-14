# Tuning ZFS on Proxmox

Here will be details on my tuning of ZFS on Proxmox VE.

ZFS has many tuning parameters, some have unfortunately insane defaults.

## Tuning: `zfs_arc_max`

ARC is the 1st level read cache - any read from disk will end-up in ARC cache.
Unfortunately ZFS system default is 50% of RAM (!). 

As stated on top of [[ZFS]] page, ARC cache is not accounted as kernel cache
but as "used kernel memory". It has significant impact on swapping - because
"real cache" can be dropped in moment so kernel happily uses big caches,
because it knows that in case of stress it can be quickly reused for memory
allocation. But ARC cache can't be dropped so easily so it stress kernel if it
is too big.

Fortunately new Proxmox installations set default ARC cache size to 10% of RAM.
When I have 8GB of RAM, Proxmox will offer default ARC size around 800MB.

However existing Proxmox installation will not touch this parameter even when
upgraded to higher versions. So I strongly recommend to evaluate this parameter
and update it eventually.

Here is an example how to change ARC max cache size to max 1GB:

1.  compute cache size in bytes - example is for 1GB:
   ```shell
   $ echo $(( 1 * 1024 * 1024 * 1024 ))

   1073741824
   ```
2. now create or update file `/etc/modprobe.d/zfs.conf` with:
   ```
   options zfs zfs_arc_max=1073741824
   ```
3. now you have to update initial ramdisk so change will be really applied on reboot:
   ```shell
   update-initramfs -u
   ```

Reboot system and verify that your change was applied. First look into runtime module parameters:

```shell
$ cat /sys/module/zfs/parameters/zfs_arc_max 

1073741824
```

Verify current ARC cache size with

```shell
$ arc_summary -s arc | sed '/Anonymous/,$d'

------------------------------------------------------------------------
ZFS Subsystem Report                            Sat Sep 14 09:03:35 2024
Linux 6.8.12-1-pve                                            2.2.4-pve1
Machine: pve-zfs (x86_64)                                     2.2.4-pve1

ARC status:                                                      HEALTHY
        Memory throttle count:                                         0

ARC size (current):                                    63.7 %  652.6 MiB
        Target size (adaptive):                       100.0 %    1.0 GiB
        Min size (hard limit):                         24.2 %  248.2 MiB
        Max size (high water):                            4:1    1.0 GiB
```

The `ARC size (current)` and `Max size` is most important.

Discussion:
- https://forum.proxmox.com/threads/proxmox-is-using-swap-with-lot-of-ram-available.41994/


## Tuning: `zvol_threads`

ZVOL is block device on top of ZFS filesystem. It is similar to loopback device on ext2/3/4 filesystems.
ZVOL is default used for VMs on Proxmox. Here is example how to list zvols:

```shell
$ zfs list -t volume

NAME                       USED  AVAIL  REFER  MOUNTPOINT
rpool/data/vm-100-disk-0  4.09G   159G  4.09G  -
rpool/data/vm-100-disk-1   134M   159G   134M  -
...
```
ZVOL creates virtual disk and partitions devices under `/dev/zd*`

Simple example how to find which `/dev/zd*` devices are opened by process:
```shell
$ lsof -Q /dev/zd*

COMMAND  PID USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
kvm     2051 root   32u   BLK 230,48      0t0  924 /dev/zd48
```

When you have write intensive workload you can see that there are up to 32
kernel processes competing for CPU:

```
[zvol_tq-0]
```

Please note that default `zvol_threads` parameter will not tell much:
```shell
$ cat /sys/module/zfs/parameters/zvol_threads 

0
```

We can count threads with simple grep:

```shell
$ ps ax | fgrep -c '[zvol_tq'

32
```

Now let's try to reduce them to 4 (I have 2 cores and I decided that using `cores * 2` could be reasonable
start):

```shell
$ echo 4 > /sys/module/zfs/parameters/zvol_threads 
-bash: /sys/module/zfs/parameters/zvol_threads: Permission denied
```

Err! So only way to try it is to update `/etc/modprobe.d/zfs.conf` to

```diff
 diff -u root/zfs.conf etc/modprobe.d/zfs.conf 
--- root/zfs.conf	2024-09-14 10:17:22.710041912 +0200
+++ etc/modprobe.d/zfs.conf	2024-09-14 10:36:46.870408525 +0200
@@ -1 +1 @@
-options zfs zfs_arc_max=1073741824
+options zfs zfs_arc_max=1073741824 zvol_threads=4
```

Remember to update initramfs before reboot with `update-initramfs -u` and then issue `reboot`.

After reboot let's check number of `zvol_tq` processes:
```shell
$ ps ax | fgrep -c '[zvol_tq'

5
```

Number is OK (there is also catched grep command - which can be verified when running fgrep without `-c`).

And try to start VM - now load average should be much better (not something like 20 but rather below 2).

Resources:
- https://forum.proxmox.com/threads/high-100-zvol-cpu-usage-when-doing-vm-import-from-backup.57221/



