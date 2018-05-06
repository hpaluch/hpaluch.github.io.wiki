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
* disable selinux (its sole purpose is to break things):
  ```bash
  # WARNING! "sed" breaks symbolik links with `-i.bak` option - we must edit link target...
  # see https://www.centos.org/forums/viewtopic.php?t=45982#p195392
  sed -i.bak -e 's/^SELINUX=.*/SELINUX=disabled/' /etc/selinux/config
  ```
* disable interfering services:
  ```bash
  systemctl stop crond.service
  systemctl disable crond.service
  systemctl stop tuned
  systemctl disable tuned
  systemctl stop postfix
  systemctl disable postfix
  ```
* reboot:
  ```bash
  init 6
  ```
* verify that selinux is really disabled:
  ```bash
  sestatus
    SELinux status:                 disabled
  ```
  

* installed appropriate guest tools:
  * oVirt (KVM/QEMU) - `yum install qemu-guest-agent`
  * XenServer `cd /mnt/cdrom/Linux;sh ./install.sh`
  * ESXi `yum install open-vm-tools`
* installed MariaDB with benchmarks:
  ```bash
  yum install mariadb-bench mariadb-server
  systemctl enable mariadb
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

> WARNING! These tests are skewed (disrupting services were not disabled before tests)

|Hypervisor|Time to insert (9768) - barrier|Time to insert (9768) - nobarrier|Total time - barrier| Total time - nobarrier|Notes|
|----------|--------------------------------|----------------------------------|----------------------|-----------------------------|-----|
|oVirt 4.2 (KVM/QEMU)|87|9|542|459|Pending|
|XenServer 7.4.0|12|11|482|478|consistent results (total time varies only around 10 seconds in multiple runs)|
|ESXi 6.0u2|23|25|902|972|very variable results|

> NOTE:
>
> Xen results are very similar with and without barrier - which is strange.
> However hypervisor reports that it is providing barrier:
>
> ```bash
> dmesg | grep -i barrier
>  ... blkfront: xvda: barrier: enabled; persistent grants: disabled; indirect descriptors: disabled;
> ```
>
> I have no explanation for this.
>
> Even more strange are results for ESXi - total time for nobarrier is larger then with barrier (which should
> not happen). Also in ESXi guest there were few messages like:
> ```
> ... perf: interrupt took too long (2623 > 2500), lowering kernel.per _event_max_sample_rate to 76000
> ```

# Notes
`esxtop` output looks ok:
```
 8:09:24am up 14 min, 451 worlds, 1 VMs, 1 vCPUs; CPU load average: 0.52, 0.52, 0.00
PCPU USED(%):  95  64 AVG:  79
PCPU UTIL(%): 100 100 AVG: 100

      ID      GID NAME             NWLD   %USED    %RUN    %SYS   %WAIT %VMWAIT    %RDY   %IDLE  %OVRLP   %CSTP  %MLMTD  %SWPWT
   19937    19937 CentOS7.4           6   84.99   99.14    0.00  501.62    0.00    4.51    0.00    0.80    0.00    0.00    0.00
   25378    25378 esxtop.36058        1   63.55   99.04    0.00    0.00       -    0.26    0.00    0.31    0.00    0.00    0.00
       2        2 system            107    0.54    0.75    0.00 10622.20       -   26.70    0.00    0.10    0.00    0.00    0.00
...
```

# Memory overcommit tests

This is area where VMware ESXi really shines - because there is no
specific hard limit on available memory for VMs.

Test description:
* cloned (or _Export OVF Template_ and _Deploy OVF Template..._ in case of ESXi) above VMs with MariaDB benchmarks
* all VMs has allocated 1GB of RAM
* all VMs run command `while true; do ./test-ATIS;done` to keep memory active.

Notes:
* please see [XenServer-7.4](XenServer-7.4#importing-same-vm-multiple-times) how I imported one VM backup 5 times...

|Hypervisor|Number of running 1GB VMs|Notes|
|----------|-------------------------|-----|
|ESXi 6u2|10*||
|XenServer 7.4.0|4|You get `Not enough server memory is available to perform this operation`|
|oVirt 4.2|Pending||
|Proxmox VE 5.1|Pending||

<sup>*</sup>) ESXi has no hard limit on VMs memory vs. free physical memory. I did not run further VMs
because there was lack of CPU power (all `test-ATIS` scripts are CPU bound). However according to summary
bellow this was approaching usage of all physical RAM.

However the total number of running VMs strongly depends on workload - how much portion of guest memory is active. 
In real production environment the memory commit is usually smaller.

[[files/esxi-10-vms.png|alt=ESXi running 10GB VMs in 6GB of host RAM]]

This is reason why VMware is laughing on _Dynamic Memory_ feature of other hypervisors: https://blogs.vmware.com/virtualreality/2011/02/hypervisor-memory-management-done-right.html. Because what is _Dynamic Memory_ good for when you just can't run
VM because there are few missing megabytes of free physical memory - and you have no control how much memory hypervisor allocates there... As you can see this never happens in ESXi.

Here is XenServer search tab (probably best Overview in XenCenter GUI - BTW
it seems that Proxmox VE Web UI is heavily "inspiperd" by XenCenter :-)


[[files/xenserver-search-tab.png|alt=XenCenter VMs overview]]


# Resources

* https://kb.vmware.com/s/article/2011861
* https://blogs.vmware.com/virtualreality/2011/02/hypervisor-memory-management-done-right.html

