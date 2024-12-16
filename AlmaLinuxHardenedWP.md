# Hardening AlmaLinux 9 for WordPress

Project goal: make hardened install of WordPress on AlmaLinux 9.
So even when somebody breaks into it we will limit damage...

> [!CAUTION]
> WordPress and its plugins are infamous for vast amount of security bugs.
> This guide is WITHOUT ANY WARRANTY! Use it on your own risk!

Status: work in progress

Optional: rename ethernet interface to `eth0` - follow: [[AlmaLinux9]].

# RSyslog

Note: this chapter is not security measure, but traditional way how to get single
firewall.log in the age of ~decay~, err,  systemd...

Now `systemd-journald` logs everything to single binary log that is hard to
search and scale.  As I pointed out on [[AlmaLinux9#firewalld-logging]], to
just read firewall messages you need command like:

```shell
$ sudo SYSTEMD_COLORS=false journalctl -k -p 4 -g 'filter_.* MAC=' --no-pager
```

So we will reconfigure it to use `rsyslog` to log firewall messages to
`/var/log/firewall.log` and all kernel messages (except firewall) to
`/var/log/kernel.log`

NOTE: Default `/etc/rsyslog.conf` requires that all files in `/etc/rsyslog.d/`
have extension `.conf`

Create `/etc/rsyslog.d/firewall.conf` to log denied packets into `/var/log/firewall`:
```
# firewall messages into separate file and stop their further processing
#
if      ($syslogfacility-text == 'kern') and \
        ($msg contains 'IN=' and $msg contains 'OUT=') \
then {
        -/var/log/firewall.log
        stop
}
```

Create file `/etc/rsyslog.d/zz_kernel.conf` to log all kernel messages (but not firewall)
to `/var/log/kernel.log`:
```
#
# log all kernel messages (but firewalld) to /var/log/kernel.log
#
if      ($syslogfacility-text == 'kern') and \
	($syslogseverity <= 5 /* notice */) \
then {
        -/var/log/kernel.log
        stop
}
```

Now verify if systemd is using `/dev/ksmg` - kernel messages device:
```shell
$ sudo lsof /dev/kmsg
COMMAND   PID USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
systemd     1 root    3w   CHR   1,11      0t0   10 /dev/kmsg
systemd-j 482 root    6w   CHR   1,11      0t0   10 /dev/kmsg
systemd-j 482 root    8u   CHR   1,11      0t0   10 /dev/kmsg
```
- to release *read* `/dev/ksmg` from *grip of systemd-journald* we have to edit `/etc/systemd/journald.conf`
  and uncomment line:

  ```ini
  ReadKMsg=no
  ForwardToKMsg=no
  ```
- WARNING! `systemd-journald` will still use `/dev/kmsg` for writing - thanks 
  Lenart! https://github.com/systemd/systemd/issues/33975 However it will not cause
  problem (we need only single process to read this device)
- now ensure that rsyslog can open `/dev/kmsg` 
- edit `/etc/rsyslog.conf` and uncomment:

  ```
  module(load="imklog")
  ```

Restart both:
```shell
sudo systemctl restart systemd-journald
sudo systemctl restart rsyslog
```


# Firewalld (part 1)

Tip: see my guide on [[AlmaLinux9]]  for detailed description of Firewalld.

Ensure that firewalld is enabled:
```shell
$ sudo firewall-cmd --state

running
```

Enable logging of rejected connections on `unicast` addresses (single address targets):

```shell
$ sudo firewall-cmd --set-log-denied=unicast
```

Note: there is no `--permanent` option in above command - it is always applied immediately.

Now look which zone is assigned to net interface and which services are enabled:

```shell
# firewall-cmd --get-active-zones

public
  interfaces: eth0

# firewall-cmd --info-zone=public

public (active)
  target: default
  icmp-block-inversion: no
  interfaces: eth0
  sources: 
  services: cockpit dhcpv6-client ssh
  ports: 
  protocols: 
  forward: yes
  masquerade: no
  forward-ports: 
  source-ports: 
  icmp-blocks: 
  rich rules: 
```

We should remove `cockipt` (Web Admin UI on tcp port 9090) using:
```shell
# Runtime change (applied immediatelly but lost on reload/restart):
firewall-cmd --zone=public --remove-service=cockpit
# apply all runtime changes permanently:
firewall-cmd --runtime-to-permanent
```

# Restrict SSH access - sshd

SSHd is primary target of attackers so we will limit both usernames and source
IP addresses that can connect.

I strongly recommend
- restrict logins to SSH keys only (no password authentication allowed)
- restrict logins to known usernames and ip addresses.

Create `/etc/ssh/sshd_config.d/99-local.conf` with contents like:
```
AllowTcpForwarding no
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
AllowUsers ansible@192.168.122.1
```

Note: you will likely need to update last line (AllowUsers) to fit your username and source IP address..

Now validate configuration with: `sudo /usr/sbin/sshd -t`

Restart ssh - be careful to not cat yourself from server!
```shell
sudo systemctl restart sshd
```

And immediately  try login to your AlmaLinux to ensure that SSH is running and still allowing access.

Strongly recommended: try to also login from disabled machine and/or using another (disabled) username.

We should also restrict ssh access at Firewall level.

# Firewalld (part 2) - restrict remote SSH access

At firewall level SSH access is allowed from anywhere by default which is
dangerous in today world.  There may exists 0-day vulnerability in SSHd that
could be exploited before it evaluate our `AllowUsers` rule.

To reduce this risk we will also limit SSH connections at Firewall level...

We will follow: https://serverfault.com/a/684739
just to source address 192.168.1.122:
```shell
# run all commands below as 'root':
# Zone creation must be always "permanent":
firewall-cmd --new-zone=ssh-in --permanent
firewall-cmd --permanent --zone=ssh-in --permanent --add-source=192.168.122.1/32
firewall-cmd --permanent --zone=ssh-in --permanent --add-service=ssh
# must remove ssh service from public zone:
firewall-cmd --permanent --zone=public --permanent --remove-service ssh
# double-check above rules and apply them:
firewall-cmd --reload
```

Notice that we now have 2 active zones (but `public` has higher priority, unless redefined):
```shell
$ sudo firewall-cmd --get-active-zones 

public
  interfaces: eth0
ssh-in
  sources: 192.168.122.1/32
```
