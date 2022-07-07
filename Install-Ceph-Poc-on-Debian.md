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

Trying this (not finished):
```bash
sudo apt-get install ruby-dev ruby-bundler libffi-dev make gcc g++ git-core jq curl
mkdir -p ~/projects
cd ~/projects
git clone https://github.com/openstack/puppet-ceph.git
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


