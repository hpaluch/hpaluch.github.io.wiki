# DevStack Quick start

[DevStack][devstack-docs] is set of scripts that quickly installs
[OpenStack][openstack] in single VM - which is perfect for evaluation
and testing. [OpenStack][openstack] is open source cloud implementation (it
attempts to mimic AWS EC2 and other services where possible).


# Setup

At first look at available stable OpenStack releases
on [OpenStack Releases][openstack-rels] pages. In my case latest stable
release is called `Victoria`.

So we will try to follow [Victoria DevStack Guide][devstack-docs-victoria].
At first you should have VM running one of supported operating systems, to quote:

> Start with a clean and minimal install of a Linux system.
> DevStack attempts to support the two latest LTS releases of Ubuntu,
> the latest/current Fedora version, CentOS/RHEL 8 and OpenSUSE.
>
> If you do not have a preference, Ubuntu 18.04 (Bionic Beaver) is the most tested,
> and will probably go the smoothest.

To be sure that your OS is really supported you can look at line 224 of script `stack.sh`
for example:
- URL: https://github.com/openstack/devstack/blob/stable/victoria/stack.sh#L224
- says: `f [[ ! ${DISTRO} =~ (bionic|focal|f31|f32|opensuse-15.2|opensuse-tumbleweed|rhel8) ]]; then`

I decided to use CentOS 8:
NOTE: You need to run these commands as non-privileged user that has right to run `sudo`
without password.

```bash
# keep system up-to-date
sudo  dnf makecache
sudo  dnf update
# install git so we can checkout DevStack
sudo  dnf install git-core

mkdir ~/projects
cd ~/projects
# NOTE: I use GitHub instead of devstack.org (I had troubles accesing it from slow Internet ISP)
# NOTE: I checkout branch "stable/victoria" - official docs use "master"
git clone -b stable/victoria https://github.com/openstack/devstack.git
cd devstack
```
Setup `local.conf` (in `~/projects/devstack` directory) with contents:
```ini
[[local|localrc]]
ADMIN_PASSWORD=secret
DATABASE_PASSWORD=$ADMIN_PASSWORD
RABBIT_PASSWORD=$ADMIN_PASSWORD
SERVICE_PASSWORD=$ADMIN_PASSWORD
```

Now it is best time to shutdown your VM create disk Snapshot and Power On such VM again.

Then start installation using:

```bash
cd ~/projects/devstack
./stack.sh
```

....



[openstack-rels]: https://releases.openstack.org/
[openstack]: https://www.openstack.org/
[devstack-docs]: https://docs.openstack.org/devstack/latest/
[devstack-docs-victoria]: https://docs.openstack.org/devstack/victoria/

