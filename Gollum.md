Gollum (local editor for GitHub Wiki Pages)
==========================================

Setup for openSUSE LEAP 15.2
----------------------------

Install these packages:

```shell
sudo zypper in ruby2.5-devel ruby2.5-rubygem-bundler git-core \
     make cmake gcc gcc-c++ libopenssl-devel
```

> WARNING!
>
> I don't understand why this command did NOT install `ruby2.5-devel`:
>
> ```shell
> sudo zypper in -t pattern devel_ruby 
> ```


Setup for Uubntu 16.04 LTS
--------------------------

Install Ruby 2 and its requirements:

```bash
sudo apt-get install ruby-bundler ruby-dev
# this is required by charlock_holmes gem:
sudo apt-get install libicu-dev libz-dev
```

Common setup
------------

Clone this Wiki project:

```shell
mkdir -p ~/projects
cd ~/projects
git clone https://github.com/hpaluch/hpaluch.github.io.wiki.git
cd hpaluch.github.io.wiki/
```
Install Gollum and its dependencies (may ask for sudo password):

```shell
bundler install
```

Running Gollum
--------------

Issue:
```shell
./run_gollum.sh
```
Point your browser to [[http://localhost:4567]]

**Important notes:**

* Gollum sees only __commited__ (=repository) changes, that means you need to invoke git add/commit 
  to see them


