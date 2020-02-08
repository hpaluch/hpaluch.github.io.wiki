[Windows Admin Center][WAC-Overview] is new way of managing Windows Servers and Hyper-V Servers using web-based interfaces.

Most important: You can manage your Hyper-V Server even from Windows Home 10 (unlike Hyper-V Manager which requires Windows Professional or higher edition).

I have tested it on following configuration:
- managed target: `Hyper-V Server 2012R2`, running on `AMD X2, K9N Platinum` - please see [[Running Hyper-V Server on K9N Platinum]]
- client host: `Windows 10 Home N`, running on `Zotac PC`

[[files/wac-x2.png|alt=Windows Admin Center in Action!]]

## Target Server Requirements

You need Windows Sever 2012R2 or Windows Hyper-V Server 2012R2 or better (There is limited support for 2008R2, but I did not test it). 
- you must have installed `Hyper-V-PowerShell` feature, for example in powershell:

  ```powershell
  install-windowsfeature Hyper-V-PowerShell
  ```
- you must have installed `WMF 5.1` or later
  - download it [here][install-wmf]
  - in case of `Hyper-V Server 2012R2` you need `Win8.1AndW2K12R2-KB3191564-x64.msu`

Please see [Prepare your environment for Windows Admin Center][prepare-env] for detailed instructions.

## Windows Admin Center requirements

There are two types of installation:

1. Local client only (webserver available from localhost only) - any Desktop Windows 10 (including Home!) can be used
1. Gateway installation - the webserver is available remotely - needs Windows Server

To install [Windows Admin Center][Windows Admin Center], just download and run it
from [Microsoft Evaluation Center][wac-download]



[wac-download]: https://www.microsoft.com/en-us/evalcenter/evaluate-windows-admin-center
[Windows Admin Center]: https://www.microsoft.com/en-us/cloud-platform/windows-admin-center
[prepare-env]: https://docs.microsoft.com/en-us/windows-server/manage/windows-admin-center/deploy/prepare-environment
[WAC-Overview]: https://docs.microsoft.com/en-us/windows-server/manage/windows-admin-center/overview
[install-wmf]: https://docs.microsoft.com/en-us/powershell/scripting/wmf/setup/install-configure?view=powershell-7
