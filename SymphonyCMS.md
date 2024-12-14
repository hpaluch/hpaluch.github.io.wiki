# Symphony CMS

Symphony CMS is venerable PHP based CMS using XML and XSLT transformations.

Homepage: https://www.getsymphony.com

# Setup with PHP 7.x

> [!WARNING]
> As pointed on https://github.com/symphonycms/symphonycms source - Symphony requires
> PHP 7.x! It is incompatible with PHP 8.x (for example in Ubuntu 22.04 LTS+).
>
> I will use AlmaLinux 8, that provides both PHP 7.x and PHP 8.x

# Setup - AlmaLinux 8

AlmaLinux < 9 should be used to have PHP 7.x, tested `AlmaLinux 8.10 (Cerulean Leopard)`.

> [!WARNING]
> Please disable SElinux to avoid issues. TODO: how ...

Install requirements from https://www.getsymphony.com/learn/tutorials/view/install-symphony/1/

```shell
# tools, binutils contains strings, net-tools contains netstat
sudo dnf install net-tools unzip bash-completion binutils tcpdump
# php + apache
sudo dnf install httpd php php-gd php-zip php-xml php-mysqlnd php-json
sudo dnf install mysql-server
```

> [!WARNING]
> Double-check that you have PHP 7.x (only supported major version):
> ```shell
> $ rpm -q php
> 
> php-7.2.24-1.module_el8.3.0+2010+7c76a223.x86_64
> ```

Prepare database:
```shell
sudo systemctl enable --now mysqld
sudo mysql -e 'CREATE DATABASE symphony CHARACTER SET utf8 COLLATE utf8_unicode_ci;'
# This syntax is required for MySQL 8+:
# NOTE: replace "password" with your password...
sudo mysql -e "CREATE USER 'symphony'@'localhost' IDENTIFIED BY 'password';"
sudo mysql -e "grant all privileges on symphony.* to 'symphony'@'localhost';"
sudo mysql -e 'flush privileges;'
```

Verify that you can locally login to mysql as user `symphony`:
```shell
mysql -u symphony -p symphony
# will be prompted for password
mysql> quit
```


To setup Symphony we have to follow: https://www.getsymphony.com/learn/tutorials/view/install-symphony/3/
- but please note that https://www.getsymphony.com/download/releases/current/ is walled
  by CloudFlare and not accessible without JavaScript (curl or wget will fail with 403 Forbidden error,
  while JS enabled browsers will pass)
- fortunately we can download directly from GitHub.com
- find latest LTS release on https://github.com/symphonycms/symphonycms/tags
- I will stick to 2.7.10 that is also available from CloudFlare locked link

```shell
cd
curl -fLOJ https://github.com/symphonycms/symphonycms/archive/refs/tags/2.7.10.zip
# curl: Saved to filename 'symphonycms-2.7.10.zip'
unzip symphonycms-2.7.10.zip
sudo mv symphonycms-2.7.10/* /var/www/html/
curl -fLOJ https://github.com/symphonycms/workspace/archive/refs/tags/2.6.1.zip
unzip workspace-2.6.1.zip
sudo mv workspace-2.6.1 /var/www/html/workspace
sudo chown root:root -R /var/www/html
```

Now set temporary wide permissions (only for installation):
```shell
sudo chmod 777 /var/www/html/ /var/www/html/symphony/
sudo chmod -R 777 /var/www/html/workspace/
```

Now enable and start Apache web server using:
```shell
sudo systemctl enable --now httpd
# enable access in Firewalld:
sudo firewall-cmd --add-service=http --permanent
sudo firewall-cmd --reload
sudo firewall-cmd --set-log-denied=unicast
```

We can continue installation following https://www.getsymphony.com/learn/tutorials/view/install-symphony/5/#pagehead
- point your browser to: `http://IP_OF_YOUR_WEBSERVER/install/`
- Ooops, encountered issue while connecting to mysql:
  ```
  Symphony was unable to connect to the specified database.
  ```
- tcpdump revealed this strange error:
  ```
  SELECT SQL_CACHE VERSION() AS `version`;
  #42000You have an error in your SQL syntax; check the manual that corresponds to your MySQL server
        version for the right syntax to use near '() AS `version`' at line 1
  ```
- already reported here: https://github.com/symphonycms/symphonycms/issues/2909
- search and set `'query_caching' => 'off'` in:
  - `/var/www/html/install/includes/config_default.php`
- and comment out both lines:
  ```php
//                $query = preg_replace('/^SELECT\s+/i', 'SELECT SQL_CACHE ', $query);
            } else {
//                $query = preg_replace('/^SELECT\s+/i', 'SELECT SQL_NO_CACHE ', $query);

  ```
  in file  `/var/www/html/symphony/lib/toolkit/class.mysql.php`
- and reload page
- then we will gate famous: 

  > Use of undefined constant SYMPHONY_URL - assumed 'SYMPHONY_URL' (this will throw an Error in a future version of PHP) on 338 of file /var/www/html/symphony/lib/core/class.errorhandler.php

- we have to apply following patch (not replacing URL on error page is less evil than crash:

```diff
diff -ur home/ansible/symphonycms-2.7.10/symphony/lib/core/class.errorhandler.php var/www/html/symphony/lib/core/class.errorhandler.php
--- home/ansible/symphonycms-2.7.10/symphony/lib/core/class.errorhandler.php	2019-04-08 21:40:50.000000000 +0200
+++ var/www/html/symphony/lib/core/class.errorhandler.php	2024-12-14 17:59:36.242000000 +0100
@@ -335,7 +335,9 @@
         );
 
         $html = str_replace('{ASSETS_URL}', ASSETS_URL, $html);
-        $html = str_replace('{SYMPHONY_URL}', SYMPHONY_URL, $html);
+	if (defined('SYMPHONY_URL')){
+           $html = str_replace('{SYMPHONY_URL}', SYMPHONY_URL, $html);
+	}
         $html = str_replace('{URL}', URL, $html);
 
         return $html;
diff -ur home/ansible/symphonycms-2.7.10/symphony/lib/core/class.symphony.php var/www/html/symphony/lib/core/class.symphony.php
--- home/ansible/symphonycms-2.7.10/symphony/lib/core/class.symphony.php	2019-04-08 21:40:50.000000000 +0200
+++ var/www/html/symphony/lib/core/class.symphony.php	2024-12-14 18:02:20.251000000 +0100
@@ -987,7 +987,9 @@
         );
 
         $html = str_replace('{ASSETS_URL}', ASSETS_URL, $html);
-        $html = str_replace('{SYMPHONY_URL}', SYMPHONY_URL, $html);
+	if (defined('SYMPHONY_URL')){
+            $html = str_replace('{SYMPHONY_URL}', SYMPHONY_URL, $html);
+	}
         $html = str_replace('{URL}', URL, $html);
 
         return $html;
```

- now pops-out another error:

  > Access denied; you need (at least one of) the SUPER, SYSTEM_VARIABLES_ADMIN or SESSION_VARIABLES_ADMIN privilege(s) for this operation

- fixed with:
  ```shell
  # NOTE: It is *not* possible to use: ON symphony.* for this privilege:
  sudo mysql -e "GRANT SESSION_VARIABLES_ADMIN ON *.* TO 'symphony'@'localhost'"
  sudo mysql -e 'flush privileges;'
  ```
- now it should be possible to finish install, but ...

There is another problem - URL: `http://IP_OF_YOUR_WEBSERVER/symphony/`
will show just contents of directory. We have to enable `mod_rewrite`
in `.htaccess` by changing this file:
```diff
diff -u etc/httpd/conf/httpd.conf{.orig,}
--- etc/httpd/conf/httpd.conf.orig	2024-12-14 18:18:53.142000000 +0100
+++ etc/httpd/conf/httpd.conf	2024-12-14 18:19:24.757000000 +0100
@@ -151,7 +151,7 @@
     # It can be "All", "None", or any combination of the keywords:
     #   Options FileInfo AuthConfig Limit
     #
-    AllowOverride None
+    AllowOverride Options
 
     #
     # Controls who can get stuff from this server.
```
- and restarting Apache with `systemctl restart httpd`

We should do cleanup following: https://www.getsymphony.com/learn/tutorials/view/install-symphony/end/

```shell
sudo rm -rf /var/www/html/install/
cd /var/www/html
sudo chmod 755 symphony .
sudo chmod -R 775 manifest
sudo chmod -R 775 workspace
```

But another error will be shown: `500 Internal error`
- log file `/var/log/httpd/error_log` will reveal:
  
  > var/www/html/.htaccess: Option SymLinksIfOwnerMatch not allowed here, referer: ...


# Setup - Ubuntu 24.04 LTS

> [!WARNING]
> It fails because PHP 8 removed `magic_quotes_gpc()` and does not allow using of `$str{i}` braces
> for indexing characters (now only `$str[i]` must be used).
> Additionally there are other problems (using `SYMPHONY_URL` constant before it is defined, which
> causes fatal error under PHP 8

Tested OS: Ubuntu 24.04 LTS

We will follow guide on: https://www.getsymphony.com/learn/tutorials/view/install-symphony/1/

Install requirements:

```shell
sudo apt-get install unzip libapache2-mod-php php-xml php-gd php-zip php-mysql
sudo apt-get install mysql-server
```

To setup Symphony we have to follow: https://www.getsymphony.com/learn/tutorials/view/install-symphony/3/

> [!WARNING]
>
> It is somehow not possible to download Symphony via `wget` or `curl` because of CloudFlare WAF
> that depends on stupid JavaScript (it returns 403 for non-javascript clients).
> So you have to use JavaScript enabled browser and point it to:
>
> - https://www.getsymphony.com/download/
> - then click  on: https://www.getsymphony.com/download/releases/current/

There will be redirect and download of ZIP, for example `symphony.zip`. 

To install it under Ubuntu try:
```shell
cd
unzip symphony.zip
sudo mv /var/www/html/index.html /var/www/html/index.html.old
sudo mv symphony-2.7.10/* /var/www/html/
sudo chown root:root -R /var/www/html
```

Now set temporary wide permissions (only for installation):
```shell
sudo chmod 777 /var/www/html/ /var/www/html/symphony/
sudo chmod -R 777 /var/www/html/workspace/
```

Now we have to prepare MySQL database for symphony - right after installation
we can access MySQL as Unix root user without password:

```shell
sudo mysql -e 'CREATE DATABASE symphony CHARACTER SET utf8 COLLATE utf8_unicode_ci;'
# This syntax is required for MySQL 8+:
# NOTE: replace "password" with your password...
sudo mysql -e "CREATE USER 'symphony'@'localhost' IDENTIFIED BY 'password';"
sudo mysql -e "grant all privileges on symphony.* to 'symphony'@'localhost';"
sudo mysql -e 'flush privileges;'
```

Verify that you can locally login to mysql as user `symphony`:
```shell
mysql -u symphony -p symphony
# will be prompet for password
mysql> quit
```

Now we can continue installation following https://www.getsymphony.com/learn/tutorials/view/install-symphony/5/#pagehead
- point your browser to: `http://IP_OF_YOUR_WEBSERVER/install/`
- hmmm:
  ```
  Fatal error: Uncaught Error: Call to undefined function get_magic_quotes_gpc() i
  ```
- that feature of PHP 8+ ...: https://stackoverflow.com/a/65634748
- can be solved with patch below:

```diff
--- /home/ansible/symphony-2.7.10/install/lib/class.installer.php	2019-04-08 19:57:17.000000000 +0000
+++ ./install/lib/class.installer.php	2024-12-14 14:56:05.447803970 +0000
@@ -16,7 +16,7 @@
             self::$Profiler = Profiler::instance();
             self::$Profiler->sample('Engine Initialisation');
 
-            if (get_magic_quotes_gpc()) {
+            if ( function_exists('get_magic_quotes_gpc') && get_magic_quotes_gpc()) {
                 General::cleanArray($_SERVER);
                 General::cleanArray($_COOKIE);
                 General::cleanArray($_GET);
diff -ur /home/ansible/symphony-2.7.10/symphony/lib/core/class.symphony.php ./symphony/lib/core/class.symphony.php
--- /home/ansible/symphony-2.7.10/symphony/lib/core/class.symphony.php	2019-04-08 19:57:17.000000000 +0000
+++ ./symphony/lib/core/class.symphony.php	2024-12-14 14:56:42.986542013 +0000
@@ -88,7 +88,7 @@
     {
         self::$Profiler = Profiler::instance();
 
-        if (get_magic_quotes_gpc()) {
+        if (function_exists('get_magic_quotes_gpc') && get_magic_quotes_gpc()) {
             General::cleanArray($_SERVER);
             General::cleanArray($_COOKIE);
             General::cleanArray($_GET);
```

But then another error will appear:

> [!ERROR]
> Fatal error: Array and string offset access syntax with curly braces
> is no longer supported in /var/www/html/symphony/lib/toolkit/class.general.php on line 1243

Described here:
- https://stackoverflow.com/a/59158549
- basically we have to replace `$str{0}` with `$str[0]` when indexing characters in string...


