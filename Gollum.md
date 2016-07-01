Gollum (local editor for GitHub Wiki Pages)
==========================================

Setup for Uubntu 16.04 LTS
--------------------------

Install Ruby 2 and its requirements:

```bash
sudo apt-get install ruby-bundler ruby-dev
# this is required by charlock_holmes gem:
sudo apt-get install libicu-dev libz-dev
```

Setup for Ubuntu 14.04.4 LTS
----------------------------
Note: strictly speaking Gollum should be usable with older versions
of Ruby, but we should be prepared for future...

Ruby 2.0 and Gem2.0 install:

```shell
sudo apt-get install ruby2.0-dev ruby2.0
```

Install bundler (into /usr/local/bin) via command:

```shell
sudo gem2.0 install bundler
```

Common setup
------------

Clone this Wiki project:

```shell
git clone https://github.com/hpaluch/hpaluch.github.io.wiki.git
```
Install Gollum and its dependencies (may ask for sudo password):

```shell
bundler install
```

Running Gollum
--------------

Issue:
```shell
bundler exec gollum
```
Point your browser to [[http://localhost:4567]]

**Important notes:**

* Gollum sees only __commited__ (=repository) changes, that means you need to invoke git add/commit 
  to see them


