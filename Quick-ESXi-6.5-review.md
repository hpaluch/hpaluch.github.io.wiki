I had intention to install ESXi 6.5 on spare disk of my old PC. ESXi 5.1  worked quite well there.

I like these features of ESXi (when compared to other hypervisors):
* _real_ memory overcommit - ESXi allows VMs to allocate more memory than the free memory on ESXi server.
  It uses ballooning and VM swapping to overcome memory exhaustion problem.
* _reliable_ pause function - ESXi is able to reliably pause and resume VMs (this works much better than suspend
  on most notebooks - whether is it just coin flip chance if the notebook will really resume or just lockup).
  It is very handy when you need to reboot server and reduce VMs unavailability to shortest possible time on single server.
* virtual disks can be shared among VMs even when underlying storage is old SATA disk (which does
  not support sharing at all). This feature is handy when testing software that requires shared
  storage (for example Oracle RAC - I tested this even on ESXi 3.5 years ago - last version ESXi
  that worked on 32-bit CPUs)
* easy creation and managmenet of virtual switches - again it can be used to test misc cluster software
  (which often requires dedicated Heart-Beat network)

> NOTE: 
>
> Although I mentioned _cluster_ several times I _don't_ recommend clusters for _production_. In my experience
> cluster very often _reduces_ availability because of complexity and fragility (proper cluster behavior
> strongly depends on many timeout settings and proper fencing which is often nearly impossible to achieve).

However - my `AMD X2` CPU is no longer supported by ESXi 6.5 (it's fatal installation error).
So farewell VMware ...

You can read more about this for example on https://www.reddit.com/r/vmware/comments/5ec5vl/esxi_65_the_cpu_in_this_host_is_not_supported_by/

