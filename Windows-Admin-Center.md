[Windows Admin Center][WAC-Overview] is a new way of managing Windows Servers and Hyper-V Servers and even Windows 10 Desktops using web-based interface. You no longer need MMC and/or RSAT capable host.

Most important: You can manage your `Hyper-V Server` even from `Windows Home 10` (unlike `Hyper-V Manager` which requires Windows Professional or higher edition).

I have tested it on following configuration:
- managed target: `Hyper-V Server 2012R2`, running on `AMD X2, K9N Platinum` - please see [[Running Hyper-V Server on K9N Platinum]]
- client host: `Windows 10 Home N`, running on `Zotac PC`

[[files/wac-x2.png|alt=Windows Admin Center in Action!]]

[Click here to see image in full resolution](https://raw.githubusercontent.com/wiki/hpaluch/hpaluch.github.io/files/wac-x2.png)

NOTE: You are managing even Linux guest with RDP :-)

## Target Hyper-V Server Requirements

NOTE: I tested it on Hyper-V Server target only (not other Windows edition).
However you can manage also other edition of windows (including Windows 10
desktops) - please see: [What is Windows Admin Center?][whatis-wac]

You need `Hyper-V Server 2012 R2` or better (There is limited support for 2008R2, but I did not test it). 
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


[whatis-wac]: https://docs.microsoft.com/en-us/windows-server/manage/windows-admin-center/understand/what-is
[wac-download]: https://www.microsoft.com/en-us/evalcenter/evaluate-windows-admin-center
[Windows Admin Center]: https://www.microsoft.com/en-us/cloud-platform/windows-admin-center
[prepare-env]: https://docs.microsoft.com/en-us/windows-server/manage/windows-admin-center/deploy/prepare-environment
[WAC-Overview]: https://docs.microsoft.com/en-us/windows-server/manage/windows-admin-center/overview
[install-wmf]: https://docs.microsoft.com/en-us/powershell/scripting/wmf/setup/install-configure?view=powershell-7
