# OVN Open Virtual Network

> Disclaimer: I'm just network rookie. Keep in mind that the text
> below may be incomplete...

OVN - `Open Virtual Network` is software defined L3 router/switch, which means
that it is aware of IP protocol and routing and supports DHCP, IP routing and other
stuff that is defined for IP Protocol.

OVS - Open Virtual switch is software defined L2 switch, which means
that it understand Ethernet protocols only including VLANs or ethernet
level tunnels (GRE)

Please visit these links for overview:
- https://ubuntu.com/blog/data-centre-networking-what-is-ovs
- https://ubuntu.com/blog/data-centre-networking-what-is-ovn

OVN is included in latest [[Microstack]] (Version Beta 245) and
also in latest DevStack - [[DevStack-Quick-Start]]. In all OpenStack
clones it is implemented as OVN plugin for Neutron (Network layer).


More in-depth articles on OVN:
- https://docs.openstack.org/neutron/latest/contributor/testing/ml2_ovn_devstack.html
- https://docs.openstack.org/neutron/latest/admin/ovn/ovn.html
- https://docs.ovn.org/en/stable/tutorials/ovn-openstack.html

How is OVN integrated into OpenStack?
- it is basically set of OVN services
- and OVN plugin for Neutron
- nice overview is here: https://docs.openstack.org/networking-ovn/latest/install/manual.html

And really vast resource of OpenStack and OVN:
- https://networkop.co.uk/tags/openstack-sdn/


