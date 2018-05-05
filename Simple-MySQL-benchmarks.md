Here are preliminary results of very simple "benchmarks" on different hypervisors.

Host Hardware:
* CPU: AMD Athlon(tm) 64 X2 Dual Core Processor 3800+
* MB: MS-7250
* 6GB RAM
* 200GB SATA Maxtor disk

Guest Hardware:
* 1xCPU
* 1GB RAM
* 10GB virtual disk
* 1x Bridged Network

Guest Setup:
* installed fresh CentOS 7.4 from `CentOS-7-x86_64-Minimal-1708.iso`
* installed updates:
  ```bash
  yum update -y
  ```
* reboot:
  ```bash
  init 6
  ```
* installed appropriate guest tools:
  * oVirt (KVM/QEMU) - `yum install qemu-guest-agent`
  * XenServer `cd /mnt/cdrom/Linux;sh ./install.sh`
  * ESXi `yum install open-vm-tools`
* installed MariaDB with benchmarks:
  ```bash
  yum install mariadb-bench mariadb-server
  systemctl restart mariadb
  ```
* tested MySQL/MariaDB version: `MySQL 5.5.56 MariaDB`

Run following test MySQL (MariaDB) test:
```bash
cd /usr/share/sql-bench
time ./test-ATIS
```
Guest FS was default `xfs`. Barriers were later turned off using:
```bash
mount -o remount,nobarrier /
```
And `./test-ATIS` was run again.

Here are results:

|Hypervisor|Time to insert (9768) - barrier|Time to insert (9768) - nobarrier|Total time - barrier| Total time - nobarrier|
|----------|--------------------------------|----------------------------------|----------------------|-----------------------------|
|oVirt 4.2 (KVM/QEMU)|87|9|542|459|
|XenServer 7.4.0|12|11|482|478|
|ESXi 6.0u2|35|24|914|954|

> NOTE:
>
> Xen results are very similar with and without barrier - which is strange.
> However hypervisor reports that it is providing barrier:
>
> ```bash
> dmesg | grep -i barrier
     [    5.999542] blkfront: xvda: barrier: enabled; persistent grants: disabled; indirect descriptors: disabled;
> ```
>
> I have no explanation for this.
>
> Even more strange are results for ESXi - total time for nobarrier is larger then with barrier (which should
> not happen).

