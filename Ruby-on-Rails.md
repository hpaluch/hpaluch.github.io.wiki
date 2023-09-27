# Ruby on Rails

Just very brief notes on https://guides.rubyonrails.org/getting_started.html

Setup on Debian 11, Mar 2023:

```bash
sudo apt-get install ruby-dev libsqlite3-dev make gcc g++ git libffi-dev
ruby --version

ruby 2.7.4p191 (2021-07-07 revision a21a3b7d23) [x86_64-linux-gnu]
```

Warning! Command below will clutter system! Use on disposable machine only!

```bash
sudo gem install rails

rails --version

Rails 7.0.4.2
```

Quick test:
```bash
mkdir -p ~/projects
cd ~/projects
rails new blog
cd blog
bin/rails s
```

Continue on: 
- https://guides.rubyonrails.org/getting_started.html


