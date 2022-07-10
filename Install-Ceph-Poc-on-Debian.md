# Install Ceph PoC in Debian

Goal: install single node Ceph on Debian 11 VM.

Tested environment:
- OS Debian 11 (VM in Proxmox VE)
- 1 CPU
- 2 GB RAM
- 14 GB / fs
- 2 GB Swap

Hostname: `d11-ceph`
IP: `192.168.0.100`
Network: `192.168.0.0/24`

At first install Ceph package:
```bash
sudo apt-get install ceph
```

## 1. Setting up MONitor

We must first have working MONitor process.
We will follow:
- https://docs.ceph.com/en/latest/install/manual-deployment/

Now create and note FSID using:
```bash
uuidgen
```

Create basic `/etc/ceph/ceph.conf`
```bash
[global]
fsid = fb0343ca-6c73-4e7a-a5bc-a35593f1e115
mon initial members = d11-ceph
mon host = 192.168.0.100
public network = 192.168.0.100/24
auth cluster required = cephx
auth service required = cephx
auth client required = cephx
```
Notice that you have to replace
- `fb0343ca-6c73-4e7a-a5bc-a35593f1e115` with output from `uuidgen`
- `d11-ceph` with your Hostname
- `192.168.0.100` with your IP address
- `192.168.0.100/24`

Now we will just follow commands (run everything as root):
- https://docs.ceph.com/en/latest/install/manual-deployment/

```bash
# run as root
ceph-authtool --create-keyring /tmp/ceph.mon.keyring --gen-key -n mon. \
   --cap mon 'allow *'

ceph-authtool --create-keyring /etc/ceph/ceph.client.admin.keyring \
   --gen-key -n client.admin --cap mon 'allow *' --cap osd 'allow *' \
   --cap mds 'allow *' --cap mgr 'allow *'

ceph-authtool --create-keyring /var/lib/ceph/bootstrap-osd/ceph.keyring \
   --gen-key -n client.bootstrap-osd --cap mon 'profile bootstrap-osd' --cap mgr 'allow r'

ceph-authtool /tmp/ceph.mon.keyring \
   --import-keyring /etc/ceph/ceph.client.admin.keyring

ceph-authtool /tmp/ceph.mon.keyring \
   --import-keyring /var/lib/ceph/bootstrap-osd/ceph.keyring

chown ceph:ceph /tmp/ceph.mon.keyring

# remember to replace 192.168.0.100 and fb0343ca-6c73-4e7a-a5bc-a35593f1e115
monmaptool --create --add $(hostname) 192.168.0.100 \
   --fsid fb0343ca-6c73-4e7a-a5bc-a35593f1e115 /tmp/monmap

sudo -u ceph mkdir /var/lib/ceph/mon/ceph-$(hostname)

sudo -u ceph ceph-mon --mkfs -i $(hostname) \
    --monmap /tmp/monmap --keyring /tmp/ceph.mon.keyring

systemctl enable ceph-mon\@$(hostname)
systemctl start ceph-mon\@$(hostname)
ceph -s
```
Example output from `ceph -s`:
```
  cluster:
    id:     fb0343ca-6c73-4e7a-a5bc-a35593f1e115
    health: HEALTH_WARN
            mon is allowing insecure global_id reclaim
            1 monitors have not enabled msgr2
 
  services:
    mon: 1 daemons, quorum d11-ceph (age 15m)
    mgr: no daemons active
    osd: 0 osds: 0 up, 0 in
 
  data:
    pools:   0 pools, 0 pgs
    objects: 0 objects, 0 B
    usage:   0 B used, 0 B / 0 B avail
    pgs:     
```

Ensure that there is running exactly 1 `mon` daemon:
```
mon: 1 daemons, quorum d11-ceph (age 15m)
```

## 2. Setting up MGR (manager)

We have to follow:
- https://docs.ceph.com/en/latest/mgr/administrator/#mgr-administrator-guide

```bash
# run as root
name=mg1
mkdir /var/lib/ceph/mgr/ceph-$name/
ceph auth get-or-create mgr.$name  \
  mon 'allow profile mgr' osd 'allow *' mds 'allow *'

ceph auth get mgr.$name -o /var/lib/ceph/mgr/ceph-$name/keyring
cat /var/lib/ceph/mgr/ceph-$name/keyring
chown -R ceph:ceph /var/lib/ceph/mgr/
systemctl enable ceph-mgr\@$name
systemctl start ceph-mgr\@$name
```

Here is example of `ceph -s` output:

```
  cluster:
    id:     fb0343ca-6c73-4e7a-a5bc-a35593f1e115
    health: HEALTH_WARN
            OSD count 0 < osd_pool_default_size 3
            mon is allowing insecure global_id reclaim
            1 monitors have not enabled msgr2
 
  services:
    mon: 1 daemons, quorum d11-ceph (age 10m)
    mgr: mg1(active, since 110s)
    osd: 0 osds: 0 up, 0 in
 
  data:
    pools:   0 pools, 0 pgs
    objects: 0 objects, 0 B
    usage:   0 B used, 0 B / 0 B avail
    pgs:     
```

Notice this change:

```
    mgr: mg1(active, since 110s)
```

## 3. Setup OSD volume

We have to follow:
- https://docs.ceph.com/en/latest/install/manual-deployment/#bluestore



TODO:

# Alternative: Using Puppet

Actually feels like purgatory a bit:
- tested on Debian 11

DO NOT USE `puppet-module-ceph` stock package - it has broken
dependencies (wrong versions provided by stock Debian's `puppet-module-X` packages).

## Puppet Ceph: Debian 9

After lot of tweaks found working combination of modules
under `Debian 9 Stretch` + puppet-ceph 2.5.0 (paradoxically stollen from
Debian 10 package, because PuppetForge no longer offers 2.5.0 version).
Here is full list of modules without conflicts:
```bash
sudo apt-get install puppet
# on Debian 9 stretch
suppet --version
4.8.2

# lot of tweaks...

puppet module list --tree
/etc/puppet/code/modules
└─┬ openstack-ceph (v2.5.0)
  ├─┬ puppetlabs-apt (v2.4.0)
  │ └── puppetlabs-stdlib (v4.25.1)
  ├─┬ puppetlabs-apache (v1.11.1)
  │ └── puppetlabs-concat (v2.2.1)
  ├── puppetlabs-inifile (v1.6.0)
  ├── duritong-sysctl (v0.0.12)
  ├─┬ openstack-openstacklib (v11.6.0)
  │ ├─┬ puppetlabs-mysql (v3.11.0)
  │ │ └── puppet-staging (v1.0.7)
  │ ├── puppetlabs-rabbitmq (v5.6.0)
  │ └── puppetlabs-postgresql (v4.9.0)
  └─┬ openstack-keystone (v11.6.0)
    └── openstack-oslo (v11.6.0)

# crude way to get plain list of all modules:
for i in /etc/puppet/code/modules/*/metadata.json;\
  do jq -r '.name+" "+.version' < $i;done

puppetlabs-apache 1.11.1
puppetlabs-apt 2.4.0
openstack-ceph 2.5.0
puppetlabs-concat 2.2.1
puppetlabs-inifile 1.6.0
openstack-keystone 11.6.0
puppetlabs-mysql 3.11.0
openstack-openstacklib 11.6.0
openstack-oslo 11.6.0
puppetlabs-postgresql 4.9.0
puppetlabs-rabbitmq 5.6.0
puppet-staging 1.0.7
puppetlabs-stdlib 4.25.1
duritong-sysctl 0.0.12
```

## Puppet Ceph: Debian 10

So we can use it as boilerplate for puppet-ceph 2.6.0 on Debian 10 Buster
```bash
# Debian 10 Buster
sudo apt-get install puppet
puppet --version
5.5.10
```
early prototype script (does not work yet):
```bash
#!/bin/bash
set -euo pipefail
shopt -s lastpipe

declare -a MODULES
MODULES+=(duritong-sysctl:0.0.12)
MODULES+=(puppetlabs-inifile:1.6.0)
MODULES+=(puppetlabs-stdlib:4.25.1)
MODULES+=(puppetlabs-concat:2.2.1)
MODULES+=(puppet-staging:1.0.7)
MODULES+=(puppetlabs-postgresql:4.9.0)
MODULES+=(puppetlabs-rabbitmq:5.6.0)
MODULES+=(puppetlabs-mysql:3.11.0)
MODULES+=(puppetlabs-apache:1.11.1)
MODULES+=(puppetlabs-apt:2.4.0)
MODULES+=(openstack-oslo:11.6.0)
MODULES+=(openstack-keystone:11.6.0)
MODULES+=(openstack-openstacklib:11.6.0)
MODULES+=(openstack-ceph:2.6.0)

for m in ${MODULES[@]}
do
	echo "$m" | IFS=':' read module version
	echo "Module: $module $version"
	set -x
	sudo puppet module install $module -v "$version" --verbose
	set +x
done
echo "Listing all modules:"
puppet module list --tree
exit 0
```

Here is best resolution I got manually:
```bash
sudo puppet module list --tree

Warning: Module 'puppetlabs-concat' (v5.3.0) fails to meet some dependencies:
  'openstack-ceph' (v2.6.0) requires 'puppetlabs-concat' (>=1.2.1 <3.0.0)
Warning: Module 'puppetlabs-rabbitmq' (v5.6.0) fails to meet some dependencies:
  'openstack-keystone' (v14.4.0) requires 'puppetlabs-rabbitmq' (>=8.4.0 <9.0.0)
Warning: Module 'puppetlabs-stdlib' (v5.2.0) fails to meet some dependencies:
  'puppetlabs-apt' (v2.4.0) requires 'puppetlabs-stdlib' (>= 4.13.0 < 5.0.0)
  'puppetlabs-rabbitmq' (v5.6.0) requires 'puppetlabs-stdlib' (>=3.0.0 <5.0.0)

/etc/puppet/code/modules
└─┬ openstack-ceph (v2.6.0)
  ├─┬ puppetlabs-apt (v2.4.0)
  │ └── puppetlabs-stdlib (v5.2.0)
  ├─┬ puppetlabs-apache (v3.5.0)
  │ └─┬ puppetlabs-concat (v5.3.0)
  │   └── puppetlabs-translate (v1.2.0)
  ├── puppetlabs-inifile (v2.5.0)
  ├── duritong-sysctl (v0.0.12)
  ├─┬ openstack-openstacklib (v14.4.0)
  │ ├── puppetlabs-mysql (v8.1.0)
  │ ├─┬ puppetlabs-rabbitmq (v5.6.0)
  │ │ └── puppet-staging (v1.0.7)
  │ └── puppetlabs-postgresql (v5.12.1)
  └─┬ openstack-keystone (v14.4.0)
    └── openstack-oslo (v14.4.0)
```
Please note that there are still version conflicts which
are simply unresolvable...
Worst of them are when some module is renamed...



Trying this (not finished):
```bash
sudo apt-get install ruby-dev ruby-bundler libffi-dev make gcc g++ git-core jq curl
mkdir -p ~/projects
cd ~/projects
git clone https://opendev.org/openstack/puppet-ceph.git
cd puppet-ceph
git tag -l
git checkout 3.1.1
bundle install
jq -r '.dependencies[] | \
         "bundle exec puppet module install " + .name + " --verbose --debug -v \"" + .version_requirement + "\""' \
        < metadata.json > ~/run_me.sh
```
Curated `~/run_me.sh`:
```bash
set -xe
bundle exec puppet module install puppetlabs/apt --verbose --debug -v ">=2.0.0 <3.0.0"
bundle exec puppet module install puppetlabs/apache --verbose --debug -v ">=3.0.0"
# must force (-f)
bundle exec puppet module install puppetlabs/concat --verbose --debug -v ">=1.2.1 <3.0.0" -f
bundle exec puppet module install puppetlabs/inifile --verbose --debug -v ">=2.0.0 <3.0.0"
# this is wrong:
# bundle exec puppet module install puppetlabs/stdlib --verbose --debug -v ">=5.0.0 <6.0.0"
# patched:
bundle exec puppet module install puppetlabs/stdlib --verbose --debug -v "<5.0.0" -f
bundle exec puppet module install duritong/sysctl --verbose --debug -v ">=0.0.1 <1.0.0"
# this will take forever:
bundle exec puppet module install openstack/openstacklib --verbose --debug -v ">=9.0.0"
bundle exec puppet module install openstack/keystone --verbose --debug -v ">=9.0.0"
exit 0
```
Basically after every module install one should try:
```bash
bundle exec puppet module list --tree
```
To see if there are any warnings or other problems...


If it will someday finish, we can try `puppet apply` on example from
- https://github.com/openstack/puppet-ceph/blob/master/USECASES.md#i-want-to-try-this-module,-heard-of-ceph,-want-to-see-it-in-action
```ruby
class { 'ceph::repo': }
class { 'ceph':
      fsid                       => generate('/usr/bin/uuidgen'),
      mon_host                   => $::ipaddress,
      authentication_type        => 'none',
      osd_pool_default_size      => '1',
      osd_pool_default_min_size  => '1',
}
ceph_config {
     'global/osd_journal_size': value => '100';
}
ceph::mon { 'a':
      public_addr         => $::ipaddress,
      authentication_type => 'none',
}
ceph::osd { '/srv/data': }
```

TODO: ...


