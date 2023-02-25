# Vue and Webpack

Quick start and quick install of Vue.

Goal: to understand how Vue works to understand GitLab. Therefore I use:
* Vue 2.x (GitLab so far uses Vue 2.6.14 (see package.json)
* Webpack (GitLab uses 4.4.6)

Please note that Vue creators recommend their Vite over Webpack so you should use it.

# Setup

Tested on Debian 11. Following instructions on https://cli.vuejs.org/guide/installation

```bash
sudo apt-get update
sudo apt-get dist-upgrade
sudo apt-get install build-essential
sudo apt-get install npm yarnpkg
```

Now hack because npm in global mode uses system directories (not sure if there exists global using `~/.local/` mode):
```bash
sudo mkdir /usr/local/lib/node_modules
sudo chown $USER /usr/local/lib/node_modules
sudo chgrp $USER /usr/local/bin/
sudo chmod g+w /usr/local/bin/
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



