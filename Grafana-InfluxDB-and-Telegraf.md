# Grafana InfluxDB and Telegraf

Here is quick setup - I was just curious what it is all about.

Tested operating system:
* `Ubuntu 16.04.5 LTS xenial`, `20180727`, `amd64` running on AWS, AMI-ID: `ami-fb171f84` using
   my [[Run Ubuntu on AWS m1.small as spot instance|Ubuntu as AWS Spot]]  guide

## Setup

* update OS:

```bash
sudo apt-get update -y
sudo apt-get upgrade -y
```

To install InfluxDB 1.6 we will use instructions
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



[Installing InfluxDB OSS]: https://docs.influxdata.com/influxdb/v1.6/introduction/installation/#influxdb-oss-networking-ports
