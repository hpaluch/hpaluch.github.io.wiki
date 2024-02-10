# Installing GitLab on NetBSD

Experiment: installing GitLab from source on NetBSD.

WARNING! Early reserach project. Not working yet and there is no guarantee that it will ever be working.!

Tested environment
* NetBSD 10.0 RC4/amd64
* VM with 1 vCPU, 6GB RAM, 40GB disk (Virtio-BLK), rootfs has 32GB and swap has 8GB

General packages installed
```shell
pkgin up
pkgin in curl vim mc wget doas
pkgin in mozilla-rootcerts mozilla-rootcerts-openssl
```

# Building GitLab

We will try version 16.6.6 (or any latest version in 16.6.stable branch).

We will more or less follow official guide for Linux
- https://gitlab.com/gitlab-org/gitlab/-/blob/v16.6.6-ee/doc/install/installation.md?ref_type=tags

Packages required for building GitLab.
```shell
pkgin in gmake bash
```
Tested versions:
- bash-5.2.21nb1
- gmake-4.4.1
- Packages required for building GitLab.
```shell
pkgin in gmake bash pkg-config
```
Tested versions:
- bash-5.2.21nb1
- gmake-4.4.1
- pkg-config-0.29.2nb2


## Building custom Git

First step is to build custom `git` for GitLab from Gitaly package, where Gitaly
version should be same as desired GitLab version - 16.6.6 in our case.

Install system Git needed to bootstrap build of other Git from Gitaly:
```shell
pkgin in git
```
- tested: git-2.43.0

Additionally we have to emulate `nproc` command (to fake number of processors = parallel builds)
- create directory with `mkdir -p /usr/local/bin`
- create script `/usr/local/bin/nproc` with contents:
  ```shell
  #!/bin/sh
  sysctl -n hw.ncpu
  exit 0
  ```

Let's try build as non-privileged user - OTHER than `git` (we will need it later):
```shell
mkdir -p ~/projects
cd ~/projects/
curl -fLO https://gitlab.com/gitlab-org/gitaly/-/archive/16-6-stable/gitaly-16-6-stable.tar.gz
tar xf gitaly-16-6-stable.tar.gz 
cd gitaly-16-6-stable

git clone -b 16-6-stable https://gitlab.com/gitlab-org/gitaly.git
cd gitaly

# tested following commit
git describe

  v16.6.7-1-g74f0c2735

git branch -v

  * 16-6-stable 74f0c2735 Merge remote-tracking branch 'dev/16-6-stable' into 16-6-stable

# run "nproc" - to verify that it returns proper value - number of CPUs
nproc

# append V=1 for verbose build commands:
gmake build-git GIT_PREFIX=/usr/local
# this needs root privileges with original PATH (including /usr/pkg/bin)
su
gmake install-git GIT_PREFIX=/usr/local
exit # exit root shell

# test version
/usr/local/bin/git --version

git version 2.42.0
```

## Install Ruby

GitLab requires Ruby 3.0.6 or later 3.x with some specific support.

Trying:

```shell
pkgin in ruby
```
Installed: `libyaml-0.2.5 ruby-3.2.2 ruby32-base-3.2.2nb3`

## Install Go

Go 1.20 is Minimum (I expect). 

NOTE: Go is build-only dependency (build binaries are always static and they don't depend on any
kind of Go runtime).

```shell
pkgin in go
# these links are required by GitLab
ln -s /usr/pkg/go121/bin/go* /usr/local/bin/

# test version
/usr/local/bin/go version

  go version go1.21.5 netbsd/amd64
```
Installed: `go-1.21.5 go121-1.21.5nb1`

## Installing nodejs and yarn

Nodejs 18.17.x recommended (higher version may work and we will see).
```shell
pkgin in 'nodejs>=18<19'
```
Installed: `brotli-1.1.0 icu-74.2 libcares-1.23.0 libuv-1.47.0 nghttp3-1.1.0 ngtcp2-1.1.0 nodejs-18.18.2nb3`

But yarn will upgrade it anyway...
```shell
pkgin in yarn

# yarn-1.22.21 nodejs-21.4.0
```

## Create `git` user

Main GitLab installation and also SSH access to GitLab will be provided by `git` user.
Create it with:

```shell
/usr/sbin/useradd -m -s /usr/pkg/bin/bash git
# TODO: How to lock password in NetBSD?
```

## Install PostgreSQL

GitLab supports PostgreSQL only, current GitLab requires at least Postgres 13.

There exists wiki page for NetBSD:
- https://wiki.netbsd.org/pkgsrc/how_to_install_a_postgresql_server/

Available encodings:
- https://www.postgresql.org/docs/14/multibyte.html#MULTIBYTE-CHARSET-SUPPORTED

Verify that locale exists:
```shell
locale -a | fgrep en_US.UTF-8

en_US.UTF-8
```

Problem specifying UTF-8 locale:
- https://www.reddit.com/r/NetBSD/comments/xfed2f/how_to_set_a_systemwide_locale/?rdt=61171

I decided to install postgresql14:
```shell
pkgin in postgresql14-server postgresql14-client postgresql14-contrib postgresql14-docs
cp /usr/pkg/share/examples/rc.d/pgsql /etc/rc.d
# enable pgsql startup:
echo pgsql=YES >> /etc/rc.conf
```
Applied this patch:
```diff
diff -u usr/pkg/share/examples/rc.d/pgsql /etc/rc.d/pgsql
--- usr/pkg/share/examples/rc.d/pgsql	2023-12-28 17:56:28.000000000 +0000
+++ /etc/rc.d/pgsql	2024-02-10 08:41:24.579080826 +0000
@@ -73,7 +73,7 @@
 		/usr/sbin/chown ${pgsql_user} ${pgsql_home}
 		/usr/bin/chgrp ${pgsql_group} ${pgsql_home}
 		/bin/chmod 0700 ${pgsql_home}
-		/usr/bin/su -m ${pgsql_user} -c "${command} init ${command_args}"
+		/usr/bin/su -m ${pgsql_user} -c "${command} init ${command_args} -o --encoding=UTF8 -o --locale=en_US.UTF-8"
 	fi
 }
```

But got this:
```shell
/etc/rc.d/pgsql start

Initializing PostgreSQL databases.
initdb: error: invalid locale name "en_US.UTF-8"
pg_ctl: database system initialization failed
```

I'm pretty sure, that specified locale is correct (output of `locale -a`)


Now verify that databases has proper locale (must end with `UTF-8`) and encoding (UTF8):
```shell
su -m pgsql -c "/usr/pkg/bin/psql -l"
```

The only way how to get around this is to use PostgreSQL >=16 that supports ICU (system independent
Collate and Unicode library):
- to use ICU install rather:
  ```shell
  pkgin in postgresql16-server postgresql16-client postgresql16-contrib postgresql16-docs postgresql-16
  cp /usr/pkg/share/examples/rc.d/pgsql /etc/rc.d/pgsql
  ```
- apply this modified patch:
  ```diff
   diff -u usr/pkg/share/examples/rc.d/pgsql /etc/rc.d/pgsql
  --- usr/pkg/share/examples/rc.d/pgsql   2023-12-29 10:46:38.000000000 +0100
  +++ /etc/rc.d/pgsql     2024-02-10 10:18:22.065515519 +0100
  @@ -75,7 +75,7 @@
                  /usr/sbin/chown ${pgsql_user} ${pgsql_home}
                  /usr/bin/chgrp ${pgsql_group} ${pgsql_home}
                  /bin/chmod 0700 ${pgsql_home}
  -               /usr/bin/su -m ${pgsql_user} -c "${command} init ${command_args}"
  +               /usr/bin/su -m ${pgsql_user} -c "${command} init ${command_args} -o --locale-provider=icu -o --encoding=UTF8 -o --icu-locale=en_US.utf8"
          fi
   }
  ```
- and initialize DB:
  ```shell
  /etc/rc.d/pgsql start
  ```
- check locales - not sure if they are correct:
  ```shell
  su -m pgsql -c "/usr/pkg/bin/psql -l"
                                                 List of databases
     Name    | Owner | Encoding | Locale Provider | Collate | Ctype | ICU Locale | ICU Rules | Access privileges 
  -----------+-------+----------+-----------------+---------+-------+------------+-----------+-------------------
   postgres  | pgsql | UTF8     | icu             | C       | C     | en-US      |           | 
   template0 | pgsql | UTF8     | icu             | C       | C     | en-US      |           | =c/pgsql         +
             |       |          |                 |         |       |            |           | pgsql=CTc/pgsql
   template1 | pgsql | UTF8     | icu             | C       | C     | en-US      |           | =c/pgsql         +
             |       |          |                 |         |       |            |           | pgsql=CTc/pgsql
  (3 rows)
  ```


## TODO:

* redis
* ...

