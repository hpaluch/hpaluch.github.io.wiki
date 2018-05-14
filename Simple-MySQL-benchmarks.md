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

|Hypervisor|Time to insert (9768) - barrier|Time to insert (9768) - nobarrier|Total time - barrier| Total time - nobarrier|Notes|
|----------|--------------------------------|----------------------------------|----------------------|-----------------------------|-----|
|Proxmox VE 5.1-3 (`pve-qemu-kvm: 2.9.1-5`)|84|7|528|446|(no)barrier has large impact on inserts|
|oVirt 4.2 (KVM/QEMU)|87|9|542|459|Pending||
|XenServer 7.4.0|12|11|482|478|consistent results (total time varies only around 10 seconds in multiple runs)|
|ESXi 6.0u2|23|25|902|972|very variable results, CPU workload is 2 times (!) slower|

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

# Diagnostics under ESXi

Under ESXi 5.5 there is empty output from `perf top` command. Fortunately there is solution
at https://stackoverflow.com/a/35802635 - use `-e cpu-clock` for example:
```bash
perf top -e cpu-clock
```
Produces:
```
Samples: 41K of event 'cpu-clock', Event count (approx.): 10185093750
Overhead  Shared Object             Symbol
  11.82%  [kernel]                  [k] finish_task_switch
   2.50%  [vdso]                    [.] __vdso_clock_gettime
   2.22%  mysqld                    [.] MYSQLparse
   1.43%  libc-2.17.so              [.] __strcmp_sse2
   1.09%  libc-2.17.so              [.] __memcpy_sse2
   0.93%  [kernel]                  [k] _raw_spin_unlock_irqrestore
   0.87%  [kernel]                  [k] system_call_after_swapgs
   0.84%  libc-2.17.so              [.] __memset_x86_64
...
```

HZ config is following:
```
grep HZ /boot/config-`uname -r` | grep -v '#'
CONFIG_NO_HZ_COMMON=y
CONFIG_NO_HZ_FULL=y
CONFIG_NO_HZ=y
CONFIG_HZ_1000=y
CONFIG_HZ=1000
CONFIG_MACHZ_WDT=m
```

Using these commands:
```bash
perf record -e cpu-clock -ag
# Ctrl-C after few seconds
perf report
# looking for highest self-time
```

Here I get:
```
-   12.54%    12.54%  test-ATIS        [kernel.kallsyms]         [k] finish_task_switch                                  â
   - 7.99% 0                                                                                                             â
        0x4080200000001                                                                                                  â
        0x880cd0                                                                                                         â
        0xac07f0                                                                                                         â
        mysql_st_internal_execute                                                                                        â
        mysql_real_query                                                                                                 â
        0x26ca6                                                                                                          â
        0x257ac                                                                                                          â
        0x32b7c                                                                                                          â
        0x31d0a                                                                                                          â
        0x4db71                                                                                                          â
        0xe7fd                                                                                                           â
        system_call_fastpath                                                                                             â
        sys_read                                                                                                         â
        vfs_read                                                                                                         â
        do_sync_read                                                                                                     â
        sock_aio_read                                                                                                    â
        sock_aio_read.part.10                                                                                            â
        unix_stream_recvmsg                                                                                              â
        unix_stream_read_generic                                                                                         â
        schedule_timeout                                                                                                 â
        schedule                                                                                                         â
        __schedule                                                                                                       â
        finish_task_switch                                                                                               â
   - 0.69% 0x1                                                                                                           â
        0x4080200000001                                                                                                  â
        0x880cd0                                                                                                         â
        0xac07f0                                     
```
Ummm....

# Memory overcommit tests

Please see dedicated page [[Hypervisor Memory overcommit tests]]].

