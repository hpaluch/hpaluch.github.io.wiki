# OpenNebula

[OpenNebula](https://opennebula.io/) is another 
Open Source cloud platform (so you can build your own
cloud using Open Source).

Compared to OpenStack:

- Pros

  - supports common Hypervisors and also Linux Containers
  - long tradition (I tested it around 2015 with ESXi w/o major problems)
  - the `minione` install (see below) runs quickly and happily on 
    my VM with 2 CPUs and 5GB of RAM
  - much less overhead than OpenStack
  - CLI commands run instantly in All-In-One installation

- Cons

  - sometimes important error messages are missing even
    when `oned` has set DEBUG (3) level
    (see `Error monitoring host` below)
  - seems to be much less known than OpenStack


I'm currently testing single VM installation
from
- http://docs.opennebula.io/minione/

# Prolonging timeouts

I have slow and bumpy Internet connection. So I made these patches
to make `minione` script more tolerant:

- changed `minione` script `ONE_WAIT_TIMEOUT` variable:

  ```diff
  --- minione.orig	2020-12-18 09:04:25.703000000 +0100
  +++ minione	2020-12-18 09:04:42.028000000 +0100
  @@ -144,7 +144,7 @@
   FORWARD=$(sysctl -n net.ipv4.ip_forward 2>/dev/null)
   LIBVIRTD='libvirtd'
   ONE_WAIT_TIMEOUT=60
  -IMAGE_WAIT_TIMEOUT=300
  +IMAGE_WAIT_TIMEOUT=30000
   STAR_NET=''
   ONE_SERVICES='opennebula opennebula-sunstone opennebula-flow opennebula-gate'
   FRC_KERNEL_PARAMS="console=ttyS0 reboot=k panic=1 pci=off i8042.noaux i8042.nomux i8042.nopnp i8042.dumbkbd"
  ```
- patched `/var/lib/one/remotes/datastore/downloader.sh` to allow retries on transient download errors:
  ```diff
  --- /var/lib/one/remotes/datastore/downloader.sh.orig	2020-12-18 09:10:46.491000000 +0100
  +++ /var/lib/one/remotes/datastore/downloader.sh	2020-12-18 09:10:57.014000000 +0100
  @@ -282,7 +282,7 @@
       export HASH_FILE="/tmp/downloader.hash.$$"
   fi
   
  -GLOBAL_CURL_ARGS="--fail -sS -k -L"
  +GLOBAL_CURL_ARGS="--retry 100 --fail -sS -k -L"
   
   case "$FROM" in
   http://*|https://*)
  ```
  - WARNING! Ensure that you did not create file with wrong
    permissions! Otherwise very very very bad things will
    happen (see `Troubleshooting` section below).


# Troubleshooting

## Download "CentOS 7" image manually

In my case the downloader failed anyway so I downloaded and
re-created image manually using:

- download image using plain curl:

  ```shell
  $ curl -O -L --retry 100 \
       https://marketplace.opennebula.io/appliance/a093aa48-1113-11ea-8c65-f0def1753696/download/0
  $ md5sum -b 0

  9d7711919b859e0d9525a0c448987b31 *0
  ```
- create file `centos_template.one` with contents like:

  ```
  NAME          = "CentOS 7"
  PATH          = "/root/0"
  TYPE          = "OS"
  DESCRIPTION   = "Image from file"
  ```
- NOTE: Update path and ensure that user `oneadmin` can read our
  image file (in our case it is file `/root/0`
- Now delete wrong image (with `err` status) and create new image:
  ```shell
  # do this as user "root" or "oneadmin"
  oneimage delete "CentOS 7"
  oneimage create centos_template.one --datastore default
  oneimage list
  ```
- IMPORTANT: Once is installation completed login via Web UI
  edit OS Template (there is only one) and ensure that 
  `Storage` points to right Image ID (when we deleted and created
  new Image the ID likely changed!)
- now your OpenNebula should be ready to create first VM ...



## Error monitoring host

I had critical problem - my virtualization host (`localhost` of course)
was unable to start. The only error message was:

```
Error monitoring Host localhost (0): 
```

Which is not helpful (there should be printed cause after colon, but
not in my case).

Even such simple command as this:

```shell
sudo -u oneadmin onehost sync
```

Said `Failed update on hosts ... localhost`

Totally desperate I run `strace` using:

```shell
sudo -u oneadmin bash
strace -f -o /tmp/xx onehost sync
```

And then I revealed it:

```
9909  open("datastore/downloader.sh.orig", O_RDONLY) = -1 EACCES (Permission denied)
```

Aaarrrrggghhhh! I did little trick to prolong "CentOS 7" image download timeout
(and added retry), because my Internet connection is bumpy...

And this was the problem:

- OpenNebula does basically this for each Host (see
  https://forum.opennebula.io/t/solved-failed-to-update-the-following-hosts/7265):
  
  ```shell
  scp -rp /var/lib/one/remotes/* $REMOTE_HOST:/var/tmp/one
  ```
- if above command fails then everything aborts without meaningful
   error message!

So the solution was easy:

```shell
chmod a+rX /var/lib/one/remotes/datastore/downloader.sh.orig
```

And then `onehost sync` finished without error...

And these commands were enough to clear error state:

```shell
onehost disable 0
onehost enable 0
```

## Resources

- Deployment Guide (includes installation instructions)
  - http://docs.opennebula.io/5.12/deployment/index.html
- PDF manuals (but only up to 5.10.1 version - why?)
  - http://docs.opennebula.io/pdf/

