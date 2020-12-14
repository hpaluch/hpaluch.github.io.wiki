# PackStack Quick Start

PackStack (formerly known as RDO) is quick installation for OpenStack provided by RedHat 

## Setup

- VM under Proxmox VE 6, 6GB of RAM, 2x core, 12GB disk space
- Tested VM OS (where PackStack is installed): `CentOS Linux release 7`


WARNING! I don't recommend using CentOS 8 for these two reasons:
- shorter EOL (Dec 2021) than CentOS 7 EOL (June 2024) - see
  - https://wiki.centos.org/About/Product
- only CentOS Stream will be available in future:
  - https://blog.centos.org/2020/12/future-is-centos-stream/


I strongly recommend this (very good indeed!) guide as starting point:
- https://www.tecmint.com/openstack-installation-guide-rhel-centos/
Or official installation guide form:
- https://www.rdoproject.org/install/packstack/

I just additionaly enabled Demo, enabled Heat (provisioning), disabled Swift (S3
like service), disabled Ceilometer (Performance monitoring)


## Setup with existing Network

Above demo will create private network (but there is no access from existing network).

TODO: I plan to follow this guide - to install PackStack and have access
from existing network:
- https://www.rdoproject.org/networking/neutron-with-existing-external-network/


## Resources

Last RedHat guide for Manual OpenStack installation - very useful if want to
know how OpenStack works:
- https://access.redhat.com/documentation/en-us/red_hat_openstack_platform/11/pdf/manual_installation_procedures/Red_Hat_OpenStack_Platform-11-Manual_Installation_Procedures-en-US.pdf


[ps-install]: https://www.rdoproject.org/install/packstack/
