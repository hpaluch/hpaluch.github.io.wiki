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
xxxx
```

* Open tcpdump for DNS requests in terminal
```bash
tcpdump -p -vn dst port 53
```
* Just open firefox browser and point it to https://www.facebook.com/
* Look on tcpdump output, in my case there is something like:
```

```

You may see lot of awful things:
* repeated DNS requests for same name
* 

### Resources

* https://jontai.me/blog/2011/11/monitoring-dns-queries-with-tcpdump/
