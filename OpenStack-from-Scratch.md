# OpenStack from scratch

Here is brave attempt to install minimalist OpenStack manually
on Ubuntu 22.04 LTS. I strongly recommend using Ubuntu because:

* it is default distribution used on OpenStack (OpenDev) infrastructure
* guides are most up-to-date for Ubuntu, for example from https://docs.openstack.org/install-guide/environment-packages-ubuntu.html (Apr 2023):

  > OpenStack 2023.1 Antelope for Ubuntu 22.04 LTS

  which is fine.

* On other side, if you look on package guide for openSUSE it is very out-of-date - is if for
  LEAP 15.1 while current stable version is 15.4: https://docs.openstack.org/install-guide/environment-packages-obs.html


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
export OS_USERNAME=admin
# paste password from ~/keystone_admin_pwd.txt
export OS_PASSWORD=b43c96485199590f3288
export OS_PROJECT_NAME=admin
export OS_USER_DOMAIN_NAME=Default
export OS_PROJECT_DOMAIN_NAME=Default
# replace with you static IP address
export OS_AUTH_URL=http://192.168.0.4:5000/v3
export OS_IDENTITY_API_VERSION=3
export PS1='\u@\h:\w(keystonerc_admin)\$ '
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

# continue with setup:
# needed by glance etc...
openstack project create --domain default \
  --description "Service Project" service

# not sure if these are really needed:
openstack domain create --description "An Example Domain" example
openstack project create --domain default \
  --description "Demo Project" myproject
openstack user create --domain default --password looser myuser
openstack role create myrole
openstack role add --project myproject --user myuser myrole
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

## Setting up Glance

Glance is image service (like AMI in Amazon AWS) that is necessary
to start VM (called "instance"). We will
follow this guide:
- https://docs.openstack.org/glance/ussuri/install/install-ubuntu.html

Create database for `glance`

```shell
cd
m4 -D MYDB=glance -D MYPW=$(openssl rand -hex 10) \
    mysql_setup_template.m4 > mysql_setup_glance.sql
sudo mysql -p`cat mysql_root_pwd.txt` < mysql_setup_glance.sql
```

Now we will have to register `glance` in Keystone:

```shell
source ~/keystonerc_admin
# test that openstack client really works
openstack service list
# create password for glance
openssl rand -hex 10 > ~/glance_keystone_pwd.txt
openstack user create --domain default \
    --password $(cat  ~/glance_keystone_pwd.txt) glance
openstack role add --project service --user glance admin
openstack service create --name glance \
  --description "OpenStack Image" image
openstack endpoint create --region RegionOne \
   image public http://$(hostname -i):9292
openstack endpoint create --region RegionOne \
   image internal http://$(hostname -i):9292
openstack endpoint create --region RegionOne \
   image admin http://$(hostname -i):9292
```

Now we can install and configure `glance`:

```shell
sudo apt-get install glance
```

And edit configuration file `/etc/glance/glance-api.conf`:

```diff
diff -u ./etc/glance/glance-api.conf{.orig,}
--- ./etc/glance/glance-api.conf.orig   2020-12-17 06:07:41.456833184 +0000
+++ ./etc/glance/glance-api.conf        2020-12-17 06:12:48.411309756 +0000
@@ -2059,7 +2059,9 @@


 [database]
-connection = sqlite:////var/lib/glance/glance.sqlite
+#connection = sqlite:////var/lib/glance/glance.sqlite
+# password is from ~/mysql_setup_glance.sql
+connection = mysql+pymysql://glance:e711f14e9ddb3881aa73@192.168.0.4/glance
 backend = sqlalchemy

 #
@@ -3412,6 +3414,9 @@


 [glance_store]
+stores = file,http
+default_store = file
+filesystem_store_datadir = /var/lib/glance/images/

 #
 # From glance.multi_store
@@ -5033,7 +5038,17 @@


 [keystone_authtoken]
-
+www_authenticate_uri = http://192.168.0.4:5000
+auth_url = http://192.168.0.4:5000
+# NOTE: Our memcached is on loopack only:
+memcached_servers = 127.0.0.1:11211
+auth_type = password
+project_domain_name = Default
+user_domain_name = Default
+project_name = service
+username = glance
+# password from ~/glance_keystone_pwd.txt
+password = cbbad348c742647def18
 #
 # From keystonemiddleware.auth_token
 #
@@ -5677,7 +5692,7 @@


 [paste_deploy]
-
+flavor = keystone
 #
 # From glance.api
 #
```


And run `db_sync`:

```shell
$ sudo -u glance glance-manage db_sync

...
Database is synced successfully.
```

Finally  prepare image directory and restart service:

```shell
sudo mkdir -p /var/lib/glance/images/
sudo chown glance:glance /var/lib/glance/images/

sudo systemctl restart glance-api
```

And now test `glance` - uploading `cirros` image:

```shell
cd
curl -OLf http://download.cirros-cloud.net/0.5.1/cirros-0.5.1-x86_64-disk.img
openstack image create --public --container-format bare \
   --disk-format qcow2 --file cirros-0.5.1-x86_64-disk.img cirros
```
And verify that image exist:

```shell
$ openstack image list

+--------------------------------------+--------+--------+
| ID                                   | Name   | Status |
+--------------------------------------+--------+--------+
| 62e5c7b2-ec71-49e5-8a54-6ada49975063 | cirros | active |
+--------------------------------------+--------+--------+

$ sudo ls -l /var/lib/glance/images

total 15956
-rw-r----- 1 glance glance 16338944 Dec 17 06:25 62e5c7b2-ec71-49e5-8a54-6ada49975063
```

## Setup Placement service

As we can (unfortunately) see on 
- https://docs.openstack.org/install-guide/openstack-services.html#minimal-deployment-for-ussuri

There is new mandatory service called `placement`. So we need
to setup it using:
- https://docs.openstack.org/placement/ussuri/install/install-ubuntu.html


Setup MySQL database as usual:

```shell
cd
m4 -D MYDB=placement -D MYPW=$(openssl rand -hex 10) \
    mysql_setup_template.m4 > mysql_setup_placement.sql
sudo mysql -p`cat mysql_root_pwd.txt` < mysql_setup_placement.sql
```

Now setup Keystone for Placement service:

```shell
source ~/keystonerc_admin
# test that openstack client really works
openstack service list
# create password for glance
openssl rand -hex 10 > ~/placement_keystone_pwd.txt
openstack user create --domain default \
    --password $(cat  ~/placement_keystone_pwd.txt) placement
openstack role add --project service --user placement admin
openstack service create --name placement \
  --description "Placement API" placement
for i in public internal admin;do \
  openstack endpoint create --region RegionOne \
  placement $i http://$(hostname -i):8778; done
```

Now install Placement:

```shell
sudo apt-get install placement-api
```

Update configuration file `/etc/placement/placement.conf`:

```diff
diff -u ./etc/placement/placement.conf{.orig,}
--- ./etc/placement/placement.conf.orig 2020-12-17 06:57:02.509707886 +0000
+++ ./etc/placement/placement.conf      2020-12-17 07:00:35.095943034 +0000
@@ -189,6 +189,7 @@


 [api]
+auth_strategy = keystone
 #
 # Options under this group are used to define Placement API.

@@ -238,6 +239,15 @@


 [keystone_authtoken]
+auth_url = http://192.168.0.4:5000/v3
+# NOTE: my memcached is on loopback only
+memcached_servers = 127.0.0.1:11211
+auth_type = password
+project_domain_name = Default
+user_domain_name = Default
+project_name = service
+username = placement
+password = dfce1935d2d574c87049

 #
 # From keystonemiddleware.auth_token
@@ -512,7 +522,9 @@


 [placement_database]
-connection = sqlite:////var/lib/placement/placement.sqlite
+#connection = sqlite:////var/lib/placement/placement.sqlite
+connection = mysql+pymysql://placement:a53666662a2598b779ae@192.168.0.4/placement
+
 #
 # The *Placement API Database* is a the database used with the placement
 # service. If the connection option is not set, the placement service will
```

And run `db_sync` and restart Apache2:

```shell
sudo -u placement placement-manage db sync
sudo systemctl restart apache2
```

