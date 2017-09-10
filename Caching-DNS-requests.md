### Caching DNS Requests in Ubuntu

DNS is often overlooked part of applications latency. But just try this:
* Open tcpdump for DNS requests in terminal
```bash
tcpdump -p -vn dst port 53
```
* Just open firefox browser
* Look on tcpdump output, in my case there is something like:
```
xxxx
```