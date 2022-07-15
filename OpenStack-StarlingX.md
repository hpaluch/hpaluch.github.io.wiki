# OpenStack StarlingX

StarlingX is packaged OpenStack with few additions
(Ceph FS, Armada Package Manager and few others) designed
for so called "Edge Cloud".

To quote https://docs.starlingx.io/
> StarlingX is a fully integrated edge cloud software stack
> that provides everything needed to deploy an edge cloud on one, two, or up to 100 servers.

Edge means that every Location (for example company branch office)
has 1 or few local servers that has
installed fully autonomous OpenStack (and few other components) for 
reliable and low latency computing (meaning: be independent of Internet
connection to external Cloud).

Please note that such _Production_ server(s) should have at least 32GB RAM and 500GB SSD
disk space as can be found on:
- https://docs.starlingx.io/planning/openstack/hardware-requirements.html


However for test we may try nested VM using Libvirt.

= Setup

We will try nested VM using Libvirt. There is official
installation guide on:
- https://docs.starlingx.io/deploy_install_guides/r6_release/virtual/aio_simplex.html
that we will mostly follow.

I will use Ubuntu 20.04 LTS in Azure.
- here below is example script `create_vm_ubuntu_for_stx.sh` that will
  create such VM in Azure Bash Shell
  - NOTE VM should support nested virtualization - for example `Standard_E2s_v3` size.
- you have to update at least these variables before running this script:
  - `subnet=xxxxx` to point to your Subnet in your Virtual Net (vNet)
  - `ssh_key_path=`pwd`/hp_vm2.pub` to point to your SSH public key
    that you will use to connect to VM
- here is that Azure Bash script:

```bash
#!/bin/bash

set -ue -o pipefail
# Your SubNet ID
subnet=/subscriptions/xxx/resourceGroups/VpnGatewayRG101/providers/Microsoft.Network/virtualNetworks/VNet101/subnets/FrontEnd 
ssh_key_path=`pwd`/hp_vm2.pub 

rg=OsStxRG
loc=germanywestcentral
vm=openstack-stx
IP=$vm-ip
opts="-o table"
# URN from command:
# az vm image list --all -l germanywestcentral -f 0001-com-ubuntu-server-focal -p canonical -s 20_04-lts-gen2 -o table 
image=Canonical:0001-com-ubuntu-server-focal:20_04-lts-gen2:latest

set -x
az group create -l $loc -n $rg $opts
az network public-ip create -g $rg -l $loc --name $IP --sku Basic $opts
az vm create -g $rg -l $loc \
    --image $image  \
    --nsg-rule NONE \
    --subnet $subnet \
    --public-ip-address "$IP" \
    --storage-sku Premium_LRS \
    --size Standard_E2s_v3 \
    --os-disk-size-gb 128 \
    --ssh-key-values $ssh_key_path \
    --admin-username azureuser \
    -n $vm $opts
set +x
cat <<EOF
You may access this VM in 2 ways:
1. using Azure VPN Gateway 
2. Using Public IP - in such case you need to add appropriate
   SSH allow in rule to NSG rules of this created VM
EOF
exit 0
```
Follow above instructions and login to above VM to continue.

Inside VM prepare system:
```bash
sudo apt-get update
sudo apt-get dist-upgrade
# reboot recommended if kernel or critical system components (libc)
# were updated.
```

Please ensure that your shell is Bash:
```bash
echo $SHELL
/bin/bash
```

Now we will get source:
```bash
sudo apt-get install git
cd
git clone https://opendev.org/starlingx/tools.git stx-tools
cd stx-tools/
git describe --always --long
# my version is: vr/stx.6.0-404-g591be74
cd deployment/libvirt/
sudo ./install_packages.sh 

Package libvirt-bin is not available, but is referred to by another package.
```
Ubuntu 20.04 LTS no longer contains above package so we have to fix it manually:
```bash
sudo apt-get install virt-manager
```
Run again:
```bash
sudo ./install_packages.sh 
```
Now you can safely ignore all `libvirt-bin` related errors. Manually restart
right service:
```bash
sudo systemctl restart libvirtd
```
Now we will follow guide:
```bash
sudo apt install -y apparmor-profiles
sudo apt-get install -y ufw
sudo ufw disable
sudo ufw status
# should output:
# Status: inactive
```
Now run `setup_network.sh`:
```bash
./setup_network.sh
```
Now verify that this script really setup network:
- it should created 4 bridges:

  ```bash
  $ ip -br l | fgrep stxbr

  stxbr1           UNKNOWN        76:7f:f1:6e:f0:37 <BROADCAST,MULTICAST,UP,LOWER_UP> 
  stxbr2           UNKNOWN        e6:f2:94:07:73:9e <BROADCAST,MULTICAST,UP,LOWER_UP> 
  stxbr3           UNKNOWN        e2:fa:74:8c:ed:95 <BROADCAST,MULTICAST,UP,LOWER_UP> 
  stxbr4           UNKNOWN        7a:cc:b7:d0:aa:87 <BROADCAST,MULTICAST,UP,LOWER_UP>
  ```
- first bridge  `stxbr1` should have assigned hardcoded IP address:
  ```bash
  $ ip -br -4 a | fgrep stxbr

  stxbr1           UNKNOWN        10.10.10.1/24 
  ```
- there should be created this NAT rule that allows Internet access from above `stxbr1`:
  ```bash
  $ sudo /sbin/iptables -t nat -L POSTROUTING

  Chain POSTROUTING (policy ACCEPT)
  target     prot opt source               destination         
  LIBVIRT_PRT  all  --  anywhere             anywhere            
  MASQUERADE  all  --  10.10.10.0/24        anywhere      
  ```
- last rule IP `10.10.10.0/24` allows Internet access from `stxbr1`

If all above requirements are met you can continue:
- we have to follow guide and download ISO
- in your browser go to: http://mirror.starlingx.cengn.ca/mirror/starlingx/
- and look for latest ISO
- in my case this link is right:
  - http://mirror.starlingx.cengn.ca/mirror/starlingx/release/6.0.0/centos/flock/outputs/iso/bootimage.iso

So back In VM download above ISO using:
```bash
cd
curl -fLO http://mirror.starlingx.cengn.ca/mirror/starlingx/release/6.0.0/centos/flock/outputs/iso/bootimage.iso
```

Now create and start VM `controller-0` using:
```bash
cd ~/stx-tools/deployment/libvirt/
./setup_configuration.sh -c simplex -i ~/bootimage.iso
```
You can safely ignore `cannot open display:` message.

However in my I can't ignore error:
```
2022-07-15T14:37:57.743956Z qemu-system-x86_64:
 cannot set up guest memory 'pc.ram': Cannot allocate memory
```
I have to "fix it" (lower allocated memory)
- run `sudo virsh edit simplex-controller-0`
- and change (should be less than 16GB - which we use for VM in our case):
  ```
  <memory unit='GiB'>12</memory>
  <currentMemory unit='GiB'>12</currentMemory>
  ```
- write change and ensure that there was no error:
  ```
  Domain simplex-controller-0 XML configuration edited.
  ```
- and run libvirt VM manually:
  ```bash
  $ sudo virsh start simplex-controller-0

  Domain simplex-controller-0 started
  ```
- connect to serial console using:
  ```bash
  $ sudo virsh console simplex-controller-0
  ```
- Do *NOT* press ENTER YET!!!
- to redraw menu press `Ctrl`-`L`
- select `All-in-one Controller Configuration` -> `Serial Console`
  - as described on https://docs.starlingx.io/deploy_install_guides/r6_release/virtual/aio_simplex_install_kubernetes.html#id1
- now there should proceed complete KickStart (Anaconda installation)
- in my case it installs `1206 packages`
- NOTE: you can any time disconnect from serial console using `Ctrl`-`]`
- and later reconnect with same `virsh console` command (sometimes
  `--force` is needed if your connection was canceled abruptly...

After this nested VM `simplex-controller-0` reboots we can follow
- https://docs.starlingx.io/deploy_install_guides/r6_release/virtual/aio_simplex_install_kubernetes.html#id2
That means:


TODO: ...

