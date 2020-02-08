[Windows Admin Center][WAC-Overview] is new way of managing Windows Servers and Hyper-V Servers using web-based interfaces.

Most important: You can manage your Hyper-V Server even from Windows Home 10 (unlike Hyper-V Manager which requires Windows Professional or higher edition).


## Target Server Requirements

You need Windows Sever 2012R2 or Windows Hyper-V Server 2012R2 or better (There is limited support for 2008R2, but I did not est it). 
- you must have installed `Hyper-V-PowerShell` feature, for example in powershell:

  ```powershell
  install-windowsfeature Hyper-V-PowerShell
  ```
- you must have installed WMF 5.1 or later
  - in case of Hyper-V Server 2012R2 you need `Win8.1AndW2K12R2-KB3191564-x64.msu`

## Windows Admin Center requirements

There are two types of installation:

1. Local client only (webserver available from localhost only) - any Desktop Windows 10 (including Home!)
1. Gateway installation - the webserver is available remotely - needs Windows Server

To install Windows Admin Center, just download and run:





[WAC-Overview]: https://docs.microsoft.com/en-us/windows-server/manage/windows-admin-center/overview
