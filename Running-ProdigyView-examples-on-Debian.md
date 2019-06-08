# How to run ProdigyView examples in Debian 9

Here is quick guide how to
run [ProdigyView - PHP MicroServices Examples](https://github.com/ProdigyView-Toolkit/Microservices-Examples-PHP)
on Plain Debian 9 Linux

= Setup

Tested OS: 
```bash
lsb_release -ds
   Debian GNU/Linux 9.9 (stretch)
```

Problem: We need at least PHP7.1 - using guide from
https://blog.venca-x.cz/debian-9-stretch-instalace-php-7-1/

```bash
sudo bash
apt-get install apt-transport-https lsb-release ca-certificates
echo "deb https://packages.sury.org/php/ $(lsb_release -sc) main" > \
      /etc/apt/sources.list.d/php.list
apt-get update
```


Install common requirements:
```bash
sudo apt-get install php7.1-cli php7.1-common php7.1-xml \
                     php7.1-mbstring composer git
```

Optional: Install tmux to have multiple terminal windows available
via ssh:
```bash
sudo apt-get install tmux
```

Now we can setup examples (as any unprivileged user):
```bash
mkdir ~/projects
cd ~/projects
git clone https://github.com/ProdigyView-Toolkit/Microservices-Examples-PHP.git
cd Microservices-Examples-PHP
```

# Running examples

## Running e-mail example:


Install any Mail Transport Agent (MTA) - the example require
command `/usr/sbin/sendmail` in the system. Try for example:
```bash
sudo apt-get install exim4
```
We may partially follow https://github.com/ProdigyView-Toolkit/Microservices-Examples-PHP#how-to-run

```bash
cd ~/projects/Microservices-Examples-PHP/email
# NOTE: composer install will install outdated/failing versions
composer update
# ensure that there are no errors (warning are mostly OK :-)
```

Now we can prepare tmux:
* run `tmux` command
* press `Ctrl`-`b` followed by `"` (without `Ctrl` !) to open new pane.


Now press `Ctrl`-`b` followed by `;` to swith to upper pane.
And enter command:
```bash
php7.1 server.php
# there should be no message
```

Now press `Ctrl`-`b` followed by `;` to switch back to lower pane.
And enter command:
```bash
php7.1 client.php
   Message Sent
```
In server pane you should see new message `Processing...`


NOTE: The e-mail will be not actually delivered, however you can
look at Exim4 log:

```
sudo tail /var/log/exim4/mainlog | grep example.com
   2019-06-08 08:43:51 1hZWx5-0003xE-Rq <= from@example.com U=ansible P=local S=921 id=afhIrPchdPmIHhFiNoVTpTJJrAKu63g3bKCUApXk@debian-9
   2019-06-08 08:43:52 1hZWx5-0003xE-Rq ** jane@example.com R=nonlocal: Mailing to remote domains not supported
   2019-06-08 08:43:52 1hZWx6-0003xG-8L ** from@example.com R=nonlocal: Mailing to remote domains not supported
```

To end server do this:
* press `Ctrl`-`b` followed by `;` to switch back to upper pane
* press `Ctrl`-`c` to terminate server

Now you can go to next example...

NOTE: To completely exit `tmux` you can use `Ctrl`-`b` followed by `x` (and answer yes to question `Kill pane (y/n)?`.
And repeat it again to kill next pane. Then `tmux` will exit.


# Resources
* [PHP Microservices — Send Emails Over Sockets](https://medium.com/helium-mvc/php-microservices-send-emails-over-sockets-977e9f8f3c3d)
* [PridgyView Toolkit - GitHub project](https://github.com/ProdigyView-Toolkit/prodigyview)
* [ProdigyView - PHP MicroServices Examples](https://github.com/ProdigyView-Toolkit/Microservices-Examples-PHP)

