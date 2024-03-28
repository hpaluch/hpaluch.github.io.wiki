# openSUSE MicroOS notes

To be unbiased I gave try to MicroOS (containerd based openSUSE distribution).

Downloaded and flashed to USB stick:
- page: https://en.opensuse.org/Portal:MicroOS/Downloads
- ISO: https://download.opensuse.org/tumbleweed/iso/openSUSE-MicroOS-DVD-x86_64-Current.iso

Tested workloads:
- MicroOS Gnome
- MicroOS for Containers (installs podman, etc...)

> WARNING! MicroOS installer is extremely aggressive - it by default *removes all existing partitions*!
> I strongly recommend to use whole drive and to disconnect all other drives on installation

## Installing RPM packages

Nearly all filesystems is read-only (with exception of `/etc/`, `/usr/local`, `/home`, `/var/` and few others).
You have to use:
* wrapper `transactional-update` (via `sudo`)
* all updates are written to 'forward snapshot' - you must reboot to apply changes
* if you did already one update without reboot you have to add `--continue` option to avoid loosing previous
  changes (!)

Example:
```shell
sudo transactional-update pkg install mc curl wget lynx vim tmux ncdu busybox-net-tools bind-utils
# changes not visible until you reboot!

# if you want to make additional changes without reboot you have to pass --continue:
sudo transactional-update --continue pkg in man man-pages

# and finally reboot
sudo reboot
```

## Updating grub

I removed `splash=silent` and `quiet` from variable `GRUB_CMDLINE_LINUX_DEFAULT`
in `/etc/default/grub`.

To apply changes you have to use:
```shell
# again - if you make other changes withour reboot add --continue
sudo /sbin/transactional-update grub.cfg
sudo reboot
```

## Installing Cockpit

Have to follow: https://documentation.suse.com/sle-micro/5.3/html/SLE-Micro-all/article-cockpit-slemicro.html

```shell
# WARNING! remove "-t" from above guide:
/sbin/transactional-update pkg in patterns-microos-cockpit cockpit
# now must reboot to new filesystem:
reboot
# after reboot:
systemctl enable --now cockpit.socket
```

Skip firewall sections - it is intentionally omitted:
- https://bugzilla.opensuse.org/show_bug.cgi?id=1213627

Using Cockpit
- the only account `root` is not allowed by default (see `/etc/cockpit/disallowed-users`)
- so you need to create non-privileged user:
  ```shell
  transactional-update shell
  u=MYUSER # replace MYUSER with your username
  /usr/sbin/useradd -m -s /bin/bash $u
  passwd $u
  /usr/sbin/groupadd -r wheel
  /usr/sbin/usermod -G wheel -a $u
  visudo 
  # uncomment one of these lines:
  # %wheel ALL=(ALL:ALL) ALL
  # %wheel ALL=(ALL:ALL) NOPASSWD: ALL

  ```
- reboot
- if there is no `/hoem/MYSER` create do it manually:
  ```shell
  u=MYUSER
  mkdir /home/$u
  chown $u:$u /home/ansible/
  ```
- now you should be able to login as `MYUSER` to Cockpit
- open `https://IP_OF_YOU_MICROS:9090`
- fill Username of `MYUSER` and password you specified for Username

- after login you can click on `Turn on administrative access` to have full privileges
- now click on "Podman containers"
- I had warning "Podman service is not active"
  - check ON "Automatically start podman on boot"
  - click on "Start podman"


# Podman

Podman is RedHa't container management tool - RedHat tries to replace original
Docker tools with it. If you know docker you can use most commands also with podman
by just replacing 'docker' with 'podman'.

Podman is automatically installed if you selected "MicroOS - Containers" workload.

You can use directly `podman` command or Cockpit Web UI.

To use it from Cockpit
- login to Cockpit Web UI (see previous chapter)
- after login you can click on `Turn on administrative access` to have full privileges
- now click on "Podman containers"
- I had warning "Podman service is not active"
  - check ON "Automatically start podman on boot"
  - click on "Start podman"


Which registries (Image servers) are used?
- looking into `/etc/containers/registries.conf`
  ```
  unqualified-search-registries = ["registry.opensuse.org", "registry.suse.com", "docker.io"]
  ```
- nice quickstart: https://phoenixnap.com/kb/podman-tutorial


To create your first container in Podman
- we will Apache web server provided by Bitnami, 
  official page is on: https://github.com/bitnami/containers/tree/main/bitnami/apache#how-to-use-this-image
- first prepare Volume for our Web pages:
  ```shell
  # runs as your non-privileged user MYUSER
  mkdir -p ~/www
  # Notice weird escape of '!' - the \! does not work!
   echo "<h1>Hello `id -un` on `hostname -f`"'!</h1>' >  ~/www/index.html
  ```
- in Cockpit Web UI go to "Podman containers"
- click on "Create container"
  - set name to "apache1" or so
  - Owner: switch from `root` to your user
    - Note: for best security you should create dedicated user for each container to ensure
      better isolation
  - on Image: type `apache`
  - be sure to select `docker.io/bitnami/apache` (first name is Image host - `docker.io`,
    second is "namespace" - vendor `bitnami`, last is image name `apache`)
  - uncheck "with terminal" (Apache is normally background process)
  - now change tab to integration and:
  - add "Port mapping" 
    - Host port: `8080` (customizable), container port: `8080` (fixed, defined by Container creator),
      Protocol: `TCP`
    - note for ports below 1024 you have to run container as `root` or 
      add `'net.ipv4.ip_unprivileged_port_start=80' to /etc/sysctl.conf`.
      Not sure what is worse...
  - click on `Add volume`
    - Host path: `/home/MYUSER/www` (configurable, where we put `index.html`), container path: `/app`
      (fixed, defined by Image creator), SELinux: `Private` (you can also try `Shared`)
  - double check all values and then:
  - click on `Create and run`
  - now watch Container State: should start with `downloading`
  - then `created` and finally `running`
  - point your browser or `curl` command to 

When something does not work:
- try `podmain container logs CONTAINER_NAME`
- in our case `podman container logs apache1`
- to diagnose, what is wrong - we can atatch with shell to running container:
  ```shell
  CONT=apache1
  podman exec -it $CONT bash
  ```

Please see these two guides regarding Podman and SELinux volumes:
- https://blog.christophersmart.com/2021/01/31/volumes-and-rootless-podman/
- https://blog.christophersmart.com/2021/01/31/podman-volumes-and-selinux/


NOTE: If something went wrong use:
- Delete *Container* (container is local *Instance*)
- But normally *Keep* Image - it is reusable read-only Image that can be used to create several containers...

To see containers (Instances) try (append `--all` to see also stopped containers):
```shell
$ podman container list

CONTAINER ID  IMAGE                            COMMAND               CREATED        STATUS        PORTS                   NAMES
714a08904352  docker.io/bitnami/apache:latest  /opt/bitnami/scri...  8 minutes ago  Up 8 minutes  0.0.0.0:8080->8080/tcp  apache1
```

To see Images (read-only filesystems "Templates"):
```shell
$ podman images

REPOSITORY                TAG         IMAGE ID      CREATED      SIZE
docker.io/bitnami/apache  latest      3eb9e9c5a5e5  2 weeks ago  518 MB
```

# Installing GitLab in container

To test something really heavyweight let's try GitLab CE:
- official docs: https://docs.gitlab.com/ee/install/docker.html

GitLab container has to be run as root - so we should invoke 
all `podman` commands as root.

First download image for later use:
- available CE tags are on https://hub.docker.com/r/gitlab/gitlab-ce/tags/

```shell
# As of 2024 Mar, image is over 3GB in size!

sudo podman pull docker.io/gitlab/gitlab-ce:latest
sudo podman images

REPOSITORY                  TAG         IMAGE ID      CREATED       SIZE
docker.io/gitlab/gitlab-ce  latest      86ef11c98cc8  26 hours ago  3.09 GB
```

TODO


# TODO

TODO:
- how to bind on port < 1024, currently only 2 choices:
  a) running container as `root`
  b) avoid non-privileged processes to bind on ports < 1024 (sysctl)

# Problems

No firewall included by default:
* https://bugzilla.opensuse.org/show_bug.cgi?id=1213627
* https://forums.opensuse.org/t/micro-os-suse-aeon-compared-to-fedora-silverblue/167663/11

# TODO

Quadlets - directly invoke podman from Systemd Units:
* https://fale.io/blog/2023/05/17/manage-podman-containers-with-systemd-and-quadlet


# Resources

* https://en.opensuse.org/SDB:Howto-pihole#Installation_on_MicroOS_-_Container
* https://en.opensuse.org/Portal:MicroOS
