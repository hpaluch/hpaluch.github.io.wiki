# Grafana InfluxDB and Telegraf

Here is quick setup - I was just curious what it is all about.

I started reading very nice guide [Using Telegraf, InfluxDB and Grafana to Monitor Network Statistics]
but soon tailored in to my needs (no need for SNMP/network statistics - just to see how these things work).

Quick overview of components:
* InfluxDB is time-series database
* Telegraf stores system data (CPU usage, disk usage...) into InfluxDB
* Grafana  is web UI to visualize data from InfluxDB

Tested operating system:
* `Ubuntu 16.04.5 LTS xenial`, `20180727`, `amd64` running on AWS, AMI-ID: `ami-fb171f84` using
   my [[Run Ubuntu on AWS m1.small as spot instance|Ubuntu as AWS Spot]]  guide

# Setup

## OS setup

* update OS:

```bash
sudo apt-get update -y
sudo apt-get upgrade -y
```

## InfluxDB

Tested version:
```
||/ Name           Version      Architecture Description
+++-==============-============-============-=================================
ii  influxdb       1.6.0-1      amd64        Distributed time-series database.
```

To install [InfluxDB OSS] v1.6 we will use instructions
from [Installing InfluxDB OSS]:
```bash
curl -sL https://repos.influxdata.com/influxdb.key | sudo apt-key add -
source /etc/lsb-release
# btw, we can't use just redirect '>' instead of 'tee' because it will be evaluated BEFORE sudo...
echo "deb https://repos.influxdata.com/${DISTRIB_ID,,} ${DISTRIB_CODENAME} stable" | \
     sudo tee /etc/apt/sources.list.d/influxdb.list
sudo apt-get update -y && sudo apt-get install -y influxdb
sudo systemctl start influxdb
```

Try this command to verify that [InfluxDB OSS] is really running:
```bash
curl -v http://localhost:8086/ping
   *   Trying 127.0.0.1...
   * Connected to localhost (127.0.0.1) port 8086 (#0)
   > GET /ping HTTP/1.1
   > Host: localhost:8086
   > User-Agent: curl/7.47.0
   > Accept: */*
   > 
   < HTTP/1.1 204 No Content
   < Content-Type: application/json
   < Request-Id: d928f310-9883-11e8-8001-000000000000
   < X-Influxdb-Build: OSS
   < X-Influxdb-Version: 1.6.0
   < X-Request-Id: d928f310-9883-11e8-8001-000000000000
   < Date: Sun, 05 Aug 2018 07:47:48 GMT
   < 
   * Connection #0 to host localhost left intact
```

## Telegraf

Tested version:
```
||/ Name           Version      Architecture Description
+++-==============-============-============-=================================
ii  telegraf       1.7.2-1      amd64        Plugin-driven server agent for re
```

The install is much simpler because it uses same repository:
```bash
sudo apt-get install -y telegraf
sudo systemctl start telegraf
```

To verify that telegraf is putting data to InfluxDB use:
```bash
influx
   Connected to http://localhost:8086 version 1.6.0
   InfluxDB shell version: 1.6.0
> show databases
   name: databases
   name
   ----
   _internal
   telegraf
> quit
```

There should be `telegraf` database listed.

# Grafana

Tested version:
```
||/ Name           Version      Architecture Description
+++-==============-============-============-=================================
ii  grafana        5.2.2        amd64        Grafana
```

We will use setup instructions from [Installing Grafana Debian/Ubuntu]:

```bash
echo 'deb https://packagecloud.io/grafana/stable/debian/ stretch main' | \
     sudo tee /etc/apt/sources.list.d/grafana.list
```

> NOTE: Please do not overlook that Debian Stretch packages are used even for Ubuntu Xenial
> (there are no specific Ubuntu packages)

And then:
```bash
curl https://packagecloud.io/gpg.key | sudo apt-key add -
sudo apt-get update -y && sudo apt-get install -y grafana
```

Enable and start Grafana:
```bash
sudo systemctl daemon-reload
sudo systemctl enable grafana-server
sudo systemctl start grafana-server
```

Now we need to login to Grafana and import dashboard for Telegraf  using:
* open your Grafana page at `http://YOUR_SERVER_IP:3000`
  
  > NOTE: If you are using AWS, ensure that your _AWS Security Group_ allows
  > access to tcp port 3000 (grafana Web UI)

* login using default login/password: `admin/admin`
* you will be asked to change this password
* Define data source to our InfluxDB:
  - click on _Configuration_ -> _Data Sources_
  - click on _Add data source_ and fill in at least:
    - Name: `telegraf`
    - Type: `InfluxDB`
    - URL:  `http://localhost:8086` (Warning! The url must be written in white color - greyed is just placeholder!)
    - keep Access: `Server (Default)`
    - Database: `telegraf`
  - click on _Save & Test_
  - you should see notice _Data Source is Working_
* Now import Dashboard for Telegraf:
  - click on _+_ -> Dashboard _Import_
  - enter `914` to _Grafana.com Dashboard_ field
  - be sure to select `telegraf` database in _InfluxDB Telegraf_ field
  - click on _Import_

Now you should see picture like this bellow:

[[files/grafana-telegraf.png|alt=Grafana showing Telegraf data Dashboard]]

# Resources

* [Installing InfluxDB OSS]
* [Installing Telegraf]
* [Using Telegraf, InfluxDB and Grafana to Monitor Network Statistics]


[Installing Grafana Debian/Ubuntu]: http://docs.grafana.org/installation/debian/
[Installing Telegraf]: https://docs.influxdata.com/telegraf/v1.7/introduction/installation/
[InfluxDB OSS]: https://docs.influxdata.com/influxdb/v1.6/introduction/
[Installing InfluxDB OSS]: https://docs.influxdata.com/influxdb/v1.6/introduction/installation/#influxdb-oss-networking-ports
[Using Telegraf, InfluxDB and Grafana to Monitor Network Statistics]: https://lkhill.com/telegraf-influx-grafana-network-stats/

