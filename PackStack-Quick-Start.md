# PackStack Quick Start

PackStack (formerly known as RDO) is quick installation for OpenStack provided by RedHat 

## Setup

- VM under Proxmox VE 6, 4GB of RAM, 1x CPU, 10GB disk space
- Tested VM OS (where PackStack is installed): `CentOS Linux release 8.3.2011`

Now we will follow [PackStack install guide][ps-install] from RedHat.

Check your locale settings - must be `en_US.utf-8`:

```bash
$ set | egrep '^(LANG|LC_)'

LANG=en_US.utf8
```
It not ajdust your `/etc/environment` as advised on [PackStack install guide][ps-install]

Ensure that you have reachable hostname:

* I added to my `/etc/hosts`:

  ```
  127.0.0.2 centos8-rdo.example.com centos8-rdo
  ```
* then I set full hostname using:

  ```bash
  sudo hostnamectl set-hostname centos8-rdo.example.com
  ```

Here is list of command to prepare PackStack installation:
```bash

# network fierwall settings
sudo dnf install network-scripts -y
sudo systemctl disable firewalld
sudo systemctl stop firewalld
sudo systemctl disable NetworkManager
sudo systemctl stop NetworkManager
sudo systemctl enable network
sudo systemctl start network

# repository settings
### wrong name PowerTools: sudo dnf config-manager --enable PowerTools
sudo dnf config-manager --enable powertools
# see https://releases.openstack.org/ for known OpenStack releases
sudo dnf install -y centos-release-openstack-ussuri
sudo dnf update -y

# install PackStack installer
sudo dnf install -y openstack-packstack
```

Now it is right time to shutdown your VM and create disk Snapshot!

After disk snapshot and power up, login again to your VM and run installer:
```bash
sudo packstack --allinone
```

TBD....



[ps-install]: https://www.rdoproject.org/install/packstack/
