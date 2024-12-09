# DevStack with 2 interfaces

Both OpenStack and DevStack expects at least 2 interfaces (and networks) to offer
VMs reachable from remote hosts:

1. Management interface (IP defined as `HOST_IP` in DevStack)
2. Public interface (defined as `PUBLIC_INTERFACE`)

If you use only 1 interface, DevStack will just allocate internal bridge `br-ex`
with NAT, so VMs will have access to Internet but you will be not able to reach
VM from remote machines unless you will manually setup DNAT rules...

# My scenario

I now use nested LibVirt under openSUSE 15.6 Host where Ubuntu VM running DevStack is installed.
VM parameters:
- OS Ubuntu 24.04 LTS
- 4 CPUs, 10 GB RAM, 64 GB disk, 60 GB root filesystem, 4 GB swap
- 2 networks and interfaces:
  - `eth0` NAT network called `default`, net: `192.168.122.0/24` - will be used for DevStack management
  - `eth1` NAT network called `default2`, net: `192.168.123.0/24` - cloned from `default`, will be used
     as "public" network

Network configuration inside Ubuntu VM:
- netplan `/etc/netplan/50-cloud-init.yaml`

```yaml
network:
    ethernets:
        eth0:
            dhcp4: true
    version: 2
```

- 2nd NIC (`eth1`) must be just Enabled Up, but without (!) IP address as described
  on https://docs.openstack.org/devstack/latest/guides/neutron.html
- Do NOT use Netplan for that (with `eth1: {}`) - it will generate
  incorrect systemd configuration - that will cause `systemd-networkd-wait-online.service` fail
  and thus even Nova service fail - because systemd will wait until all interfaces have
  assigned IP address (which will never happen).
- so we have to follow https://askubuntu.com/a/1037551:
- create file `/etc/systemd/system/manual-iface.service`:

  ```ini
  [Unit]
  Description=Service to bring up/down unconfigured nic eth1
  Before=network.target
  
  [Service]
  Type=oneshot
  RemainAfterExit=yes
  ExecStart=/sbin/ip link set eth1 up
  ExecStop=/sbin/ip link set eth1 down
  
  [Install]
  WantedBy=multi-user.target
  ```

- NOTE: I changed `After=network.target` to `Before=network.target` - to avoid failure of `network.target`
- finally we have to reload and enable this new service:

  ```shell
  sudo systemctl daemon-reload
  sudo systemctl enable --now manual-iface.service
  ```

Here are details about devstack version I tested:
```shell
cd ~/projects/devstack
git remote -v

  origin	https://github.com/openstack/devstack.git (fetch)
  origin	https://github.com/openstack/devstack.git (push)

git branch -v

    master        97ea68ec Fix the db user for mariadb in ubuntu 24.04
  * stable/2024.2 ae4e1d62 Cap stable/2024.2 network, swift, volume api_extensions for tempest
```

And my `~/projects/devstack/local.conf`:
```ini
[[local|localrc]]
ADMIN_PASSWORD=Secret123
DATABASE_PASSWORD=$ADMIN_PASSWORD
RABBIT_PASSWORD=$ADMIN_PASSWORD
SERVICE_PASSWORD=$ADMIN_PASSWORD

Q_USE_SECGROUP=True
PUBLIC_INTERFACE=eth1
FLOATING_RANGE=192.168.123.0/24
PUBLIC_NETWORK_GATEWAY=192.168.123.1
Q_FLOATING_ALLOCATION_POOL=start=192.168.123.20,end=192.168.123.30

Q_USE_PROVIDERNET_FOR_PUBLIC=True
```

WARNING! After installation verify that there is NOT running `default` network,
it is NOT used by DevStack and it may clash with it. Using:

```shell
virsh net-list
virsh net-destroy default # destroy = stop
virsh net-autostart --disable default
```

After setup you need to:
- enable incoming traffic in default security group - from https://docs.openstack.org/devstack/latest/networking.html

  ```shell
  openstack security group rule create --proto icmp --dst-port 0 default
  openstack security group rule create --proto tcp --dst-port 22 default
  ```

- associate public (also known as floating) IP address to VM
- you can find complete example on https://docs.openstack.org/devstack/latest/networking.html
- below is example of such running VM:
  ```shell
  cd ~/projects/devstack
  source openrc admin
  openstack server list

  +-----------------------------+-------+--------+-----------------------------+--------------------------+---------+
  | ID                          | Name  | Status | Networks                    | Image                    | Flavor  |
  +-----------------------------+-------+--------+-----------------------------+--------------------------+---------+
  | 952b50f7-8bd1-45e6-98dd-    | test1 | ACTIVE | private=10.0.0.56,          | N/A (booted from volume) | m1.nano |
  | 786d88e026b0                |       |        | 192.168.123.22, fd45:80bd:5 |                          |         |
  |                             |       |        | e16:0:f816:3eff:fe6f:fab4   |                          |         |
  +-----------------------------+-------+--------+-----------------------------+--------------------------+---------+
  ```

- you have to use target `192.168.123.22` from remote machine - in my case open SUSE 15.6 host (because
  this site is also NATed).
- for default `cirros` openstack VM using `cirros@192.168.123.22`, password `gocubsgo`
- WARNING! This access works from Host only but not inside Ubuntu (so you may NOT test SSH inside
  you Ubuntu with DevStack installed - only from external host). I guess that it is because some required
  forward rule

# Outdated DevStack docs

As reported on https://bugs.launchpad.net/devstack/+bug/2091266 official DevStack
docs still use `/etc/network/interfaces` for Ubuntu setup which is wrong, because
now only Netplan is available.

# Issues

DNS in Nested Cirros VM is wrong:
```
cat /etc/resolv.conf

nameserver 127.0.0.53
```

There is note in official DevStack docs:

As workaround I did:

```shell
# using DNS from *public* subnet
openstack subnet set --dns-nameserver 192.168.123.1 private-subnet
```

After Stop and Start of instance we can test inside cirros VM:
```shell
nslookup -type=any www.google.com
```

NOTE! When running `nslookup`  with default parameters (without `-type=any`) it
prints correct answer but later reports timeout - not sure why - tcpdump did no
reveal anything incorrect.


# Resources

* https://docs.openstack.org/devstack/latest/networking.html
