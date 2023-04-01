# DevStack Quick start

> WARNING!
>
> DevSTack is very demanding - it installs everything from source,
> which costs lot of download bandwidth and time.
>
> > Additionally (2023) default setup requires CPU Nehalem or better
> > with `ssse3` and other stuff:
> > - https://lists.openstack.org/pipermail/openstack-discuss/2020-September/017269.html
> > see text below (variables `LIBVIRT_CPU_MODEL` and `LIBVIRT_CPU_MODE`
> > for workaround)
> > See this commit: https://opendev.org/openstack/devstack/commit/e06d954229fc4fca827105f5bb0809a19075d590
> > That change of default setting was caused by RedHat - building core libraries for
> > new CPUs to boost Server sales and increase e-waste production...
>
> But on PLUS side it does not use Containers !!! (which is plague of this century).
>
> Also if the `stack.sh` script crashes (typically on network configuration) there
> is no short way to fix problem and to resume installation from that point.
> You just can run `stack.sh` which will again install everything from source,
> recreate and configure database - which is very time consuming...
>
> Thus I currently strongly recommend to use Disposable cloud (example provided
> for Azure) where network bandwidth and CPU usage is not constrained).
> Or use binary distribution - see [[PackStack Quick Start]] 

[DevStack][devstack-docs] is set of scripts that quickly installs
[OpenStack][openstack] in single VM - which is perfect for evaluation
and testing. [OpenStack][openstack] is open source cloud implementation (it
attempts to mimic AWS EC2 and other services where possible).


# Setup

In this world everything is in flux, so we can simply try latest and greatest
by following: https://docs.openstack.org/devstack/latest/

Because OpenDev (that is backing OpenStack) uses mostly Ubuntu for their infrastructure
and development I strongly recommend to use also Ubuntu for DevStack. If you are
adventurous you can look for supported distros in `stack.sh` script using:
```bash
$ fgrep SUPPORTED_DISTROS= stack.sh 

#was: SUPPORTED_DISTROS="bullseye|focal|jammy|f35|opensuse-15.2|opensuse-tumbleweed|rhel8|rhel9"
#now: SUPPORTED_DISTROS="bullseye|focal|jammy|f36|opensuse-15.2|opensuse-tumbleweed|rhel8|rhel9|openEuler-22.03"
```

Because of lot of downloads and CPU demand I strongly recommend to test DevStack in 
disposable Public Cloud, where network Ingress is (mostly) free unless you are hooked
by "improper" Ubuntu setup in AWS (where repository is often in different AZ than your VM and
thus Jeff will happily bill your package downloads as intra-AZ network traffic).

Here is example script `create_vm_for_devstack.sh` that
I use to spin Azure VM using `Azure Bash` Web shell. You need to customize at least:
- `subnet=....` - replace with your Virtual Net and Subnet (setting up it is beyond scope of this
  article)
- `ssh_key_path=...` - path to your SSH Key Pair
- `shutdown_email=...` - automatic shutdown e-mail notification
- NOTE: VM definitely should support nested virtualization (`/dev/kvm` device must exist inside VM).
```bash
#!/bin/bash
set -euo pipefail
# Your SubNet ID
subnet=/subscriptions/xxxx/resourceGroups/VpnGatewayRG101/providers/Microsoft.Network/virtualNetworks/VNet101/subnets/FrontEnd 
ssh_key_path=`pwd`/hp_vm2.pub 
shutdown_email='your-email@example.com'

rg=DevStackRG
loc=germanywestcentral
vm=hp-devstack
IP=$vm-ip
opts="-o table"
# URN from command:
# az vm image list --all -l germanywestcentral -f 0001-com-ubuntu-server-jammy -p canonical -s 22_04-lts-gen2 -o table
image=Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest

set -x
az group create -l $loc -n $rg $opts
az network public-ip create -g $rg -l $loc --name $IP --sku Basic $opts
az vm create -g $rg -l $loc \
    --image $image  \
    --nsg-rule NONE \
    --subnet $subnet \
    --public-ip-address "$IP" --public-ip-sku Basic \
    --storage-sku Premium_LRS \
    --size Standard_D8s_v3 \
    --os-disk-size-gb 128 \
    --ssh-key-values $ssh_key_path \
    --admin-username azureuser \
    -n $vm $opts
az vm auto-shutdown -g $rg -n $vm --time 2100 --email "$shutdown_email" $opts
set +x
cat <<EOF
You may access this VM in 2 ways:
1. using Azure VPN Gateway 
2. Using Public IP - in such case you need to add appropriate
   SSH allow in rule to NSG rules of this created VM
EOF
exit 0
```

Once you spinup above VM you can login as SSH user `azureuser` with specified private
key and continue using:
- https://docs.openstack.org/devstack/latest/

Here is brief overview:

* at first install git (should be there):

  ```bash
  sudo apt-get install git tmux
  ```
* clone Openstack project 
  ```bash
  mkdir ~/projects
  cd ~/projects
  git clone https://opendev.org/openstack/devstack
  cd devstack
  ```
* here is version I tested:
  ```bash
  $ git branch -v
  
  * master b10c0602 Merge "Add config options for cinder nfs backend"
  ```
* now create custom `local.conf` (in `~/projects/devstack` directory) with contents:

  ```ini
  [[local|localrc]]
  ADMIN_PASSWORD=Secret123
  DATABASE_PASSWORD=$ADMIN_PASSWORD
  RABBIT_PASSWORD=$ADMIN_PASSWORD
  SERVICE_PASSWORD=$ADMIN_PASSWORD
  VERBOSE=true
  ```
* If you have old CPU (older then "Nehalem") you need to override
  CPU type, otherwise Nova will refuse to use this host for
  virtualization and DevStack setup will fail. Append to `local.conf`:
  ```ini
  LIBVIRT_CPU_MODE=custom
  LIBVIRT_CPU_MODEL=kvm64
  ```
  See https://wiki.openstack.org/wiki/LibvirtXMLCPUModel for details.
  You can find required CPU capabilities under 
  `/usr/share/libvirt/cpu_map/` (under Ubuntu 22.04 host). Look into
  `/usr/share/libvirt/cpu_map/x86_Nehalem.xml` for defautl `Nehalem` CPU
  model

* now I strongly recommend to run `tmux` session so the installation will
  not be interrupted if your SSH connection to VM suddenly drops...

* and finally run:

  ```bash
  ./stack.sh
  ```

In my case (both Azure VM and old bare metal AMD 2 core machine) everything went smoothly and saw output like:
```
his is your host IP address: 192.168.0.51
This is your host IPv6 address: 2a02:d8a0:a:1c29:6250:40ff:fe30:2010
Horizon is now available at http://192.168.0.51/dashboard
Keystone is serving at http://192.168.0.51/identity/
The default users are: admin and demo
The password: Secret123

Services are running under systemd unit files.
For more information see: 
https://docs.openstack.org/devstack/latest/systemd.html

DevStack Version: 2023.2
Change: b10c06027273d125f2b8cd14d4b19737dfb94b94 Merge "Add config options for cinder nfs backend" 2023-03-27 14:20:04 +0000
OS Version: Ubuntu 22.04 jammy

2023-04-01 08:20:47.487 | stack.sh completed in 3411 seconds.

# This time is for old AMD 2 core machine on Btrfs:
real    56m51.918s
```

To test it - try admin user:
```bash
$ source openrc admin

WARNING: setting legacy OS_TENANT_NAME to support cli tools.

$ openstack project list

+----------------------------------+--------------------+
| 2659ce1726e5421590678823c176d9d6 | service            |
| 399bbd9b3faa48a7946077cc03b9dd44 | demo               |
| 510ba5460e7e46cda47eb8129defc4da | admin              |
| 69e652e5921f4ca4a80ce9235bc1957b | alt_demo           |
| 6ac85cd5bf964dd99e282a9203355d1b | invisible_to_admin |
+----------------------------------+--------------------+

$ openstack user list

+----------------------------------+-----------------+
| ID                               | Name            |
+----------------------------------+-----------------+
| 3753443c8620420b8581606c11800906 | admin           |
| 9102b5cabe3e47958eccf96fa27c2008 | demo            |
| 1a2fc3dbd71641a381ac30115a3bc820 | demo_reader     |
| 853e3c5a6d79431387a57b0667f7318b | alt_demo        |
| 45c2ea8ef2224a558ba216a3d1ac93f5 | alt_demo_member |
| c3ba3adcb4a84c4589973e995e80352a | alt_demo_reader |
| 0cf42a048a054d20a75e346d0dd1b3f9 | system_member   |
| dee0578f456a4090b03a799303b74bb4 | system_reader   |
| c2b26c086a884e72aceb2aa37c519b99 | nova            |
| 8bf6a427691d42b598acda57b13c7139 | glance          |
| 5cc6464d32904cfc904d8a96fbe6ce73 | cinder          |
| 1a9314b2874f4b6797425e964bf766ab | neutron         |
| f5248f0f39d944d1a0024baa3e8b4a2d | placement       |
+----------------------------------+-----------------+

$ openstack hypervisor list

+--------------------------------------+-------------------------+-----------------+--------------+-------+
| ID                                   | Hypervisor Hostname     | Hypervisor Type | Host IP      | State |
+--------------------------------------+-------------------------+-----------------+--------------+-------+
| eedee772-e592-430a-bca3-f427460263bd | x2-DEVSTACK.example.com | QEMU            | 192.168.0.51 | up    |
+--------------------------------------+-------------------------+-----------------+--------------+-------+
```

To see network list with details try
- command:
  ```bash
  openstack network list --long -f yaml
  ```
- output:
  ```yaml
  - Availability Zones: []
    ID: 957a08d8-023d-4a82-a69a-f4c54e6b0b95
    Name: private
    Network Type: geneve
    Project: 399bbd9b3faa48a7946077cc03b9dd44
    Router Type: false
    Shared: false
    State: true
    Status: ACTIVE
    Subnets:
    - 31f77e76-4aa9-4046-bfcd-568f95948028
    - f9e0647b-00b3-448e-98db-6e1da71ca691
    Tags: []
  - Availability Zones: []
    ID: a7cadd8b-a0de-43db-a92a-e85fb2e36865
    Name: public
    Network Type: flat
    Project: 510ba5460e7e46cda47eb8129defc4da
    Router Type: true
    Shared: false
    State: true
    Status: ACTIVE
    Subnets:
    - c0943a8e-4df4-4384-a2ed-df2b2bf7e9fb
    - fbbaab90-e12a-4730-883d-b754bc47e04b
    Tags: []
  - Availability Zones: []
    ID: c9debcc0-60ec-4e9d-b75b-1eef7b4ca542
    Name: shared
    Network Type: geneve
    Project: 510ba5460e7e46cda47eb8129defc4da
    Router Type: false
    Shared: true
    State: true
    Status: ACTIVE
    Subnets:
    - 087a08b1-0d88-4aa4-b817-a4836168d7bf
    Tags: []
  ```
- we can see 3 networks of 2 types:
  1. name `private`, type of `geneve` (Overlay for VMs, they see flat network
     over all hypervisors, even when those hypervisors run on different nodes)
  1. name `public` of type `flat` (normally "real" network but not in my case)
  1. name `shared` of type `geneve` (again Overlay for VMs)
- normally you can assign only `geneve` network to VMs (trying to assign
  `public` network will cause error on VM creation):
   ```
   aborted: Failed to allocate the network(s), not rescheduling
   ```

## How to run 1st VM

To run VM we need at least:
* Disk Image
* Flavor
* SSH KeyPair (recommended)
* Network (recommended to be useful)
* Network Security Group (recommended)

> WARNING! 
>
> The steps outline below are a bit hackish. You can rather try this tutorial
> for latest DevSteck with OVN layer:
> - https://docs.openstack.org/neutron/latest/contributor/testing/ml2_ovn_devstack.html

We will try it as `demo` user and `demo` tenant (project).
At first setup credentials using:
```bash
source ~/projects/devstack/openrc demo demo
```

Let's verify that there is suitable network/subnet:
```bash
$ openstack subnet list

+--------------------------------------+---------------------+--------------------------------------+---------------------+
| ID                                   | Name                | Network                              | Subnet              |
+--------------------------------------+---------------------+--------------------------------------+---------------------+
| 087a08b1-0d88-4aa4-b817-a4836168d7bf | shared-subnet       | c9debcc0-60ec-4e9d-b75b-1eef7b4ca542 | 192.168.233.0/24    |
| 31f77e76-4aa9-4046-bfcd-568f95948028 | private-subnet      | 957a08d8-023d-4a82-a69a-f4c54e6b0b95 | 10.0.0.0/26         |
| f9e0647b-00b3-448e-98db-6e1da71ca691 | ipv6-private-subnet | 957a08d8-023d-4a82-a69a-f4c54e6b0b95 | fd4f:31da:92a0::/64 |
+--------------------------------------+---------------------+--------------------------------------+---------------------+
```

Now we need at least one disk image:
```bash
$ openstack image list

+--------------------------------------+--------------------------+--------+
| ID                                   | Name                     | Status |
+--------------------------------------+--------------------------+--------+
| 09759612-cde6-426b-8dd4-2950616c8d55 | cirros-0.5.2-x86_64-disk | active |
+--------------------------------------+--------------------------+--------+
```

Now we need at least 1 flavor:
```bash
$ openstack flavor list

+----+-----------+-------+------+-----------+-------+-----------+
| ID | Name      |   RAM | Disk | Ephemeral | VCPUs | Is Public |
+----+-----------+-------+------+-----------+-------+-----------+
| 1  | m1.tiny   |   512 |    1 |         0 |     1 | True      |
| 2  | m1.small  |  2048 |   20 |         0 |     1 | True      |
| 3  | m1.medium |  4096 |   40 |         0 |     2 | True      |
| 4  | m1.large  |  8192 |   80 |         0 |     4 | True      |
| 42 | m1.nano   |   128 |    1 |         0 |     1 | True      |
| 5  | m1.xlarge | 16384 |  160 |         0 |     8 | True      |
| 84 | m1.micro  |   192 |    1 |         0 |     1 | True      |
| c1 | cirros256 |   256 |    1 |         0 |     1 | True      |
| d1 | ds512M    |   512 |    5 |         0 |     1 | True      |
| d2 | ds1G      |  1024 |   10 |         0 |     1 | True      |
| d3 | ds2G      |  2048 |   10 |         0 |     2 | True      |
| d4 | ds4G      |  4096 |   20 |         0 |     4 | True      |
+----+-----------+-------+------+-----------+-------+-----------+
```
Normally we need SSH keypair to log to VM, but such VM must support
`cloud-init` to setup target user and add public key to it. If I remember
correctly - this is not case of `cirros` OS that has hardcoded login.

So now we will create our first OpenStack VM with cirros image, let's try:
```bash
openstack server create --flavor cirros256 --image cirros-0.5.2-x86_64-disk \
    --network private cirros-1
```

Wait until VM is in status ACTIVE
```bash
openstack server list -f yaml
```
- output:
  ```yaml
  - Flavor: cirros256
    ID: e2aa2e8b-d7c2-49cf-a159-311a44e397a3
    Image: cirros-0.5.2-x86_64-disk
    Name: cirros-1
    Networks:
      private:
      - 10.0.0.13
      - fd4f:31da:92a0:0:f816:3eff:fece:ec1a
    Status: ACTIVE
  ```

To view console messages try:
```bash
$ openstack console log show cirros-1


...
[   12.102833] EXT4-fs (vda1): re-mounted. Opts: (null)
[   18.913541] EXT4-fs (vda1): resizing filesystem from 25600 to 259835 blocks
[   18.929610] EXT4-fs (vda1): resized filesystem to 259835
### tail -n 25 /var/log/messages
tail: can't open '/var/log/messages': No such file or directory
tail: no files
############ debug end   ##############
  ____               ____  ____
 / __/ __ ____ ____ / __ \/ __/
/ /__ / // __// __// /_/ /\ \ 
\___//_//_/  /_/   \____/___/ 
   http://cirros-cloud.net


login as 'cirros' user. default password: 'gocubsgo'. use 'sudo' for root.
cirros-1 login: 
```

To login via console you can show vnc URL:
```bash
$ openstack console url show cirros-1

+----------+---------------------------------------------------------------------------------------------+
| Field    | Value                                                                                       |
+----------+---------------------------------------------------------------------------------------------+
| protocol | vnc                                                                                         |
| type     | novnc                                                                                       |
| url      | http://192.168.0.51:6080/vnc_lite.html?path=%3Ftoken%3D7e2641e0-ba7e-4e94-a674-22379f340b95 |
+----------+---------------------------------------------------------------------------------------------+
```
The URL should work in any modern browser as long as that target IP is reachable

If that network is not reachable (Azure VM without VPN) you can add right tunnel to your SSH config:
```
# ~/.ssh/config for tunneling web VNC:
Host az-devstack
     HostName PUBLIC_IP_OF_AZURE_VM
     HostKeyAlias az-devstack
     User azureuser
     IdentityFile ~/.ssh/keys/hp2_key
     IdentitiesOnly yes
     # VNC console - use IP and port from `console show url`
     LocalForward 6080 10.101.0.5:6080
```
Then SSH to your remote VM and paste above `url` to browser, however change
IP address in URL (here `10.101.0.5`) to `127.0.0.1`, for example:
```
http://127.0.0.1:6080/vnc_lite.html?path=%3Ftoken%3Df5650d01-4cd9-4aa2-8e37-29a61899f70a
```

NOTE: TO access VM over IP you have to define permissible security Group. TODO

WARNING! So far I found no way to access Internet from those VMs.
- using `private` and `shared` network not access
- using `public` - VM creation failed with
  ```
  Build of instance cd025a9c-5066-4878-b699-1ae46e057d52 aborted: Failed
      to allocate the network(s), not rescheduling.
  ```
## Trying to understand OVN

OpenStack network is subject of change so it is difficult to learn:

- first there was only `flat` network directly provided by Nova (hypervisor) layer,
  later known as "Nova/legacy network".
- later there was created Quantum then renamed to Neutron with its own network and agents
- Neutron started to use OVS (Open Virtual Switch)
- however now Neutron is redesigned to use OVN as top layer over OVS.

Please see wiki page [[OVN]] dedicated for OVN. Here are just few random commands:

Useful resources
- Next steps after devstack setup - please note that some things
  are already setup by Tempest component in OS layer:
  - https://docs.openstack.org/neutron/latest/contributor/testing/ml2_ovn_devstack.html

So start as `demo` project in `demo` tenant as `admin` user (create by Tempest):
```bash
source ~/projects/devstack/openrc
```

List networks with:
```bash
$ openstack network list --fit-width

+--------------------------------------+---------+----------------------------------------------+
| ID                                   | Name    | Subnets                                      |
+--------------------------------------+---------+----------------------------------------------+
| 957a08d8-023d-4a82-a69a-f4c54e6b0b95 | private | 31f77e76-4aa9-4046-bfcd-568f95948028,        |
|                                      |         | f9e0647b-00b3-448e-98db-6e1da71ca691         |
| a7cadd8b-a0de-43db-a92a-e85fb2e36865 | public  | c0943a8e-4df4-4384-a2ed-df2b2bf7e9fb,        |
|                                      |         | fbbaab90-e12a-4730-883d-b754bc47e04b         |
| c9debcc0-60ec-4e9d-b75b-1eef7b4ca542 | shared  | 087a08b1-0d88-4aa4-b817-a4836168d7bf         |
+--------------------------------------+---------+----------------------------------------------+
```
NOTE: unlike above guide there is additional `shared` network.

Now list logical (=Software) switches (LS) using:
```bash
$sudo ovn-nbctl ls-list 

847ee08c-7eac-48ff-b954-e1019fd34c52 (neutron-957a08d8-023d-4a82-a69a-f4c54e6b0b95)
2bfd05a1-2977-45fe-953d-924fec142f9e (neutron-a7cadd8b-a0de-43db-a92a-e85fb2e36865)
5ea7de91-eacd-45b1-978b-b26494ea4d27 (neutron-c9debcc0-60ec-4e9d-b75b-1eef7b4ca542)
```

Now list ports for specified switch:
- for `private` switch:
  ```bash
  $ sudo ovn-nbctl show 847ee08c-7eac-48ff-b954-e1019fd34c52 

  switch 847ee08c-7eac-48ff-b954-e1019fd34c52 (neutron-957a08d8-023d-4a82-a69a-f4c54e6b0b95) (aka private)
      port 94d25465-e565-42a1-b460-f6f76e25ac5d
          type: router
          router-port: lrp-94d25465-e565-42a1-b460-f6f76e25ac5d
      port 90b1e1e7-97ba-4f25-b409-86859f01d55f
          type: localport
          addresses: ["fa:16:3e:7e:40:f8 10.0.0.2 fd4f:31da:92a0:0:f816:3eff:fe7e:40f8"]
      port 6791c631-89a6-41e0-b1d0-446fc53b58ce
          type: router
          router-port: lrp-6791c631-89a6-41e0-b1d0-446fc53b58ce
      port 41d70e44-9cef-4d6c-add3-8d27a9ad783d
          addresses: ["fa:16:3e:ce:ec:1a 10.0.0.13 fd4f:31da:92a0:0:f816:3eff:fece:ec1a"]
  ```
- for `public` switch:
  ```bash
  $ sudo ovn-nbctl show 2bfd05a1-2977-45fe-953d-924fec142f9e

  switch 2bfd05a1-2977-45fe-953d-924fec142f9e (neutron-a7cadd8b-a0de-43db-a92a-e85fb2e36865) (aka public)
      port provnet-e24e5763-afaf-4bd4-ac95-33cadac75623
          type: localnet
          addresses: ["unknown"]
      port 73882136-9ead-473d-82f9-392937ef72e9
          type: router
          router-port: lrp-73882136-9ead-473d-82f9-392937ef72e9
      port 8bf6518c-c3bb-4289-978b-830c9a60d844
          type: localport
          addresses: ["fa:16:3e:2f:04:c0"]
  ```
- for `shared` switch:
  ```bash
  $ sudo ovn-nbctl show 5ea7de91-eacd-45b1-978b-b26494ea4d27

  switch 5ea7de91-eacd-45b1-978b-b26494ea4d27 (neutron-c9debcc0-60ec-4e9d-b75b-1eef7b4ca542) (aka shared)
      port 12f86248-e2cf-4ac8-9dbb-b0a34120a60c
          addresses: ["fa:16:3e:fd:62:00 192.168.233.161"]
      port 7b6880b6-8bb4-4022-b4d7-ecd6b43335c5
          type: localport
          addresses: ["fa:16:3e:08:1c:17 192.168.233.2"]
  ```

Now list Logical Routers (LR):
```bash
$ sudo ovn-nbctl lr-list

95aef87d-9352-4452-9b71-3601c72068c4 (neutron-d4593f5b-d70b-4ad6-8620-3aa6925e24e5)
```
- to see detail of above logical router you can try:
  ```bash
  $ sudo ovn-nbctl show 95aef87d-9352-4452-9b71-3601c72068c4

  router 95aef87d-9352-4452-9b71-3601c72068c4 (neutron-d4593f5b-d70b-4ad6-8620-3aa6925e24e5) (aka router1)
      port lrp-94d25465-e565-42a1-b460-f6f76e25ac5d
          mac: "fa:16:3e:bb:00:95"
          networks: ["10.0.0.1/26"]
      port lrp-6791c631-89a6-41e0-b1d0-446fc53b58ce
          mac: "fa:16:3e:b3:36:59"
          networks: ["fd4f:31da:92a0::1/64"]
      port lrp-73882136-9ead-473d-82f9-392937ef72e9
          mac: "fa:16:3e:f3:bb:04"
          networks: ["172.24.4.26/24", "2001:db8::1/64"]
          gateway chassis: [fd24ec5d-c0dd-4bd7-a342-14d2ef021cae]
      nat c134523d-3d34-4aef-8860-ec8093c539f7
          external ip: "172.24.4.26"
          logical ip: "10.0.0.0/26"
          type: "snat"
  ```

Seeing ports of started VM.
- now start some VM, in my case I can already start:
  ```bash
  $ openstack server list  --fit-width
  
  +---------------------+---------------+---------+---------------------+---------------------+-----------+
  | ID                  | Name          | Status  | Networks            | Image               | Flavor    |
  +---------------------+---------------+---------+---------------------+---------------------+-----------+
  | cd025a9c-5066-4878- | cirros-public | ERROR   |                     | cirros-0.5.2-       | cirros256 |
  | b699-1ae46e057d52   |               |         |                     | x86_64-disk         |           |
  | 8abc8093-ab39-48aa- | cirros-shared | SHUTOFF | shared=192.168.233. | cirros-0.5.2-       | cirros256 |
  | 8206-cb7427d8e38b   |               |         | 161                 | x86_64-disk         |           |
  | e2aa2e8b-d7c2-49cf- | cirros-1      | SHUTOFF | private=10.0.0.13,  | cirros-0.5.2-       | cirros256 |
  | a159-311a44e397a3   |               |         | fd4f:31da:92a0:0:f8 | x86_64-disk         |           |
  |                     |               |         | 16:3eff:fece:ec1a   |                     |           |
  +---------------------+---------------+---------+---------------------+---------------------+-----------+
  
  $ openstack server start cirros-1
  ```
- wait until VM starts (for exmaple by polling `openstack server list` command
- and let's look - there should be new port in `private` switch:
  ```bash
  $ sudo ovn-nbctl show 847ee08c-7eac-48ff-b954-e1019fd34c52

  ...
  switch 847ee08c-7eac-48ff-b954-e1019fd34c52 (neutron-957a08d8-023d-4a82-a69a-f4c54e6b0b95) (aka private)
     port 41d70e44-9cef-4d6c-add3-8d27a9ad783d
          addresses: ["fa:16:3e:ce:ec:1a 10.0.0.13 fd4f:31da:92a0:0:f816:3eff:fece:ec1a"]
  ```
- notice new port with assigned MAC addres and both IPv4 and IPv6 address.


## Resources

Not sure why, but official docs are missing quick-start:
- https://docs.openstack.org/devstack/latest/guides.html

Some outdated info on Neutron:
- https://docs.openstack.org/devstack/latest/guides/neutron.html


* Very good guide (from archive.org)
  - https://web.archive.org/web/20190819054107/http://www.netlabsug.org/documentum/Openstack-Laboratory-Guide_v5.0.1-Pike-Release.pdf
* [[OVN]]

[openstack-rels]: https://releases.openstack.org/
[openstack]: https://www.openstack.org/
[devstack-docs]: https://docs.openstack.org/devstack/latest/
[devstack-docs-victoria]: https://docs.openstack.org/devstack/victoria/

