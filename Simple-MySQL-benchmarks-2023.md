# Simple MySQL benchmarks 2023

Here are preliminary results of very simple "benchmarks" on different
Hypervisors, run again (on different conditions) on 2023. Please
see [[Simple MySQL benchmarks]] for original and comprehensive tests.

Host Hardware:
* CPU: AMD Athlon(tm) 64 X2 Dual Core Processor 3800+
* MB: MS-7250
* 8GB RAM (~~was 6GB RAM~~)
* Kingston SA400 480GB SSD disk (was ~~200GB SATA Maxtor disk~~)
* AHCI ASMedia1164 SATA 3.0 PCIe controller (was ~~on-board MCP 55 SATA 2~~ controller)
  - with the exception of ESXi6 - where only MCP 55 SATA 2 is supported (see [[ESXi 6 AHCI]])

Guest Hardware:
* 1xCPU
* 1GB RAM
* 10GB virtual disk
* 1x Bridged Network (bridged on host, using PV network drivers where possible)

# Linux Guest Setup

Guest Setup:
* installed  Ubuntu 22.04 LTS (from live server) (was ~~fresh CentOS 7.4 from `CentOS-7-x86_64-Minimal-1708.iso`~~)
* system was debloated using [[Ubuntu-debloat]]
    

* installed appropriate guest tools:
  * KVM - `apt-get install qemu-guest-agent`
  * ESXi `apt-get install open-vm-tools`
* installed MariaDB with benchmarks:
  ```bash
  sudo apt-get install mariadb-server
  ```
* tested database package: `mariadb-server 10.6.12-0ubuntu0.22.04.1`




## How to install test-ATIS

According to http://www.tocker.ca/plan-to-remove-sql-bench-from-mysql-5-7.html

> In the MySQL team, we are planning to remove sql-bench from the MySQL 5.7 sources.

My Note:

> poor Oracle is fixing things by removing them - maybe inspired  by systemd - which
> "fixed" incorrect StandardOutput behaviour with syslog(2) by removing Syslog output entirely, see
> - https://github.com/systemd/systemd/pull/15812
> - https://github.com/systemd/systemd/issues/15807

To quickly install test-ATIS from sources, try:

```shell
mkdir -p ~/src
cd ~/src
curl -fLO https://downloads.mysql.com/archives/get/p/23/file/mysql-5.6.51.tar.gz
cd mysql-5.6.51/sql-bench/
mkdir -p ~/sql-bench
# have no clue why these files have bogus .sh suffix that is removed on install...
for i in bench-init.pl.sh server-cfg.sh test-ATIS.sh;do  cp $i ~/sql-bench/${i%%.sh};done
chmod +x ~/sql-bench/test-ATIS 
find Data/ATIS/ | cpio -pvdm ~/sql-bench/
```

Now you need to manually install several perl packages + mysql (or maria) server:

```shell
# for Ubuntu 22.04 LTS
sudo apt-get install libdbi-perl libdbd-mysql-perl mariadb-server
```

Example running test-ATIS under Ubuntu 22.04 LTS:

```shell
sudo mysql -e 'create database test'
cd ~/sql-bench/
sudo ./test-ATIS
```

WARNING! There are some reports on collision with reserved word `rank`, if your MySQL is too new!
According to:

> http://monty-says.blogspot.com/2018/04/congratulations-to-oracle-on-mysql-80.html

The problem affects:
- (now) Oracle MySQL 8+
- but MariaDB users are lucky:

  > MariaDB also has 'rank' as a keyword in 10.2 and 10.3 but one can still use it as an identifier.

I have verified that on Ubuntu 22.04 LTS and package `mariadb-server` version `10.6.12-0ubuntu0.22.04.1`
the `test-ATIS` works without problems.


## Windows Guest setup

Not yet reproduced - planning to use again Windows Server 2008R2 (last good version
without crippled Windows 8 UI).

Windows Server 2008R2 Notes:
- Trial version can be get here (not tested):
  - https://archive.org/download/wserver2008r2/7601.17514.101119-1850_x64fre_server_eval_en-us-GRMSXEVAL_EN_DVD.iso
- you need VMWare Tools Version 10 (mounted as additional DVD) to use system disk as `PV SCSI`
- Path on VMware tools CD: `X:\Program Files\VMware\VMware Tools\Drivers\pvscsi\Vista\amd64\`
- unfortunately this URL for Version 10 is no longer working:
  - `https://packages.vmware.com/tools/esx/latest/windows/VMware-tools-windows-10.3.10-12406962.iso`
- try archive (this version was not yet tested):
  -  https://web.archive.org/web/20181228141358if_/https://packages.vmware.com/tools/esx/latest/windows/VMware-tools-windows-10.3.5-10430147.iso
 
# Preliminary tests

These tests are preliminary and not yet complete.

| Hypervisor | Guest Kernel | Total time <sup>3</sup> | Notes |
| --- | --- | ---: | --- |
| ESXi 6.0.0 build-15517548 <sup>1</sup> | `5.15.0-91-generic` | 22s | MCP55 SATA 2.0 <sup>2<sup> |
| Xen 4.17 Debian12 | N/A PV | 32s |
| Xen 4.17 Debian12 | N/A PV-HVM | 51s |
| Proxmox VE 8.1? | N/A | 15s |

-----

<sup>1</sup>) output of `vmware -v`

<sup>2</sup>) ESXi 6 does not support my AHCI ASMedia1164 SATA 3 controller, so on-board MCP 55 Ultra is used.

<sup>3</sup>) As reported (last line from `./test-ATIS` output)

Although these tests are preliminary, they are already puzzling - why Xen is
performing so badly? And why PV-HVM (HVM with PV drivers for Disk and LAN) is
even 2 times slower than PV (maybe missing nested pages support on this old
CPU?) - but KVM and/or ESXi is fine with that...

I checked that it was not Disk IO issue
- under Linux host using `iostat -Nsxyz 1` or `pidstat 1` - iowait typically under 1%
- under ESXi 6.0 using `esxtop` and `v` view or `d` view - read latency `LAT/rd` was always 0
  write latency `LAT/wr` was 0, 0.2ms or up to 1ms for short time.

# Resources

See [[Simple MySQL benchmarks]] for complete, yet old tests.

