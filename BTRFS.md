# BTRFS

BTRFS is official open-source alternative to ZFS (which is licensed under CDDL and Oracle generally
does not like this open-source version anymore) from Oracle.

Benefits:
- official open-source from Oracle
- included in standard kernel (no license issues)
- very easy management and mount of sub-volumes (unlike ZFS where you have to export/import and all of complex
  tricks).

Problems:
- MySQL performance is very slow:
  - https://www.percona.com/blog/taking-a-look-at-btrfs-for-mysql/
- free space accounting is problematic (you need to enable "group quota", but enabling
  group quota will slow down whole filesystems when you have more than few snapshots...)
  - unlike that ZFS is always properly reporting both sub-volume usage and fragmentation level
- may corrupt filesystem when disk is full
- actual reported free space may not be available due fragmentation and disk filesystem
  may become full even when free space exists.
