# Troubleshooting

## macOS permissions

FiliDesk needs two system permissions to be controlled remotely:

1. **Screen Recording** — System Settings → Privacy & Security → Screen
   Recording → enable FiliDesk.
2. **Accessibility** — System Settings → Privacy & Security → Accessibility
   → enable FiliDesk (needed to inject mouse and keyboard input).

For some features you may also be asked for **Input Monitoring** or
**Microphone** access. If a permission prompt does not appear, add FiliDesk
manually with the **+** button in the relevant Privacy & Security pane, then
restart the app.

## Linux: X11 required for full control

On Linux, full remote control (including the login screen) requires an X11
session. Under Wayland, screen capture is limited by the compositor and some
features — remote login screen, certain input methods, privacy mode — are
unavailable.

- At the login screen, choose an **Xorg/X11** session (often labelled
  "Ubuntu on Xorg" or similar) before signing in.
- To reach the login screen itself remotely, FiliDesk must be installed as a
  system service rather than run as a portable app.
- Headless machines need a virtual display or an X server running; without
  one there is nothing to capture.

## Windows: UAC prompts

When FiliDesk runs as a portable executable, it cannot interact with
elevated windows or UAC prompts on the remote side. Install FiliDesk to the
system (the app offers this on first run) so the service can handle secure
desktop prompts.

## Connection problems

- **"ID does not exist" / peer offline** — check that FiliDesk is running on
  the other machine and that both sides can reach the rendezvous server
  (outbound UDP/TCP 21116–21119 for the public infrastructure), or configure
  your own server under Settings → Network.
- **Slow or relayed connection** — a relay is used when a direct connection
  fails, usually because of strict NAT or firewalls. Opening/forwarding the
  ports above, or placing both peers on the same LAN, usually restores a
  direct connection.
- **Wrong password** — one-time passwords rotate; read the current one from
  the remote home screen, or set a permanent password under
  Settings → Security for unattended access.

## Getting help

If none of this helps, open an issue with your platform, FiliDesk version,
and relevant logs:
<https://github.com/lunepot/FiliDesk/issues>
