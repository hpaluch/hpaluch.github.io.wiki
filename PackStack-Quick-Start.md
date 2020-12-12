# PackStack Quick Start

PackStack (formerly known as RDO) is quick installation for OpenStack provided by RedHat 

## Setup

- VM under Proxmox VE 6, 6GB of RAM, 2x core, 12GB disk space
- Tested VM OS (where PackStack is installed): `CentOS Linux release 7`


WARNING! I don't recommend using CentOS 8 - there will be only so called "Stream"
version - and it will have very short EOL (2021).

I strongly recommend this (very good indeed!) guide as starting point:
- https://www.tecmint.com/openstack-installation-guide-rhel-centos/

I just additonaly enabled Demo, enabled Heat (provisioning), disabled Swift (S3
like service), disabled Ceilometer (Performance monitoring)


## Setup with existing Network

Above demo will create private network (but there is no access from existing network).

TODO: I plan to follow this guide - to install PackStack and have access
from existing network:
- https://www.rdoproject.org/networking/neutron-with-existing-external-network/



[ps-install]: https://www.rdoproject.org/install/packstack/
