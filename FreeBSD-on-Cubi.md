# FreeBSD on Cubi

Trying to boot FreeBSD 14.1 on MSI `Cubi 5 12M` PC (see [[Cubi]]).

Right at boot FreeBSD freezes after UART detection. Looking into:
- https://forums.freebsd.org/threads/boot-hangs-on-cherrytrail-uefi-system-installer-preinstalled-stick-no-dmesg-written.57321/

So you have to do that at Boot:
- press ESC to get boot prompt (`?`)
- run `show` to see uart variables
- now we will follow forum post:
  - type `unset hint.uart.1.at`
  - type `boot` to continue boot

Before reboot you  should run "Last minute shell" and
remove `hint.uart.1.at=xxxx` from `/boot/device.hints`

# Resources

* [[Cubi]]
* https://forums.freebsd.org/threads/boot-hangs-on-cherrytrail-uefi-system-installer-preinstalled-stick-no-dmesg-written.57321/

