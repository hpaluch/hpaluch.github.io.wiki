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
  * TODO
* installed MariaDB with benchmarks:
  ```bash
  yum install mariadb-bench mariadb-server
  systemctl restart mariadb
  ```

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

|Hypervisor|Time to insert (9768) - barriers|Time to insert (9768) - nobarriers|Total time - barriers| Total time - nobarriers|
|----------|--------------------------------|----------------------------------|----------------------|-----------------------------|
|oVirt 4.2 (KVM/QEMU)|87|9|542|459|
