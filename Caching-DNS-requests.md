### Caching DNS Requests in Ubuntu

DNS is often overlooked part of applications latency.

But let's look to gather real data - from https://jontai.me/blog/2011/11/monitoring-dns-queries-with-tcpdump/

* Get PHP script using:
```bash
curl -o parse-tcpdump-udp-port-53.php \
   https://gist.githubusercontent.com/jtai/1368338/raw/8bed1a49de49eb2d48e32a9c1bb563a80d7ead70/parse-tcpdump-udp-port-53.php
```
* Run this command as root:
```bash
tcpdump -vvv -s 0 -l -n port 53 | php parse-tcpdump-udp-port-53.php -f
```
* Open your favorite browser on some page - for example here is my Firefox at https://wwww.facebook.com
  and watch script results, in my case:
```
10:13:53.734696 AAAA detectportal.firefox.com                             23.322 ms !!
10:13:53.734666 A    detectportal.firefox.com                             43.333 ms !!
10:13:53.781346 got response to unsolicited A query for detectportal.firefox.com (query 1128)
10:13:55.784207 A    www.mozilla.org                                      50.942 ms !!
10:13:55.784263 AAAA www.mozilla.org                                      53.738 ms !!
10:14:02.568144 A    www.facebook.com                                     45.892 ms !!
10:14:02.568211 AAAA www.facebook.com                                     53.828 ms !!
10:14:02.572285 A    scontent-frt3-1.xx.fbcdn.net                         55.492 ms !!
10:14:02.572353 AAAA scontent-frt3-1.xx.fbcdn.net                         55.518 ms !!
10:14:02.704079 A    ocsp.digicert.com                                    23.712 ms !!
10:14:02.704133 AAAA ocsp.digicert.com                                    49.869 ms !!
10:14:04.835224 A    www.facebook.com                                     33.445 ms !!
10:14:04.835264 AAAA www.facebook.com                                     33.512 ms !!
10:14:12.231946 A    www.facebook.com                                     25.222 ms !!
10:14:12.232011 AAAA www.facebook.com                                     25.257 ms !!
```
* Can you see it? Our browser spent hundred of miliseconds just to Query DNS!

## Remedy
These commands has been tested on:
```bash
sb_release -ds
    Ubuntu 16.04.3 LTS
```
Which uses Network Manager + non-caching DNS masq.

How to detect, that you have Linux with NetworkManager + dnsmasq?
* If this command returns non empty process list:
```bash
 ps axw | grep dnsmasq | grep NetworkManager
 6779 ?        S      0:00 /usr/sbin/dnsmasq --no-resolv --keep-in-foreground --no-hosts --bind-interfaces --pid-file=/var/run/NetworkManager/dnsmasq.pid --listen-address=127.0.1.1 --cache-size=0 --conf-file=/dev/null --proxy-dnssec --enable-dbus=org.freedesktop.NetworkManager.dnsmasq --conf-dir=/etc/NetworkManager/dnsmasq.d
```
It is your case.

How to tell, that your DNSmasq is not caching.
* Try this:
```bash
# This command forces dnsmasq to report status:
ps axw | 
  grep dnsmasq |
  grep NetworkManager |
  awk '{print $1}' | xargs kill -USR1

```
* and look at syslog:
```bash
tail /var/log/syslog | fgrep 'cache size'
    ... dnsmasq[6779]: cache size 0, 0/0 cache insertions re-used unexpired cache entries.
```

Ooops - **cache-size 0** does not look well...

## Enabling DNSmasq caching

To enable dnsmasq caching issue this command:
```bash
echo "cache-size=1000" > /etc/NetworkManager/dnsmasq.d/cache.conf
systemctl restart network-manager
```
Use again these commands to verify new settings:
```bash
ps axw | 
  grep dnsmasq |
  grep NetworkManager |
  awk '{print $1}' | xargs kill -USR1

tail /var/log/syslog | fgrep 'cache size'
    ... dnsmasq[7657]: cache size 1000, 0/11 cache insertions re-used unexpired cache entries.
```
Okay - **cache size 1000** looks good.

* Now try again - close and open your browser on facebook, and you should see (in tcpdump... window):
```
xxx
```


### Resources

* https://jontai.me/blog/2011/11/monitoring-dns-queries-with-tcpdump/
