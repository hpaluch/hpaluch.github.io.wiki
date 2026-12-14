# Various Linux LUKS notes

LUKS is used for so called Full Disk Encryption (FDE) - encryption at block device level.

# Problems

LUKS is terribly slow on regular HDD - it is not problem of encryption (CPU is mostly idle) but disk
is busy and when using `sar -dpz 1` to see utilization one can see excessive high number of tps on 
LUKS (around 10x times higher) than on target drive. Found
even this summary:

> Source: https://sovereigncloudstack.org/community_blog/performance-impact-of-disk-encryption-using-luks/
>
> However bandwidth and IOPS losses are quite big and can lead – depending on
> the I/O pattern – to about 79 % performance penalty. Worst performance losses
> were seen with sequential write (up to 79 %) followed by sequential read (up
> to 53 %).


# Performance hints

I already notice that when I just started copying files to LUKS target it was quite
fast (60MB/s from around max. 100MB/s of WD Elements 4TB USB disk) - but after few minutes
performance dropped to just around 10MB/s and stayed that forever (the only way how
to temporarily restore it was to stop copying, wait until all dirty  buffers were flushed
and start copying again - this scenario repeated)...

Finally when I tried to simulate those beginning conditions (reducing maximum
allowed dirty buffers size) - it helped considerably - performance is now still
on 60% (which is very good)...

```shell
# I have 32GB RAM - and reducing dirty buffers to around 512MB:
sysctl -w vm.dirty_background_ratio=2
sysctl -w vm.dirty_ratio=4
# more tests:
cryptsetup --perf-same_cpu_crypt refresh luks-4tb
```

Always use 4K sectors to avoid read/write amplification (default is 512 bytes), for example:
```shell
cryptsetup luksFormat --type luks2 --sector-size 4096 <device>
cryptsetup open /dev/sdb1 luks-4tb
cryptsetup --perf-no_read_workqueue --perf-no_write_workqueue refresh luks-4tb
mkfs.ext4 -L luks-wd-2tb /dev/mapper/luks-4tb
mount -o nobarrier,data=writeback,commit=60 /dev/mapper/luks-4tb /mnt/target
```


Slow write on USB target (BTRFS on LUKS) - 16MB/s on average, which is awful. That external
USB disk has typical peak rate 80MB/s.


I did 2 things:

1. disabled barriers on BTRFS temporarily using `mount -o nobarrier,remount /run/media/user/mountpoint`

2. disabled read-write workqueue - it helped but not always,
   - from: https://forums.linuxmint.com/viewtopic.php?t=394181
   
   ```shell
   # I got UUID from "lsblk -f" output
   sudo cryptsetup --perf-no_read_workqueue --perf-no_write_workqueue  refresh luks-UUID 
   sudo cryptsetup status  luks-24372d0c-a869-4826-ad91-9fa9cd6c8545

   /dev/mapper/luks-UUID is active and is in use.
     type:    LUKS1
     cipher:  aes-xts-plain64
     keysize: 512 [bits]
     key location: dm-crypt
     device:  /dev/sdb1
     sector size:  512 [bytes]
     offset:  4096 [512-byte units] (2097152 [bytes])
     size:    4294963200 [512-byte units] (2199021158400 [bytes])
     mode:    read/write
     flags:   no_read_workqueue no_write_workqueue
   ```
   

Resources
* implementing `no-(read|write)_workqueue` https://blog.cloudflare.com/speeding-up-linux-disk-encryption/
* various flags tested (mixed results): https://forums.linuxmint.com/viewtopic.php?t=394181
* using 4K sector-size: https://blog.nyman.re/2025/08/18/luks-on-nvme-from-gibs.html



