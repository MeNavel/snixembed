snixembed - proxy StatusNotifierItems as XEmbedded systemtray-spec icons (WIP)

electron has recently dropped support for the old XEmbed-based system tray
protocol, while many status bars for simple X window managers still do no not
support newer protocols like [StatusNotifierItem](https://freedesktop.org/wiki/Specifications/StatusNotifierItem/).
This project is basically a dirty hack using deprecated GTK+ StatusIcons to
proxy this new specification to the old one.

## Status
Currently supported:

- icons¹ (by pixmap and by freedesktop name)
- activation on left mouse button
- context menu on right mouse button (Menu dbusmenu or ContextMenu)
- tooltips (on hover, all markup except hyperlinks)

This is enough for electron apps like Riot and Signal, and also for most Qt
apps as the list above includes all functionality QSystemTrayIcon permits.
Please see the known issues and issue tracker if an app doesn't work properly.

¹: so-called AttentionIcons and OverlayIcons are not supported, but I have yet
to encounter software that uses this part of the spec. Qt does not support it.

## Usage
For autostarting, use `snixembed --fork` to avoid race conditions (it will wait
for the forked service to be ready before exiting).

## Building and installing
### Dependencies
- git  (make)
- make (make)
- vala (make)
- gtk+-3.0, gio-2.0, glib-2.0
- libdbusmenu-gtk3-0.4, libdbusmenu-glib-0.4 (the most recent version)

These should be packaged in most major distributions.

### Building
Simply run `make` to build and if desired `make install` to install, by default
to `/usr/bin/snixembed`.

### Packages
There is an AUR package available [here](https://aur.archlinux.org/packages/snixembed-git).

## Known issues
- ayatana/libappindicator seem to think their standard is supported when they
  see the service, and then start talking appindicator to it. Therefore they
  do not fall back to XEmbed specification, and the tray icons are broken.
  As I have not been able to find a decent specification for this standard,
  there is no real work going on in fixing this. The relevant error:
  `g_bus_watch_name: assertion 'g_dbus_is_name (name)' failed`

- some apps probe for StatusNotifierItem support not by checking for the D-Bus
  service but by checking environment variables. Exporting
  `XDG_CURRENT_DESKTOP=KDE` and `KDE_SESSION_CURRENT=5` seems to do the trick.

# Issue tracker
Issues are tracked on sourcehut: [~steef/snixembed](https://todo.sr.ht/~steef/snixembed).
