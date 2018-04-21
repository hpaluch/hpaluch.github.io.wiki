I had intention to install ESXi 6.5 on spare disk of my old PC. ESXi 5.1  worked quite well there.

I like these features of ESXi (when compared to other hypervisors):
* _real_ memory overcommit - ESXi allows VMs to allocate more memory than the free memory on ESXi server.
  It uses ballooning and VM swapping to overcome memory exhaustion problem.
* _reliable_ pause function - ESXi is able to reliably pause and resume VMs (this works much better than suspend
  on most notebooks - whether is it just coin flip chance if the notebook will really resume or just lockup).
  It is very handy when you need to reboot server and reduce VMs unavailability to shortest possible time on single server.

However - my `AMD X2` CPU is no longer supported by ESXi 6.5 (it's fatal installation error).
So farewell VMware ...

You can read more about this for example on https://www.reddit.com/r/vmware/comments/5ec5vl/esxi_65_the_cpu_in_this_host_is_not_supported_by/

