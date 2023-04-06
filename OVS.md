# OVS

OVS is `Open vSwitch` - Open (Source) Software Switch.
Homepage is here: https://docs.openvswitch.org/en/latest/intro/what-is-ovs/

You can use OVS at many levels:
- as simple learning switch (like Linux Bridge)
- as locally managed switch (configuration stored in database
  called OVS-DB) with various useful features:
  - VLAN support
  - bonding (grouping more LAN adapters together for higher speed and/or
    redundancy)
  - QoS
  - various tunnels Geneve, GRE, VXLAN,...
- or more OVS managed centrally using *controller* software and
  OpenFlow protocol. This is used for advanced solutions like
  [[OVN]] or [Faucet](https://docs.openvswitch.org/en/latest/tutorials/faucet/)

# Resources

I'm currently studying this tutorial:
- https://www.cloud-native-everything.com/network-namespaces-in-5-min/
And these articles seems to be used as base for many tutorials:
- https://blog.scottlowe.org/2013/09/04/introducing-linux-network-namespaces/

# My first OVS tutorial

Here we will try to use OVS for the first time. We will create 3 logical switches (emulating isolated networks)
with Layer2 Geneve tunnel over `dc-link`:

```
+---------+              +---------+
| dc-west |              | dc-east |
+---------+              +---------+
         \                /
          \             /
            +---------+
            | dc-link |
            +---------+
```

Where:
- `dc-west` - "Data Center West" - logical OVS switch running 2 VMs (actually using Network
   namespaces to emulate them):
   - `vm1-west` - 192.168.100.1
   - `vm2-west` - 192.168.100.2
- `dc-east` - "Data Center East" - logical OVS switch running 2 VMs (actually using Network
   namespaces to emulate them):
   - `vm3-east` - 192.168.100.3
   - `vm4-east` - 192.168.100.4
- NOTE: We will use Layer 2 (Ethernet MAC addresses) tunnel to connect these two localities,
  so *they use same IP network (192.168.100.0/24)* !
- `dc-link` - logical switch emulating Internet link between those 2 "data centers". It will
  use Geneve or other tunnel to connect `dc-east` and `dc-west` networks (with same IP network!)
  `dc-link` will have 2 IPs:
  - `link1-west` - 10.200.200.1
  - `link2-east` - 10.200.200.2
  - these will be tunnel endpoints   


Requirements for tutorial:
- single Debian 11 host (or even VM is OK). I will call it `deb11-ovs`
- all traffic will use only local (internal) OVS switches.

Installing OVS:
- all commands to be run as root (Debian 10+ somehow removed `sudo` from default installation)
- ensure that your system is up-to-date:
  ```bash
  apt-get update
  apt-get dist-upgrade
  # reboot if system components were updated
  ```
- now install OVS packages:
  ```bash
  apt-get install openvswitch-switch
  ```

Now create all 3 bridges using:
```bash
ovs-vsctl add-br dc-west
ovs-vsctl add-br dc-east
ovs-vsctl add-br dc-link
```
You can imagined that those 3 bridges are 3 physical non-managed (no IP addresses) switches.

Now verify that these bridges really exist:
```bash
$ ovs-vsctl list-br

dc-east
dc-link
dc-west

$ ovs-vsctl show

56ae4467-60fe-4819-a83e-714bfa59a74b
    Bridge dc-west
        Port dc-west
            Interface dc-west
                type: internal
    Bridge dc-link
        Port dc-link
            Interface dc-link
                type: internal
    Bridge dc-east
        Port dc-east
            Interface dc-east
                type: internal
    ovs_version: "2.15.0"
```

Now reboot system using `init 6` and verify with same commands
that bridges still exist.
Commands output should be same. This is different behaviour from typical network
configuration - we define OVS items only once and they are stored into
database OVS-DB that normally persists across reboot.

Now we will create namespaces `vm1-west` and `vm2-west` to emulate
virtual machines connected to `dc-west` switch:

```bash
$ ip netns add vm1-west

$ ip netns add vm2-west

$ ip netns list

vm2-west
vm1-west
```

Now we will create LAN interface for `vm1-west`, connect it to switch `dc-west` and configure
IP address and Netmask:

```bash
# create internal Port/device (socket in switch) 
ovs-vsctl add-port dc-west vm1eth -- set interface vm1eth type=internal
# move it to namesapce
ip link set dev vm1eth netns vm1-west
# configure IP Address and netmask
ip netns exec vm1-west ip addr add 192.168.100.1/24 dev vm1eth

# verifying settings:
ip netns exec vm1-west ip l

1: lo: <LOOPBACK> mtu 65536 qdisc noop state DOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
7: vm1eth: <BROADCAST,MULTICAST> mtu 1500 qdisc noop state DOWN mode DEFAULT group default qlen 1000
    link/ether ea:1e:e8:88:a8:fe brd ff:ff:ff:ff:ff:ff

ip netns exec vm1-west ip a

1: lo: <LOOPBACK> mtu 65536 qdisc noop state DOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
7: vm1eth: <BROADCAST,MULTICAST> mtu 1500 qdisc noop state DOWN group default qlen 1000
    link/ether ea:1e:e8:88:a8:fe brd ff:ff:ff:ff:ff:ff
    inet 192.168.100.1/24 scope global vm1eth
       valid_lft forever preferred_lft forever
```




# TODO - template from blog.scottlowe.org/
ovs-vsctl add-port br0 tep0 -- set interface tep0 type=internal
ip link add veth0 type veth peer name veth1 netns blue
ip link set dev <device> netns <namespace>
ip link set veth1 netns red
ip netns exec red ip addr add 10.1.2.1/24 dev veth1
ip netns exec red ip link set veth1 up
```

Resources used for tutorial:
- https://blog.scottlowe.org/2013/09/04/introducing-linux-network-namespaces/
- https://blog.scottlowe.org/2013/09/09/namespaces-vlans-open-vswitch-and-gre-tunnels/
- https://blog.scottlowe.org/2013/05/07/using-gre-tunnels-with-open-vswitch/

  

