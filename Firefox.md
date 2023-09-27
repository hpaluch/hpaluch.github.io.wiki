# Firefox

My notes regarding Firefox browser.

## How to enable scrollbars and arrows

New Firefox follows painful trend to hide scrollbars and even when
they appear there are now arrow buttons, making it really bad
when mouse-wheel does not work...

To correct this (at least on Linux) you have to:
- enter `about:config` in Address bar
- to show always scrollbars, search `layout.testing.overlay-scrollbars.always-visible`
  and set it to `true` (from: https://superuser.com/questions/1720362/firefox-scroll-bar-disappearing)
- to enable arrows buttons,
   search `widget.non-native-theme.gtk.scrollbar.allow-buttons` and set it to `true`
  (from: https://forums.linuxmint.com/viewtopic.php?t=330849)
- restart Firefox

Please note that in my case it does not help to set 
`System Settings -> Appearance -> Show scroll bars.`
in Firefox Settings.

