I recently upgraded my old computer (now used mainly for experiments) with:
- AMD X2 (64-bit 2 core CPU)
- 8GB RAM
- 200GB SATA disk as playground


I decided to install ESXi there. I sticked to version 5.1 for these reasons:
- it is last version where "fat" `vSphere Client` is fully supported
- it supports VM version up to 9, which is also (accidently) version used by HashiCorp packer https://web.archive.org/web/20191001172136/https://www.packer.io/docs/builders/vmware-iso.html
- it works pretty well with my HW (AMD X2, and NVidia LAN cards).

Why not use ESXi 5.5?
- `vSphere Client` striped some features (for example edit of new VM version properties)
  but **without giving any alternative** (for free ESXi users - without vCenter)

Why not use ESXi 6.0
- phasing out my AMD X2 CPU
- switched to Web Client only with very poor experience

Why not use ESXi 6.5
- AMD X2 CPU not supported
- Web clients still sucks - especially Download and Upload of OVF files (My God!)

# Where to get it

TODO












