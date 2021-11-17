# OpenStack AIO in Azure

How to deploy experimental OpenStack All-in-One (AIO)
in Azure.

Requirements:

- suitable Azure Account - must have access
  to VMs with nested virtualization Enabled
  - `Visual Studio Professional Subscription` is fine

- verify that your Azure Subnet (and possibly
  VPN Gateway Subnet) does not collide
  with OpenStack AIO Subnets.
  According to https://docs.openstack.org/openstack-ansible/latest/user/network-arch/example.html
  these subnets are used (actually there are reserved few more networks)

|Network           |CIDR           |
|------------------|---------------|
|Management Network|172.29.236.0/22|
|Overlay Network   |172.29.240.0/22|
|Storage Network   |172.29.244.0/22|

My Azure Subnet starts with `10.` so it is fine.
My Azure VPN Gateway Subnet (click on your VPN Gateway -> Point-to-site
Configuration and query Address Pool) starts with  `172.16.` - so it is
OK.


## Setup

Official AIO guide is on:

- https://docs.openstack.org/openstack-ansible/latest/user/aio/quickstart.html
- PDF: https://docs.openstack.org//openstack-ansible/latest/doc-openstack-ansible.pdf
  - go to Page 71 to start of AIO Guide

- General requirements are on:
- https://docs.openstack.org/openstack-ansible/latest/user/aio/quickstart.html
  - 8 Cores (VS Prof Subscriber have only 4)
  - 80GB free disk space
  - 16GB RAM 

In Azure we have to select VM that has Nested Virtualization Support:

- https://azure.microsoft.com/en-us/blog/nested-virtualization-in-azure/
- Most close is `Standard E2s v3 (4 vcpus, 16 GiB memory)`
 
Here is example script you can run in Azure Shell. However you have
to change:
- `/subscriptions/ID/resourceGroups/ID/providers/Microsoft.Network/virtualNetworks/ID/subnets/ID`
  to your Subnet ID
- `hp_vm2.pub` - to your PUBLIC ssh key that you have to upload to your Azure Shell

Here is that script:
```bash
#!/bin/bash

set -ue -o pipefail
# Your SubNet ID
subnet=/subscriptions/ID/resourceGroups/ID/providers/Microsoft.Network/virtualNetworks/ID/subnets/ID
ssh_key_path=`pwd`/hp_vm2.pub 

rg=OsAioRG
loc=germanywestcentral
vm=openstack-aio
# URN from command:
# az vm image list --all -l germanywestcentral -f 0001-com-ubuntu-server-focal -p canonical -s 20_04-lts-gen2 -o table 
image=Canonical:0001-com-ubuntu-server-focal:20_04-lts-gen2:latest

set -x
az group create -l $loc -n $rg
az vm create -g $rg -l $loc \
    --image $image  \
    --nsg-rule NONE \
    --subnet $subnet \
    --public-ip-address "" \
    --storage-sku Premium_LRS \
    --size Standard_E2s_v3 \
    --os-disk-size-gb 80 \
    --ssh-key-values $ssh_key_path \
    --admin-username azureuser \
    -n $vm
exit 0
```
- and you can login with your private SSH key as `azureuser`

Now when you log in:
- verify that KVM is available:
  ```bash
  ls -l /dev/kvm

  crw-rw---- 1 root kvm 10, 232 Nov 17 08:19 /dev/kvm
  ```
- verify that main disk is 50GB+:
  ```bash
  df -h /

  Filesystem      Size  Used Avail Use% Mounted on
  /dev/root        78G  1.4G   77G   2% /
  ```
- now we will prepare system for OpenStack/Ansible install:
  ```bash
  df -h /
  sudo apt-get update
  sudo apt-get dist-upgrade
  sudo apt-get install build-essential git python3-dev
  ```
- ensure that firewall is inactive:
  ```bash
  $ sudo ufw status

  Status: inactive
  ```

Finally we can follow installation guide from:
- https://docs.openstack.org/openstack-ansible/latest/user/aio/quickstart.html

Invoke:
```bash
sudo bash # do everything as root


# find latest tag
git checkout master
git describe --abbrev=0 --tags

23.0.0.0rc1

# Hmm, do not like rc1 - prefere to lookup last major release - 22
git tag -l | grep 22

22.3.3

git checkout 22.3.3
```

Now I strongly recommend
- exit root session - Ctrl-d
- run `tmux`
- inside tmux:
  ```bash
  sudo bash
  cd /opt/openstack-ansible/
  ```
- now Bootstrap OpenStack using
  ```bash
  scripts/bootstrap-aio.sh
  ```

TODO: Work in Progress...




