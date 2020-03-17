snixembed - proxy StatusNotifierItems as XEmbedded systemtray-spec icons (WIP)

electron has recently dropped support for the old XEmbed-based system tray
protocol, while many status bars for simple X window managers still do no not
support newer protocols like [StatusNotifierItem](https://freedesktop.org/wiki/Specifications/StatusNotifierItem/).
This project is basically a dirty hack using deprecated GTK+ StatusIcons to
proxy this new specification to the old one.

# Status
Currently supported:
- pixmap icons
- activation on left mouse button
- context menu on right mouse button
This is enough for electron apps like Riot and Signal.

# Usage
For autostarting, use `snixembed --fork` to avoid race conditions (it will wait
for the forked service to be ready before exiting).

# Known issues
- Ayatana/libappindicator seem to send objects to RegisterStatusNotifierItem
  instead of service names. I'm currently contemplating whether to support it
  or not.
- electron apps probe for StatusNotifierItem support not by checking for the
  D-Bus service but by checking environment variables. Globally exporting
  `XDG_CURRENT_DESKTOP=KDE` and `KDE_SESSION_CURRENT=5` seems to do the  trick.
