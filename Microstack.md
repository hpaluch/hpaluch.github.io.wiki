# Microstack

Microstack is Snap based OpenStack distribution.

- Homepage: https://microstack.run/docs/single-node
- Source: https://opendev.org/x/microstack
- Snap page: https://snapcraft.io/microstack

> WARNING!
>
> There are currently two important things to know:
>
> 1. current version - 245 (tested on Mar 2023) does not work properly (see text below) - issues
>    with network configuration
> 1. The project is already 1 year inactive (last Snap published on 26 January 2022)
>
> If you want to use living (and working) single-node OpenStack distribution
> please follow rather [[DevStack Quick Start]]

# Setup

Currently Ubuntu 20.04 LTS or 22.04 LTS required and:
- at least 8 GB RAM (tested 32 GB) - Azure "Size" (instance type): `Standard D8s v3 (8 vcpus, 32 GiB memory)`
- the more CPU cores the better
- should support virtualisation - accessible device `/dev/kvm`
- officially 100GB of disk space (however I play with tiny instances on 32GB disk)

Theoretically the installation is very simple - by following https://microstack.run/docs/single-node - in 3 steps:

1. Install snap:
   ```bash
   $ sudo snap install microstack --beta

   microstack (beta) ussuri from Canonical✓ installed
   
   $ snap list microstack

   Name        Version  Rev  Tracking     Publisher   Notes
   microstack  ussuri   245  latest/beta  canonical✓  -
   ```

1. Initialize Microstack (you must start with Control node and can later add more Compute nodes):

   - WARNING! Before setup below,
     You should have properly working HOSTNAME and FQDN, so these commands have to work properly:
     ```bash
     ping `hostname`
     ping `hostname -f`
     ```

   ```bash
   $ sudo microstack init --auto --control

   15:00:53,807 - microstack_init - INFO - Configuring clustering ...
   15:00:54,065 - microstack_init - INFO - Setting up as a control node.
   ...
   15:08:47,570 - microstack_init - INFO - Hardware virtualization is supported - KVM will be used for Nova instances
   ...
   15:15:25,395 - microstack_init - INFO - Complete. Marked microstack as initialized!   
   ```

1. Launch instance (using unprivileged account):
   ```bash
   $ microstack launch cirros -n test
   ```
   You will receive optimistic instructions how to connect to above instance `test`, but
   it did not work in my case.

# Troubleshooting network error

In my case any attempt to launch instance (from previous chapter) results always in `ERROR` state.

We can list all instances using:
```bash
$ microstack.openstack server list

+--------------------------------------+------+--------+----------+--------+---------+
| ID                                   | Name | Status | Networks | Image  | Flavor  |
+--------------------------------------+------+--------+----------+--------+---------+
| 3d2e77cc-dc70-4eba-95bb-c271adc38ad3 | test | ERROR  |          | cirros | m1.tiny |
+--------------------------------------+------+--------+----------+--------+---------+
```

To see status detail we can use for example this command:
```bash
$ microstack.openstack server show test -f value -c fault

{'code': 500, 'created': '2023-03-28T15:16:38Z',
 'message': 'Exceeded maximum number of retries. \
  Exhausted all hosts available for retrying build \
  failures for instance 3d2e77cc-dc70-4eba-95bb-c271adc38ad3.',
 'details': 'Traceback (most recent call last):\n  \
  File "/snap/microstack/245/lib/python3.8/site-packages/nova/conductor/manager.py", line 666, \
  in build_instances\n   
  raise exception.MaxRetriesExceeded(reason=msg)\n \
  nova.exception.MaxRetriesExceeded: 
    Exceeded maximum number of retries. \
    Exhausted all hosts available for retrying build failures for instance 3d2e77cc-dc70-4eba-95bb-c271adc38ad3.\n'}
```

Not much useful, look into Nova log (Virtualisation layer in OpenStack):
```bash
$ sudo less /var/snap/microstack/common/log/nova.log

15:16:36.847 19115 ERROR nova.compute.manager \
  [req-a105d666-f109-4627-83dd-fd093e57027c fc3fbad436b84993b264462dc7c90229 \
   fcf7d172dd614e1a9bbc28a89c6f65ca - default default] 
  Instance failed network setup after 1 attempt(s): \
  nova.exception.PortBindingFailed: Binding failed for \
   port b4f4a776-76c3-4eea-8e99-4b347c958832,
  please check neutron logs for more information.
```

So now look into Neutron (Network layer in OpenStack) log:
```bash
$ sudo less /var/snap/microstack/common/log/neutron.log

15:16:35.890 16658 ERROR neutron.plugins.ml2.managers \
 [req-.. ... ... - default default] \
 Failed to bind port ... on host hp-mstack20.internal.cloudapp.net \
 for vnic_type normal using segments \
 [{'id': '30a98c0f-00d2-460c-aeba-30876fa804f9', 'network_type': 'geneve', \
 'physical_network': None, 'segmentation_id': 62667, 'network_id': '116aa85f-6066-4beb-a2d1-14e9f4a60647'}]
```

So all information we got is `Failed to bind port`, but **without reason** (NB typical OpenStack behaviour :-).

To see something useful we have to enable Neutron Debug log level:

- edit file `/var/snap/microstack/common/etc/neutron/neutron.conf.d/neutron-snap.conf` as shown
  below - replace `debug = False` with `debug = True`:
  ```diff
  diff -u /var/snap/microstack/common/etc/neutron/neutron.conf.d/neutron-snap.conf{.orig,}
  --- /var/snap/microstack/common/etc/neutron/neutron.conf.d/neutron-snap.conf.orig	2023-03-28 15:27:18.464435384 +0000
  +++ /var/snap/microstack/common/etc/neutron/neutron.conf.d/neutron-snap.conf	2023-03-28 15:27:27.684792552 +0000
  @@ -6,7 +6,7 @@
   bind_port = 9686
 
   log_file = /var/snap/microstack/common/log/neutron.log
  -debug = False
  +debug = True
 
 
   dns_domain = microstack.example.
  ```
- and restart whole Host (I tried `snap stop/start microstack` but it somehow failed) so use:
  ```bash
  # safe your work first!

  sudo init 6
  ```

- after reboot wait till CPU load goes below normal threshold using `top -c`

- try to fire-up another VM called `test2`
  ```bash
  $ microstack launch cirros -n test2

  # should apparently succeeded but we already know that it is not that case
  ```
- now look into Neutron log again:
  ```bash
  $ sudo less /var/snap/microstack/common/log/neutron.log

  15:37:24.046 6668 DEBUG neutron.plugins.ml2.drivers.ovn.mech_driver.mech_driver \
    [req-... ... ... - default default] \
    Refusing to bind port ... \
    due to no OVN chassis for host: hp-mstack20.internal.cloudapp.net \
    bind_port /snap/microstack/245/lib/python3.8/site-packages/neutron/plugins/ml2/drivers/ovn/mech_driver/mech_driver.py:877
  ```

- the above error looks like this one:
  - https://bugs.launchpad.net/openstack-ansible/+bug/1805626

- let's verify it if this is the case:
  ```bash
  $ hostname

  hp-mstack20

  $ sudo microstack.ovs-vsctl get open_vswitch . external_ids:hostname

  hp-mstack20.xxxx.frax.internal.cloudapp.net
  ```
- so it seems to be the case.

Now we need to:

1. find where is `external_ids:hostname` set to FQDN
1. fix it to set just plain HOSTNAME (without domain)

So bit of dumb grepping:
```bash
$ sudo grep -r hostname=`hostname` /var/snap/microstack/common/etc/

/var/snap/microstack/common/etc/openvswitch/conf.db:
{"_date":1680015661135,"Open_vSwitch":{"66476790-95a5-4e19-9bbe-6d4d26c83f13":\
{"external_ids":["map",[["hostname","hp-mstack20.XXXX.frax.internal.cloudapp.net"],
["rundir","/var/snap/microstack/common/run/openvswitch"],
["system-id","94037d1d-4480-4dcf-8ec7-449fee059f2e"]]]}},
"_comment":"ovs-vsctl (invoked by /bin/sh): \
 ovs-vsctl --no-wait set Open_vSwitch . external-ids:hostname=hp-mstack20.XXXXXX.frax.internal.cloudapp.net"}
```

Notice the last one `_comment` field:
```
ovs-vsctl --no-wait set Open_vSwitch . external-ids:hostname=hp-mstack20.XXXXXX.frax.internal.cloudapp.net"}
```

To make our job easier, let's download and extract Snap:
```bash
$ mkdir -p ~/snap-source

$ cd ~/snap-source

$ snap download microstack --beta

Fetching snap "microstack"
Fetching assertions for "microstack"
Install the snap with:
   snap ack microstack_245.assert
   snap install microstack_245.snap

$ mkdir u

$ cd u

$ unsquashfs ../microstack_245.snap
```

Now let's try to find what is calling OVS command:
```bash
$ fgrep -r 'Open_vSwitch . external-ids' ~/snap-source/u

~/snap-source/u/squashfs-root/usr/local/share/openvswitch/scripts/ovs-ctl:
    ovs_vsctl set Open_vSwitch . external-ids:hostname="$hn"
```

The `$hn` is set in `ovs_vsctl` as:
```bash

set_defaults () {
    SYSTEM_ID=

    FULL_HOSTNAME=yes
...
}

set_hostname () {
    # 'hostname -f' needs network connectivity to work.  So we should
    # call this only after ovs-vswitchd is running.
    if test X$FULL_HOSTNAME = Xyes; then
        hn="$(hostname -f)" || hn="$(uname -n)"
    else
        hn="$(uname -n)"
    fi
    ovs_vsctl set Open_vSwitch . external-ids:hostname="$hn"
}

start_forwarding () {
    if test X"$OVS_VSWITCHD" = Xyes; then
        do_start_forwarding || return 1
    fi
    set_hostname &
    return 0
}
case $command in
    start)
        start_ovsdb || exit 1
        start_forwarding || exit 1
        add_managers
        ;;
...
```

NOTE: Real script is here:
```
$ sudo fgrep -r FULL_HOSTNAME /snap/microstack/current/

/snap/microstack/current/usr/local/share/openvswitch/scripts/ovs-ctl:    if test X$FULL_HOSTNAME = Xyes; then
/snap/microstack/current/usr/local/share/openvswitch/scripts/ovs-ctl:    FULL_HOSTNAME=yes
```

However we are still not sure - because in comment there is also argument `--no-wait`

Trying BPF:
```bash
sudo apt-get install bpftrace bpfcc-tools
sudo /usr/sbin/execsnoop-bpfcc  -t -x
```
In another session try:

```bash
sudo systemctl restart snap.microstack.ovs-vswitchd.service
```

And watch output of `execsnoop-bpfcc`

```
IME(s) PCOMM            PID    PPID   RET ARGS
2.872   systemctl        9694   9505     0 /usr/bin/systemctl restart snap.microstack.ovs-vswitchd.service
...
5.090   snap             9762   1        0 /usr/bin/snap run microstack.ovs-vswitchd
5.108   snap             9762   1        0 /snap/snapd/current/usr/bin/snap run microstack.ovs-vswitchd
...
5.188   ovs-vswitchd     9825   9762     0 /snap/microstack/245/usr/local/sbin/ovs-vswitchd unix:/var/snap/microstack/common/run/openvswitch/db.sock -vconsole:emer -vsyslog:err -vfile:info --mlockall --no-chdir --log-file=/var/snap/microstack/common/log/openvswitch/ovs-vswitchd.log --pidfile=/var/snap/microstack/common/run/openvswitch/ovs-vswitchd.pid --detach
5.235   hostname         9840   9838     0 /usr/bin/hostname -f
5.235   cat              9839   9762     0 /snap/microstack/245/bin/cat /var/snap/microstack/common/run/openvswitch/ovsdb-server.pid
5.237   cat              9841   9762     0 /snap/microstack/245/bin/cat /proc/2128/comm
5.238   ovs-appctl       9842   9762     0 /snap/microstack/245/usr/local/bin/ovs-appctl -t ovsdb-server ovsdb-server/add-remote db:Open_vSwitch,Open_vSwitch,manager_options
# HMMMMMMM                                                                              VVVVVVVVVVVVVVVVVVVVVVVVV
5.241   ovs-vsctl        9843   9838     0 /snap/microstack/245/usr/local/bin/ovs-vsctl --no-wait set Open_vSwitch . external-ids:hostname=hp-mstack20.XXXXX.frax.internal.cloudapp.net
14.563  sh               9844   2523     0   exec /bin/sh -s unix:cmd
14.565  sh               9844   2523     0 /bin/sh -s unix:cmd
14.566  df               9845   9844     0 /snap/microstack/245/bin/df -kP /var/snap/microstack/common/lib/rabbitmq/mnesia/rabbit@hp-mstack20
```

Unfortunately somehow we can't see Parent PID 9838 (?)...

To be continued...

