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

## Bonus - Adding LXD to Juju

If you want to manage your LXD Cluster with Juju
we can follow guide from
- https://discourse.charmhub.io/t/using-lxd-clustering-with-juju/1091

> WARNING!
>
> Our Juju deployment has one serious drawback - the Public URL of published
> applications are available from Nodes only (where is FAN interface configured).
> Currently they can't be accessed externally (using normal node IP) without
> manual tweaks (like using DNAT or something like this).

Do this to setup Juju with LXD cluster:

- login to any node `juju-cs1` or `juju-cs2`
- install `juju` snap:

  ```bash
  sudo snap install juju --classic
  juju 2.9.18 from Canonical✓ installed
  ```
- bootstrap `localhost` LXD cloud:
- WARNING! Do not run yet `juju clouds` - it will 
  configure localhost LXD without asking for anything!!
  
```bash
$ juju add-cloud
Since Juju 2 is being run for the first time, downloaded the latest public cloud information.
This operation can be applied to both a copy on this client and to the one on a controller.
No current controller was detected and there are no registered controllers on this client: either bootstrap one or register one.
Cloud Types
  lxd
  maas
  manual
  openstack
  vsphere

Select cloud type: lxd

Enter a name for your lxd cloud: lxd-cs

Enter the API endpoint url for the remote LXD server: https://10.101.0.4:8443

Auth Types
  certificate

Enter region [default]:

Enter the API endpoint url for the region [use cloud api url]:

Enter another region? (y/N):

Cloud "lxd-cs" successfully added to your local client.
You will need to add a credential for this cloud (`juju add-credential lxd-cs`)
before you can use it to bootstrap a controller (`juju bootstrap lxd-cs`) or
to create a model (`juju add-model <your model name> lxd-cs`).
azureuser@juju-cs1:~$ juju add-credential lxd-cs
This operation can be applied to both a copy on this client and to the one on a controller.
No current controller was detected and there are no registered controllers on this client: either bootstrap one or register one.
Enter credential name: lxd-cs-creds

Regions
  default

Select region [any region, credential is not region specific]:

Auth Types
  certificate
  interactive

Select auth type [interactive]:

Enter trust-password:

Generating client cert/key in "/home/azureuser/.local/share/juju/lxd"
Uploaded certificate to LXD server.
Credential "lxd-cs-creds" added locally for cloud "lxd-cs".

azureuser@juju-cs1:~$ juju bootstrap lxd-cs
Creating Juju controller "lxd-cs-default" on lxd-cs/default
Looking for packaged Juju agent version 2.9.18 for amd64
Located Juju agent version 2.9.18-ubuntu-amd64 at https://streams.canonical.com/juju/tools/agent/2.9.18/juju-2.9.18-ubuntu-amd64.tgz
To configure your system to better support LXD containers, please see: https://github.com/lxc/lxd/blob/master/doc/production-setup.md
Launching controller instance(s) on lxd-cs/default...
 - juju-eaef1c-0 (arch=amd64)
Installing Juju agent on bootstrap instance
Fetching Juju Dashboard 0.8.1
Waiting for address
Attempting to connect to 240.4.0.63:22
Connected to 240.4.0.63
Running machine configuration script...
Bootstrap agent now started
Contacting Juju controller at 240.4.0.63 to verify accessibility...

Bootstrap complete, controller "lxd-cs-default" is now available
Controller machines are in the "controller" model
Initial model "default" added
azureuser@juju-cs1:~$ juju status
Model    Controller      Cloud/Region    Version  SLA          Timestamp
default  lxd-cs-default  lxd-cs/default  2.9.18   unsupported  14:46:54Z

Model "admin/default" is empty.


# deploy trivial hello-world

azureuser@juju-cs1:~$ juju deploy hello-juju
Located charm "hello-juju" in charm-hub, revision 8
Deploying "hello-juju" from charm-hub charm "hello-juju", revision 8 in channel stable


# wait few minutes
$ juju status
Model    Controller      Cloud/Region    Version  SLA          Timestamp
default  lxd-cs-default  lxd-cs/default  2.9.18   unsupported  14:50:35Z

App         Version  Status  Scale  Charm       Store     Channel  Rev  OS      Message
hello-juju           active      1  hello-juju  charmhub  stable     8  ubuntu

Unit           Workload  Agent  Machine  Public address  Ports   Message
hello-juju/0*  active    idle   0        240.5.0.46      80/tcp

Machine  State    DNS         Inst id        Series  AZ  Message
0        started  240.5.0.46  juju-d85c7d-0  focal       Running
```

Test above:
```
Unit           Workload  Agent  Machine  Public address  Ports   Message
hello-juju/0*  active    idle   0        240.5.0.46      80/tcp
```

Expose `hello-juju` (not sure if needed in our configuration)

```bash
juju expose hello-juju
```

Now try using `Public address` from `juju status`:
```bash
$ curl 240.5.0.46/greetings
{"greetings":0}
```

Now we will follow:

- https://juju.is/docs/olm/get-started-on-a-localhost#heading--deploy

We will add dedicated Postgresql database for `hello-juju` (Warning! MySQL
will not work in this case - why?):
- Deploy MySQL:
  ```bash
  $ juju deploy postgresql

  Located charm "postgresql" in charm-hub, revision 235
  Deploying "postgresql" from charm-hub charm "postgresql", revision 235 in channel stable
  ```
- wait few minutes until `juju status` reports that everything
  is `active`:
  ```bash
  $ juju status
  Model    Controller      Cloud/Region    Version  SLA          Timestamp
  default  lxd-cs-default  lxd-cs/default  2.9.18   unsupported  15:21:08Z
  
  App         Version  Status  Scale  Charm       Store     Channel  Rev  OS      Message
  hello-juju           active      1  hello-juju  charmhub  stable     8  ubuntu
  postgresql  12.9     active      1  postgresql  charmhub  stable   235  ubuntu  Live master (12.9)
  
  Unit           Workload  Agent  Machine  Public address  Ports     Message
  hello-juju/0*  active    idle   0        240.5.0.46      80/tcp
  postgresql/0*  active    idle   2        240.4.0.31      5432/tcp  Live master (12.9)
  
  Machine  State    DNS         Inst id        Series  AZ  Message
  0        started  240.5.0.46  juju-d85c7d-0  focal       Running
  2        started  240.4.0.31  juju-d85c7d-2  focal       Running
  ```
- Don't be scared if there are some `down` or other `errors` - try few minutes
  later
- now we have to link `hello-juju` to `postgresql` using command:
  ```bash
  juju relate postgresql:db hello-juju
  ```
- again wait until `juju status` shows that 
  Workload column is
  `active` and  Agent column is `idle`

- now my feq accesses by curl to Homepage of `hello-juju` to increase
  number of hits:
  ```bash
   curl -fsS 240.5.0.46 | fgrep -i hello
    Hello, Juju!
    <h1>Hello, Juju!</h1>
  ```
- new try `/greetings` path to see number of hits (from DB):
  ```bash
  $ curl -fsS 240.5.0.46/greetings

  {"greetings":4}

  $ curl -fsS 240.5.0.46/greetings

  {"greetings":4}
  ```
- please note that just calling `/greetings` does NOT increase
  number of hits!

Inspecting application and database:
- invoke `juju status` and select column `Unit` without trailing asterisk (`*`),
  in my case
  ```bash
  juju ssh 'hello-juju/0'
  ....
  ubuntu@juju-d85c7d-0:~$
  cat /srv/app/settings.py
  # there should be connect string to postgres
  # also you can look into:
  cat /srv/app/access.log
  cat /srv/app/error.log
  # use Ctrl-d to exit container
  ```
- now connect to postgresql Unit:
  ```bash
  $ juju ssh postgresql/0
  ...
  ubuntu@juju-d85c7d-2:~$ sudo bash
  root@juju-d85c7d-2:/home/ubuntu# su - postgres
  postgres@juju-d85c7d-2:~$ psql -l
                                    List of databases
      Name    |  Owner   | Encoding | Collate | Ctype |       Access privileges
  ------------+----------+----------+---------+-------+--------------------------------
   hello-juju | postgres | UTF8     | C       | C     | =Tc/postgres                  +
              |          |          |         |       | postgres=CTc/postgres         +
              |          |          |         |       | "juju_hello-juju"=CTc/postgres
   postgres   | postgres | UTF8     | C       | C     |
   template0  | postgres | UTF8     | C       | C     | =c/postgres                   +
              |          |          |         |       | postgres=CTc/postgres
   template1  | postgres | UTF8     | C       | C     | =c/postgres                   +
              |          |          |         |       | postgres=CTc/postgres
  (4 rows)

  # now peek into db hello-juju:
  $ psql -d hello-juju
  hello-juju=# \dt

              List of relations
   Schema |   Name   | Type  |      Owner
  --------+----------+-------+-----------------
   public | greeting | table | juju_hello-juju
  (1 row)

  hello-juju=# select * from greeting;
   id |          created_at
  ----+-------------------------------
    1 | 2021-11-13 15:24:29.899203+00
    2 | 2021-11-13 15:24:31.793331+00
    3 | 2021-11-13 15:24:40.734693+00
    4 | 2021-11-13 15:24:47.48249+00
  (4 rows)

  #exit psql
  hello-juju=# \q
  # exit container
  # Ctrl-d
  ```

OK - done.

Where to find sources:
- postgresql (not verified)
  - Charm docs: https://charmhub.io/postgresql
  - GIT: `git clone -b built https://git.launchpad.net/postgresql-charm postgresql`
- hello-juju:
  - Charm source: https://github.com/juju/hello-juju-charm 
  - Web App source: https://github.com/juju/hello-juju

### Deploying Mediawiki

Now we will deploy additional App - MediaWiki + MySQL

- at first create dedicated model for mediawiki:
  ```bash
  $ juju add-model mediawiki-mdl

  Added 'mediawiki-mdl' model on lxd-cs/default with credential 'lxd-cs-creds' for user 'admin'
  ```
- switch from `default` model to `mediawiki-mdl` :
  ```bash
$ juju switch mediawiki-mdl
lxd-cs-default:admin/mediawiki-mdl (no change)
  ```
- verify that model is empty:
  ```bash
  $ juju status

  ...
  Model "admin/mediawiki-mdl" is empty.
  ```
- deploy [mysql charm](https://charmhub.io/mysql):
  ```bash
  $ juju deploy mysql

  Located charm "mysql" in charm-hub, revision 58
  Deploying "mysql" from charm-hub charm "mysql", revision 58 in channel stable
  ```
- deploy [mediawiki charm](https://charmhub.io/mediawiki):
  ```bash
  $ juju deploy mediawiki

  Located charm "mediawiki" in charm-hub, revision 28
  Deploying "mediawiki" from charm-hub charm "mediawiki", revision 28 in channel stable
  ```
- now wait few minutes polling `juju status` until 
  all Agent's status is `idle` and Workload is `active` or `blocked`
  as shown below:
  ```bash
  $ juju status

  ...
  Unit          Workload  Agent  Machine  Public address  Ports     Message
  mediawiki/0*  blocked   idle   1        240.4.0.212               Database required
  mysql/0*      active    idle   0        240.5.0.239     3306/tcp  Ready
  ...
  ```

- create relation mediawiki -> MySQL and espose mediawiki (likely no-op in our case)
  ```bash
  $ juju add-relation mysql mediawiki:db

  $ juju expose mediawiki
  ```
- again poll `juju status` until all Workloads are in state
  `active` and Agents are `idle`:
  ```bash
  $ juju status

  Unit          Workload  Agent  Machine  Public address  Ports     Message
  mediawiki/0*  active    idle   1        240.4.0.212     80/tcp    Ready
  mysql/0*      active    idle   0        240.5.0.239     3306/tcp  Ready
  ```
- NOTE: TO access mediawiki (IP `240.4.0.212` in my example) from your browser
  you need to make some kind of tunnel. In my case I use SSH forward:
  - local port 127.0.0.1:80 -> 240.4.0.212:80
  - and connecting to any node with this SSH tunnel
  - you can then try in your browser: http://127.0.0.1
  - you should be redirected to http://127.0.0.1/mediawiki/index.php/Main_Page
- please see https://charmhub.io/mediawiki for more information
  on wiki configuration


## Cluster vs HA

Note that having Cluster does not mean that we have automatically 
High-Availibility. In our case here are single-points-of failures:

1. no replicated storage for database (on MicroK8s we can use OpenEBS+Jiva CSI)
1. juju is connected to single Node of cluster, if such node fails, juju will fail too
1. there is no floating IP address for endpoints - we can manually start
   web app on different node, however it will change its IP address

## Resources

* https://wiki.ubuntu.com/FanNetworking
* https://blog.dustinkirkland.com/2015/06/the-bits-have-hit-fan.html
* https://ubuntu.com/blog/fan-networking
* http://manpages.ubuntu.com/manpages/bionic/man8/fanatic.8.html
* https://ubuntu.com/blog/container-to-container-networking-the-bits-have-hit-the-fan
* https://jaas.ai/u/hazmat/flannel/trusty/1
* https://ubuntu.com/blog/using-flannel-and-etcd-for-lxc-container-networking
* https://www.ntop.org/products/n2n/



