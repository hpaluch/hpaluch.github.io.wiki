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

Now we will install m4 so we can create templates for DB creation.

```shell
sudo apt-get install m4
```

Now create simple template file to setup database, user and password
called `mysql_setup_template.m4`

```m4
changequote(`[',`]')
CREATE DATABASE MYDB;
GRANT ALL PRIVILEGES ON MYDB.* TO 'MYDB'@'localhost' IDENTIFIED BY 'MYPW';
GRANT ALL PRIVILEGES ON MYDB.* TO 'MYDB'@'%' IDENTIFIED BY 'MYPW';
FLUSH PRIVILEGES;
```

## Install memcached

Memcached is recommended caching layer for OpenStack
so we will install it using:

```shell
sudo apt-get install memcached telnet`
```

And test it with telnet:
```
telnet localhost 11211
Connected to localhost.
Escape character is '^]'.
stats
STAT pid 8635
STAT uptime 24
...
END
quit
Connection closed by foreign host.
```


## Installing OpenStack services

We need to follow: https://docs.openstack.org/install-guide/openstack-services.html#minimal-deployment-for-ussuri

So we must install these services in specified order:

*  Identity service – `keystone`
*  Image service – `glance`
*  Placement service – `placement`
*  Compute service – `nova`
*  Networking service – `neutron`


## Installing Keystone

We need to follow guide
on https://docs.openstack.org/keystone/ussuri/install/keystone-install-ubuntu.html

Setup MySQL database and user for keystone (we will utilize our m4 template):

```shell
m4 -D MYDB=keystone -D MYPW=$(openssl rand -hex 10) \
    mysql_setup_template.m4 > mysql_setup_keystone.sql
```

And invoke it:
```shell
# as noted in OpenStack docs
# root connects via socket so we must use sudo mysql...
sudo mysql -p`cat mysql_root_pwd.txt` < mysql_setup_keystone.sql
```

Install `keystone` package:

```shell
sudo apt-get install keystone
```

Now we need to update database connection and token type
in `/etc/keystone/keystone.conf`, in my example:

```diff
diff -u ./etc/keystone/keystone.conf{.orig,}
--- ./etc/keystone/keystone.conf.orig   2020-12-16 07:45:19.209056483 +0000
+++ ./etc/keystone/keystone.conf        2020-12-16 10:33:43.456837336 +0000
@@ -370,6 +370,10 @@


 [cache]
+# from https://docs.openstack.org/keystone/latest/admin/configuration.html#configure-the-memcached-back-end-example
+enabled = true
+backend = dogpile.cache.memcached
+backend_argument = url:127.0.0.1:11211

 #
 # From oslo.cache
@@ -554,7 +558,8 @@


 [database]
-connection = sqlite:////var/lib/keystone/keystone.db
+#connection = sqlite:////var/lib/keystone/keystone.db
+connection = mysql+pymysql://keystone:e22fea26bd4fb35c9e43@192.168.0.4/keystone

 #
 # From oslo.db
@@ -2436,6 +2441,8 @@


 [token]
+provider = fernet
+caching = true

 #
 # From keystone
```

WARNING! You must use Static IP address of host to connect
to MySQL
(here `192.168.0.4`) - because MySQL is bound just there.
It is intentional - to avoid MySQL binding to bridged VM addresses etc...

Bootstrap database:
```shell
sudo -u keystone keystone-manage db_sync
```

WARNING! The `keystone-manage` does NOT report errors. You must
look into `/var/log/keystone/keystone-manage.log` for errors.

There should be NO `ERROR` level messages, only `INFO` messages
like:

```
... INFO migrate.versioning.api [-] 77 -> 78...
... INFO migrate.versioning.api [-] done
```

Continue with Token setup:

```shell
sudo keystone-manage fernet_setup --keystone-user keystone --keystone-group keystone
sudo keystone-manage credential_setup --keystone-user keystone --keystone-group keystone
```

Again: Always verify that there are no errors
in `/var/log/keystone/keystone-manage.log`


Now generate Keystone `admin` user's password to some file:
```shell
openssl rand -hex 10 > ~/keystone_admin_pwd.txt
```
And bootstrap Admin user (I recommend to write this command
to shell script file first):

```shell
#!/bin/bash

set -xe

sudo keystone-manage bootstrap --bootstrap-password $(cat ~/keystone_admin_pwd.txt) \
  --bootstrap-admin-url http://$(hostname -i):5000/v3/ \
  --bootstrap-internal-url http://$(hostname -i):5000/v3/ \
  --bootstrap-public-url http://$(hostname -i):5000/v3/ \
  --bootstrap-region-id RegionOne
```

Again: Verify that there are no errors
in `/var/log/keystone/keystone-manage.log`

In my case there was warning which I ignored :-)
```
WARNING py.warnings [req-44d46209-d118-4dc0-97a3-d7c3259d39e9 - - - - -] /usr/lib/python3/dist-packages/pycadf/identifier.py:72: UserWarning: Invalid uuid: RegionOne. To ensure interoperability, identifiers should be a valid uuid.
  'identifiers should be a valid uuid.' % (value)))
```

Now restart Apache (I skipped setting ServerName):

```shell
sudo systemctl restart apache2
```

Ensure that Keystone is listening on port `5000`
```shell
$ ss -ltn | grep :5000

LISTEN   0         128                       *:5000                   *:*
```

Now the point of truth - create script `~/keystonerc_admin`
with contents like:
```shell

```

And try it on separate shell instance (so it will not noise
current environment):

```shell
$ bash
$ source keystonerc_admin
$ openstack service list
+----------------------------------+----------+----------+
| ID                               | Name     | Type     |
+----------------------------------+----------+----------+
| 4ed8d330c46144bb9f77b0c9fb210864 | keystone | identity |
+----------------------------------+----------+----------+
$ openstack endpoint list
...
```

Ooops, very sloooowwwwwwww....

One can also try these commands to get more timing information:

```
# Dumps HTTP request timing table after data
openstack service list --timing
# Dumps executed curl commands (ehm,....)
openstack service list --debug
```


Profiling OpenStack client (this one is also slow)
from https://stackoverflow.com/a/582337:

```shell
python3 -m cProfile -s cumtime /usr/bin/openstack service list
```
But the output seems to be strange, that 5 seconds were spend in 
executed commands - you can see them using `--debug` parameter, for
example:

```shell
openstack service list --debug
```

