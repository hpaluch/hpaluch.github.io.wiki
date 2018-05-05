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

Here are results:
...