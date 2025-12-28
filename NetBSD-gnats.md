# NetBSD GNATS install

GNATS is "GNU Problem Report Management System" and is probably 
used on https://www.netbsd.org/support/query-pr.html

In this article I will try to install it locally.

Tested OS: NetBSD 11 Beta, from: https://nycdn.netbsd.org/pub/NetBSD-daily/netbsd-11/20251223184838Z/

First I installed `gnats` package using:
```shell
which pkgin || \
 PKG_PATH="https://cdn.NetBSD.org/pub/pkgsrc/packages/NetBSD/$(uname -p)/$(uname -r|cut -f '1 2' -d.|cut -f 1 -d_)/All" pkg_add pkgin
# pinfo is user-friendly reader for GNU Info manuals,
# use "pinfo gnats" to read GNATS documentation
pkgin install gnats pinfo
```

Now we have to follow manual + do few additional steps:

1. add to `/etc/services` (see https://gnats.netbsd.org/cgi-bin/query-pr-single.pl?number=59867)

   ```
   support         1529/tcp        # GNATS
   ```

2. rebuild services database (surprise for non-BSD users):

   ```shell
   services_mkdb
   ```

3. Append to `/etc/inetd.conf` (following install message):

   ```
   # gnats
   support stream  tcp     nowait  gnats   /usr/pkg/libexec/gnats/gnatsd   gnatsd
   support        stream  tcp6    nowait  gnats   /usr/pkg/libexec/gnats/gnatsd   gnatsd
   ```
   (I added IPv6 listen port to existing IPv4 port).

4. Restart `inetd(8)` with: `/etc/rc.d/inetd restart`

5. Verify that there are no error messages in `/var/log/messages`

6. Append to `/etc/crontab` (following install message):

```
*/5 * * * * /usr/pkg/libexec/gnats/queue-pr -r
```

7. Append to `/etc/mail/aliases` (following install message):

```
gnats-admin:    postmaster
bugs:           "| /usr/pkg/libexec/gnats/queue-pr -q"
query-pr:       "| /usr/pkg/libexec/gnats/mail-query"
```

8. Run `newaliases` to update aliases database (first look to console,
   postfix may do this for you automatically).


9. Now we should create default db, but...

```shell
su - gnats /usr/pkg/libexec/gnats/mkdb default
/usr/pkg/libexec/gnats/mkdb: domkdir: chown: not found
/usr/pkg/libexec/gnats/mkdb: domkdir: chown: not found
/usr/pkg/libexec/gnats/mkdb: domkdir: chown: not found
/usr/pkg/libexec/gnats/mkdb: domkdir: chown: not found
/usr/pkg/libexec/gnats/mkdb: domkdir: chown: not found
Copying default files from /usr/pkg/share/gnats/defaults
/usr/pkg/libexec/gnats/mkdb: docp: chown: not found
/usr/pkg/libexec/gnats/mkdb: docp: chown: not found
/usr/pkg/libexec/gnats/mkdb: docp: chown: not found
cp: /usr/pkg/share/gnats/defaults/gnatsd.user_access: No such file or directory
Can't copy file /usr/pkg/share/gnats/defaults/gnatsd.user_access to /var/db/gnats/gnatsdb/gnats-adm/gnatsd.user_access, exiting
```

To fix `chown: not found` apply following patch:
```diff
diff -u usr/pkg/libexec/gnats/mkdb.orig usr/pkg/libexec/gnats/mkdb
--- usr/pkg/libexec/gnats/mkdb.orig     2025-12-28 11:55:53.704430031 +0100
+++ usr/pkg/libexec/gnats/mkdb  2025-12-28 11:56:52.590295693 +0100
@@ -22,7 +22,8 @@
 # along with GNU GNATS; see the file COPYING.  If not, see
 # <http://www.gnu.org/licenses/>.
 
-PATH="/usr/pkg/libexec/gnats:/usr/pkg/sbin:/usr/pkg/bin:/bin:/usr/bin:${PATH}"
+# /sbin PATH required for chown
+PATH="/usr/pkg/libexec/gnats:/usr/pkg/sbin:/sbin:/usr/pkg/bin:/bin:/usr/bin:${PATH}"
 export PATH
 
 GNATS_USER=gnats
```

To fix `No such file or directory`:
```shell
cp /usr/pkg/share/examples/gnats/*_access /usr/pkg/share/gnats/defaults/
```


And rerun command with:
```shell
rm -rf /var/db/gnats/gnatsdb
su - gnats /usr/pkg/libexec/gnats/mkdb default

  Copying default files from /usr/pkg/share/gnats/defaults
```

You can now test, whether `gnats` daemon works:
```shell
telnet localhost 1529
# try: dbls
# try: quit
```

