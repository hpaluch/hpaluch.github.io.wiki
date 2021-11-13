# Ubuntu LXD Cluster

How to configure LXD Cluster in Ubuntu with FAN Overlay Network.

> NOTE: FAN Network is necessary to allow Node to Node communication of
> containers on public clouds. Why?
> 
> Public clouds (AWS, Azure and probably GCE) do not allow usage
> of network Bridge - because bridge uses more than one MAC address
> and more than one IP address.
> 
> However in Azure you have to:
> 
> - use only single MAC address assigned by Cloud
> - use only IP addresses assigned by Cloud (you can use more than
>   one IP addresses, but you have to request them via Cloud API).
>
> To have full network for containers (including Multicast) you can
> select one of solutions:
>
> - Ubuntu FAN
> - NTop's N2N
> - Flannel (mainly for K8s)
> - OpenVPN (complex setup)
> - and possibly others

## Setup

You need to have two Ubuntu 20 Nodes. I use Azure Virtual Network with these
parameters:

- Subnet: 10.101.0.4/24 
- HW: `Standard_B2s` - 2 vCPU, 4 GB RAM, 32GB Standard LRS HDD
- Nodes:
- `juju-cs1`, IP: 10.101.0.4
- `juju-cs2`, IP: 10.101.0.5

Following LXD snap is already installed:

```bash
snap list lxd
Name  Version  Rev    Tracking      Publisher   Notes
lxd   4.0.8    21835  4.0/stable/…  canonical✓  -
```

### Setup: Create LXD Cluster

To *Create* cluster run these commands on `juju-cs1`:

```bash
# to create cluster you can run init without sudo
lxd init

Would you like to use LXD clustering? (yes/no) [default=no]: yes
What IP address or DNS name should be used to reach this node? [default=10.101.0.4]:
Are you joining an existing cluster? (yes/no) [default=no]:
What name should be used to identify this node in the cluster? [default=juju-cs1]:
Setup password authentication on the cluster? (yes/no) [default=no]: yes
# The password below you will need for Juju only (not covered here)
Trust password for new clients:
Again:
Do you want to configure a new local storage pool? (yes/no) [default=yes]:
Name of the storage backend to use (dir, lvm, zfs, btrfs) [default=zfs]: dir
Do you want to configure a new remote storage pool? (yes/no) [default=no]:
Would you like to connect to a MAAS server? (yes/no) [default=no]:
Would you like to configure LXD to use an existing bridge or host interface? (yes/no) [default=no]:
Would you like to create a new Fan overlay network? (yes/no) [default=yes]:
## We MUST use Fan to avoid Cloud network constraints
What subnet should be used as the Fan underlay? [default=auto]:
Would you like stale cached images to be updated automatically? (yes/no) [default=yes]
Would you like a YAML "lxd init" preseed to be printed? (yes/no) [default=no]: no
```

Now we will launch sample VM and setup Apache2 there to test
container-to-container connection in future:

```bash
lxc launch  ubuntu:20.04 ubu-cs1

# login to container
lxc exec ubu-cs1 -- bash

root@ubu-cs1:~#
apt-get install apache2
echo "<h1>Apache on `hostname`</h1>" > /var/www/html/index.html
curl 127.0.0.1
# Must return: <h1>Apache on ubu-cs1</h1>
# Press Ctrl-d to exit container ubu-cs1
```

Here is example how to get FAN network IP address and access it:

```bash
$ lxc ls

+---------+---------+--------------------+------+-----------+-----------+----------+
|  NAME   |  STATE  |        IPV4        | IPV6 |   TYPE    | SNAPSHOTS | LOCATION |
+---------+---------+--------------------+------+-----------+-----------+----------+
| ubu-cs1 | RUNNING | 240.4.0.118 (eth0) |      | CONTAINER | 0         | juju-cs1 |
+---------+---------+--------------------+------+-----------+-----------+----------+

$ curl 240.4.0.118

<h1>Apache on ubu-cs1</h1>
```


### Setup: Add 2nd node to LXD Cluster

First login to your 1st node (where you create cluster) and run
(replace `juju-cs2` with name of your 2nd node):

```bash
 lxc cluster add juju-cs2
Member juju-cs2 join token:
NOTE_THIS_TOKEN_INCLUDING_TRAILING=
```


Now login to your 2nd node - `juju-cs2` in my example and do this:

Join cluster:
```bash
# NOTE: For Joining cluster command sudo is required:
$ sudo lxd init
Would you like to use LXD clustering? (yes/no) [default=no]: yes
What IP address or DNS name should be used to reach this node? [default=10.101.0.5]:
Are you joining an existing cluster? (yes/no) [default=no]: yes
Do you have a join token? (yes/no) [default=no]: yes
Please provide join token: PUT_TOKEN_FROM_NODE1_HERE
All existing data is lost when joining a cluster, continue? (yes/no) [default=no] yes
Choose "source" property for storage pool "local":
Would you like a YAML "lxd init" preseed to be printed? (yes/no) [default=no]: yes
```

Now you should see both member of cluster using this command:
```bash
$ lxc cluster list

+----------+-------------------------+----------+--------+-------------------+--------------+
|   NAME   |           URL           | DATABASE | STATE  |      MESSAGE      | ARCHITECTURE |
+----------+-------------------------+----------+--------+-------------------+--------------+
| juju-cs1 | https://10.101.0.4:8443 | YES      | ONLINE | Fully operational | x86_64       |
+----------+-------------------------+----------+--------+-------------------+--------------+
| juju-cs2 | https://10.101.0.5:8443 | YES      | ONLINE | Fully operational | x86_64       |
+----------+-------------------------+----------+--------+-------------------+--------------+
```

Now create 2nd Ubuntu container on `juju-cs2` node (with `--target` parameter):

```bash
$ lxc launch --target juju-cs2 ubuntu:20.04 ubu-cs2

Creating ubu-cs2
Starting ubu-cs2
```

Now note FAN IP Addresses (starting with `240.` in my case):

```bash
~$ lxc ls
+---------+---------+--------------------+------+-----------+-----------+----------+
|  NAME   |  STATE  |        IPV4        | IPV6 |   TYPE    | SNAPSHOTS | LOCATION |
+---------+---------+--------------------+------+-----------+-----------+----------+
| ubu-cs1 | RUNNING | 240.4.0.118 (eth0) |      | CONTAINER | 0         | juju-cs1 |
+---------+---------+--------------------+------+-----------+-----------+----------+
| ubu-cs2 | RUNNING | 240.5.0.93 (eth0)  |      | CONTAINER | 0         | juju-cs2 |
+---------+---------+--------------------+------+-----------+-----------+----------+
```
Login co container on 2nd Node and instal Apache:

```bash
# login to container
lxc exec ubu-cs2 -- bash
# install Apache2 and setup unique welcome page
root@ubu-cs2:~#
apt-get install apache2
echo "<h1>Apache on `hostname`</h1>" > /var/www/html/index.html
curl 127.0.0.1
# Must return: <h1>Apache on ubu-cs2</h1>
```
Now still in your container try to access Apache from `ubu-cs1`
which is running on 1st node (`juju-cs1`). You can
get its FAN IP address using `lxc cluster ls` on any node
```bash
root@ubu-cs2:~#
curl 240.4.0.118
# must return welcome page
# from container `ubu-cs` running on node `juju-cs1`:
<h1>Apache on ubu-cs1</h1>
```

Last but not least we should try opposite.
Login to container `ubu-cs1` on node `juju-cs1` and try curl
to both IP addresses:

- TIP: You can use command `lxc exec ...` on any Node 
  (any of `juju-cs1` and `juju-cs2`)  see below

```bash
azureuser@juju-cs2:~$ lxc exec ubu-cs1 -- bash

root@ubu-cs1:~# curl 240.4.0.118
<h1>Apache on ubu-cs1</h1>

root@ubu-cs1:~# curl 240.5.0.93
<h1>Apache on ubu-cs2</h1>
```

## Summary

Congratulations! You have now working 2 Node cluster where all containers
can transparently communicate across all Nodes thanks to FAN network

# Bonus - Adding LXD to Juju

If you want to manage your LXD Cluster with Juju
you can try this:

- login to any node `juju-cs1` or `juju-cs2`
- install `juju` snap:

  ```bash
  sudo snap install juju --classic
  juju 2.9.18 from Canonical✓ installed
  ```
- bootstrap `localhost` LXD cloud:
  
  ```bash
  $ juju bootstrap localhost overlord
  
  Creating Juju controller "overlord" on localhost/localhost
  Looking for packaged Juju agent version 2.9.18 for amd64
  Located Juju agent version 2.9.18-ubuntu-amd64 at https://streams.canonical.com/juju/tools/agent/2.9.18/juju-2.9.18-ubuntu-amd64.tgz
  To configure your system to better support LXD containers, please see: https://github.com/lxc/lxd/blob/master/doc/production-setup.md
  Launching controller instance(s) on localhost/localhost...
   - juju-14b594-0 (arch=amd64)
  Installing Juju agent on bootstrap instance
  Fetching Juju Dashboard 0.8.1
  Waiting for address
  Attempting to connect to 240.4.0.85:22
  Connected to 240.4.0.85
  Running machine configuration script...
  Bootstrap agent now started
  Contacting Juju controller at 240.4.0.85 to verify accessibility...

  Bootstrap complete, controller "overlord" is now available
  Controller machines are in the "controller" model
  Initial model "default" added
  ```
- verify Cloud status:
  ```bash
$ juju status

Model    Controller  Cloud/Region         Version  SLA          Timestamp
default  overlord    localhost/localhost  2.9.18   unsupported  09:18:35Z

Model "admin/default" is empty.
  ```
  
Now tough stuff - we will deploy and link `mysql` and `wordpress`
Try this:
```bash
$ juju deploy mysql
Located charm "mysql" in charm-hub, revision 58
Deploying "mysql" from charm-hub charm "mysql", revision 58 in channel stable
```
Now pull `juju status` until deploy is finished.
May take few minutes...

Ehm, it freezes forever...



## Resources

* https://wiki.ubuntu.com/FanNetworking
* https://blog.dustinkirkland.com/2015/06/the-bits-have-hit-fan.html
* https://ubuntu.com/blog/fan-networking
* http://manpages.ubuntu.com/manpages/bionic/man8/fanatic.8.html
* https://ubuntu.com/blog/container-to-container-networking-the-bits-have-hit-the-fan
* https://jaas.ai/u/hazmat/flannel/trusty/1
* https://ubuntu.com/blog/using-flannel-and-etcd-for-lxc-container-networking
* https://www.ntop.org/products/n2n/


