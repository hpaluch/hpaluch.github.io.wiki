# Vue and Webpack

Quick start and quick install of Vue.

Goal: to understand how Vue works to understand GitLab. Therefore I use:
* Vue 2.x (GitLab so far uses Vue 2.6.14 (see package.json)
* Webpack (GitLab uses 4.4.6)

Please note that Vue creators recommend their Vite over Webpack so you should use it.

# Standalone App

Because Vue is Client (browser) side framework you can start as simple as with
single HTML page, hosted on any static website. Here is
`index.html` example from:  https://github.com/vuejs/v2.vuejs.org/blob/master/src/v2/examples/vue-20-hello-world/index.html

```html
<!DOCTYPE html>
<html>
<head>
  <title>My first Vue app</title>
  <script src="https://unpkg.com/vue@2"></script>
</head>
<body>
  <div id="app">
    {{ message }}
  </div>

  <script>
    var app = new Vue({
      el: '#app',
      data: {
        message: 'Hello Vue!'
      }
    })
  </script>
</body>
</html>
```

For Vue 2.x (current version is 3)
- https://v2.vuejs.org/v2/guide/
- examples: https://github.com/vuejs/v2.vuejs.org/tree/master/src/v2/examples

# Setup

For official development you need node.js (which will be used to concat and optimize
assets etc.).

Tested on Debian 11. Following instructions on https://cli.vuejs.org/guide/installation

```bash
sudo apt-get update
sudo apt-get dist-upgrade
sudo apt-get install build-essential
sudo apt-get install npm yarnpkg
```

Now we will follow https://stackoverflow.com/questions/18088372/how-to-npm-install-global-not-as-root
how to install NPM modules and CLI commands without root privileges:
```bash
npm config set prefix '~/.local/'
echo 'export PATH=~/.local/bin/:$PATH' >> ~/.bashrc
source ~/.bashrc
```

Finally we can proceed with installation of `vue` command using:
```bash
npm install -g @vue/cli
vue --version

  @vue/cli 5.0.8
```

Now we can create first project following https://cli.vuejs.org/guide/creating-a-project:
```bash
mkdir -p ~/projects
cd ~/projects
vue create hello-world

# if you want to be GitLab compatible select Vue 2 (default is now Vue 3)
```

To run we can just follow guide:
```bash
cd hello-world/
npm run serve
# to build deployable tree run: npm run build
```
Tip: you can find all supported npm commands (`npm run COMMAND`) in `package.json`
-  using command :
   ```bash
   jq '.scripts' < package.json 
   ```
- which should produce something like:
  ```json
  {
    "serve": "vue-cli-service serve",
    "build": "vue-cli-service build",
    "lint": "vue-cli-service lint"
  }
  ```

(Please note that GitLab does not use nodejs, but Ruby on Rails, however it is useful to start with simple
example).

# Ruby on Rails

To also install rails on same machine you can try:
```bash
sudo apt-get install ruby-dev libsqlite3-dev
# version took from GitLab's Gemfile.lock
sudo gem install rails -v 6.1.6.1
# yarn required by command "rails new"
npm install --global yarn
```

Now you can create empty app:
```bash
cd ~/projects
rails new hello-rails
```
To run example project:
```bash
cd hello-rails/
bin/rails s
```
And follow instructions...

To further simulate GitLab we can install [Hamlit](https://github.com/k0kubun/hamlit) - faster implementation of [Haml](https://haml.info/docs/yardoc/file.REFERENCE.html#using_haml)

Add to your `Gemfile`:
```ruby
# From GitLab v15.6.8-ee
# HAML
gem 'hamlit', '~> 2.15.0'
```
And run `bundle2.7 update`

TODO: Convert erb to haml



