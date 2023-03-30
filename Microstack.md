# Microstack

Microstack is Snap based OpenStack distribution.

- Homepage: https://microstack.run/docs/single-node
- Source: https://opendev.org/x/microstack
- Snap page: https://snapcraft.io/microstack

> WARNING!
>
> There are currently two important things to know:
>
> 1. current version - 245 (tested on Mar 2023) has several issues (see Troubleshooting)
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
     Be sure that Request FQDN matches Response FQDN:
     ```
     $ ping `hostname`

     #    vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv - forward FQDN
     PING hp-mstack20.internal.cloudapp.net (10.101.0.5) 56(84) bytes of data.
     #             vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv - reverse FQDN - must MATCH!
     64 bytes from hp-mstack20.internal.cloudapp.net (10.101.0.5): icmp_seq=1 ttl=64 time=0.017 ms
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

# Troubleshooting

## Setup error on Neutron

On bare-metal machine (2 cores, 8GB RAM, 100GB disk) I got this error
on setup:
```bash
2023-03-30 06:01:57,517 - microstack_init - INFO - Configuring Neutron
Waiting for 192.168.0.51:9696
Traceback (most recent call last):
  File "/snap/microstack/245/bin/microstack", line 11, in <module>
    load_entry_point('microstack==0.0.1', 'console_scripts', 'microstack')()
  File "/snap/microstack/245/lib/python3.8/site-packages/microstack/main.py", line 44, in main
    cmd()
  File "/snap/microstack/245/lib/python3.8/site-packages/init/main.py", line 60, in wrapper
    return func(*args, **kwargs)
  File "/snap/microstack/245/lib/python3.8/site-packages/init/main.py", line 228, in init
    question.ask()
  File "/snap/microstack/245/lib/python3.8/site-packages/init/questions/question.py", line 210, in ask
    self.yes(awr)
  File "/snap/microstack/245/lib/python3.8/site-packages/init/questions/__init__.py", line 887, in yes
    check('openstack', 'network', 'create', 'test')
  File "/snap/microstack/245/lib/python3.8/site-packages/init/shell.py", line 69, in check
    raise subprocess.CalledProcessError(proc.returncode, " ".join(args))
subprocess.CalledProcessError: Command 'openstack network create test' returned non-zero exit status 1.
```

To fix this error we have to increase random `sleep(5)` to `sleep(50)` in Python code:
```bash
sudo snap remove --purge microstack

mkdir ~/snap-repo
cd ~/snap-repo
snap download microstack --beta
mkdir ~/snap-tree
cd ~/snap-tree
sudo unsquashfs ../snap-repo/microstack_245.snap 

# edit files
sudo vim ./squashfs-root/lib/python3.8/site-packages/init/questions/__init__.py
```
Replace both sleeps (otherwise Compute node configuration will fail):
```diff
diff -u ~/questions-init.py ./squashfs-root/lib/python3.8/site-packages/init/questions/__init__.py
--- /home/ansible/questions-init.py	2023-03-30 06:51:12.410802382 +0000
+++ ./squashfs-root/lib/python3.8/site-packages/init/questions/__init__.py	2023-03-30 08:26:42.342265206 +0000
@@ -739,7 +739,7 @@
 
         nc_wait(_env['compute_ip'], '8774')
 
-        sleep(5)  # TODO: log_wait
+        sleep(55)  # TODO: log_wait
 
         if not call('openstack', 'service', 'show', 'compute'):
             check('openstack', 'service', 'create', '--name', 'nova',
@@ -881,7 +881,7 @@
 
         nc_wait(_env['control_ip'], '9696')
 
-        sleep(5)  # TODO: log_wait
+        sleep(50)  # TODO: log_wait
 
         if not call('openstack', 'network', 'show', 'test'):
             check('openstack', 'network', 'create', 'test')
```
And try again
```bash
# try this bind-mounted version of snap
sudo snap try ~/snap-tree/squashfs-root/
# note that version is not "245" anymore but "x1"
snap list microstack

  Name        Version  Rev  Tracking  Publisher  Notes
  microstack  ussuri   x1   -         -          try

# again setup Microstack
sudo microstack init --auto --control
```
Now Neutron configuration should proceed without error(!)


## Azure - Troubleshooting network error

By default Azure has inconsistent FQDN:
- request FQDN contains additional `ID.zone`  prefix (`XXXXXXXX.frac` in my case)
- but reverse DNS record is without it:

```bash
$ ping `hostname`
 
#    vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv
PING hp-mstack20.XXXXXXXX.frax.internal.cloudapp.net (10.101.0.5) 56(84) bytes of data.
# reverse PTR vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv - MISMATCH!!!
64 bytes from hp-mstack20.internal.cloudapp.net (10.101.0.5): icmp_seq=1 ttl=64 time=0.024 ms
```

To make consistent FQDN I have to put reveres lookup FQDN `hp-mstack20.internal.cloudapp.net` into:
- `/etc/systemd/resolved.conf`
  ```ini
  Domains=internal.cloudapp.net
  ```
- `/etc/netplan/50-cloud-init.yaml` - added `use-domains: false`:
  ```yaml
  network:
    ethernets:
        eth0:
            dhcp4: true
            dhcp4-overrides:
                route-metric: 100
                use-domains: false
            dhcp6: false
            match:
                driver: hv_netvsc
                macaddress: xx:xx:xx:xx:xx:xx
            set-name: eth0
    version: 2
  ```
- test it:
  ```bash
  sudo netplan generate
  sudo netplan try
  ```
- to disable override on reboot (from cloud-init) we have to follow instructions:
  ```bash
  echo 'network: {config: disabled}' | sudo tee -a /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
  ```
- and try reboot:
  ```bash
  sudo init 6
  ```
- after reboot verify that `ping hostname` returns same FQDN for both request and response:
  ```bash
  $ ping `hostname`

  PING hp-mstack20.internal.cloudapp.net (10.101.0.5) 56(84) bytes of data.
  64 bytes from hp-mstack20.internal.cloudapp.net (10.101.0.5): icmp_seq=1 ttl=64 time=0.017 ms
  ```

Now you should have completely remove Microstack:
```bash
sudo snap remove --purge microstack
```
And repeat all installation steps. This shoudl fix the problem and you should be able
to launch VM without error.


