Here are few commands that you may find useful.


## Commands on AD client machine

All commands below were tested on XP SP3 joined to AD domain
logged with domain user.

To see your AD account details and membership:

```cmd
net user %username% /domain
```
> WARNING!
> 
> The `Local Group Memberships` seems to be unreliable - there is no membership shown 
> for domain user even when it is NOT empty. 
> Therefore user rather gui app `compmgmt.msc` - node `Local Users and Groups`

To see applied policies:
```cmd
gpresult
```
Apply policies
```cmd
gpupdate /force
```

# Resources

* using `gpresult`:
  - https://blogs.technet.microsoft.com/musings_of_a_technical_tam/2012/02/15/group-policy-basics-part-2-understanding-which-gpos-to-apply/
* working example on using simple group policy object
  - https://mizitechinfo.wordpress.com/2013/08/06/simple-guide-implementing-group-policy-in-windows-server-2012-r2/

