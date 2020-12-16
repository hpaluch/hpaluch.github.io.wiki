# OpenStack from scratch

Here is brave attempt to install minimalist OpenStack manually
on Ubuntu 18.04.

> WARNING! This guide is incomplete. I make no promises
> that it will be completed in future :-)

At first we must have network with bridge.
I disabled ~~annoying~~ predictable NIC names
adding `net.ifnames=0 biosdevname=0` to `/etc/default/grub`:

```shell
GRUB_CMDLINE_LINUX_DEFAULT="video=Virtual-1:800x600 net.ifnames=0 biosdevname=0"
```
(You can also add that `video=` if your machine is VM under KVM/Spice - it will
limit SPICE console resolution so sane 800x600)

Now update grub using obvious:

```shell
sudo update-grub
```

Rename `enXX` interface to `eth0` in `/etc/netplan/00-installer-config.yaml`,
my looks this:

```yml
# This is the network config written by 'subiquity'
network:
  ethernets:
    eth0:
      dhcp4: true
  version: 2
```
Do not forget to _generate_ network configuration:

```shell
sudo netplan generate
```

Reboot machine and test that network still works.

## Wrap eth0 to bridge

Basically all KVM setups (including OpenStack) need to wrap
ethernet to bridge interface so virtual machines can transparently
access physical network.
At first we need to install `bridge-utils`:

```shell
sudo apt-get install bridge-utils
```

Now we need to create entirely new NetPlan file that will use
_static_ IP address and wrap `eth0` to bridge. So do this:

- move original (DHCP) netplan file to backup location:
  
  ```shell
  sudo mv /etc/netplan/00-installer-config.yaml /root
  ```
- create new `/etc/netplan/99-myopenstack.yaml` with contents
  like - from https://lxadm.com/Bridge_with_a_static_IP_with_netplan:

  ```yaml
  network:
    version: 2
    renderer: networkd
    ethernets:
      eth0:
	dhcp4: no
	dhcp6: no
    bridges:
      br-ex:
	interfaces: [eth0]
	dhcp4: no
	dhcp6: no
	addresses: [192.168.0.4/24]
	gateway4: 192.168.0.1
	nameservers:
	  addresses: [8.8.8.8]
  ```
- again we must _generate_ new configuration

  ```shell
  sudo netplan generate
  ```
- and reboot
- in my example the machine should be reachable on 
  static ip `192.168.0.4`
  
Now we should ensure that we have proper hostname.

- I added to my `/etc/hosts`:

  ```
  192.168.0.4 ubu18-osfs.example.com ubu18-osfs
  ```
- and set my new hostname `ubu18-osfs` (`osfs` means
  "OpenStack from Scratch):

  ```shell
  hostnamectl set-hostname ubu18-osfs
  ```
- and test that  hostname resolves to proper IP address:

  ```shell
  $ hostname -i

  192.168.0.4
  ```

## Enabling OpenStack repository

We need to enable OpenStack repository as described on page:
- https://wiki.ubuntu.com/OpenStack/CloudArchive

Latest release for Ubuntu 18.04 LTS is ussuri, so run this command:

```shell
sudo add-apt-repository cloud-archive:ussuri
```

## Installing base packages

Following https://docs.openstack.org/install-guide/environment-packages-ubuntu.html:

```shell
sudo apt-get install python3-openstackclient
```

## Setting up MySQL/MariaDB

From https://docs.openstack.org/install-guide/environment-sql-database-ubuntu.html:

```shell
sudo apt-get install mariadb-server python-pymysql
```

And as advised
on https://mariadb.com/docs/reference/es/system-variables/innodb_flush_log_at_trx_commit/ create `/etc/mysql/mariadb.conf.d/99-openstack.cnf`
with contents like:

```ini
[mysqld]
bind-address = 192.168.0.4

default-storage-engine = innodb
innodb_file_per_table = on
max_connections = 4096
collation-server = utf8_general_ci
character-set-server = utf8
# my additions
innodb_buffer_pool_size = 256m
# see: https://mariadb.com/docs/reference/es/system-variables/innodb_flush_log_at_trx_commit/
innodb_flush_log_at_trx_commit = 0
```

And restart MySQL/MariaDB:

```shell
sudo systemctl restart mariadb
```

Run (as from guide):

```shell
sudo mysql_secure_installation
```

## Installing OpenStack services

We need to follow: https://docs.openstack.org/install-guide/openstack-services.html#minimal-deployment-for-ussuri

So we must install these services in specified order:

*  Identity service – `keystone`
*  Image service – `glance`
*  Placement service – `placement`
*  Compute service – `nova`
*  Networking service – `neutron`


