# NetBSD on Zotac Nano PC


WARNING! NetBSD 11 Beta crashes on i915 DRM driver.
Affected image:
- https://nycdn.netbsd.org/pub/NetBSD-daily/netbsd-11/20250908123501Z/images/NetBSD-11.0_BETA-amd64-install.img.gz

To boot at all you need to:
- press `2` to drop into boot prompt
- type (from https://daemonforums.org/showthread.php?t=11852)

  ```shell
  userconf disable i915drmkms
  ```
- continue boot with:
  ```shell
  boot -v
  ```

Now you should be able to proceed with install

Generally I'm not alone, more affected users in the past:
- https://gnats.netbsd.org/58504
- https://gnats.netbsd.org/53795

