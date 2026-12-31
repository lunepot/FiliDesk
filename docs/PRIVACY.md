# Privacy

FiliDesk is a remote-desktop client. This document describes what data the
app handles and where it goes, so you can decide how to deploy it.

## Connections

- Each installation generates its own ID and key pair locally. There is no
  FiliDesk account and no sign-up.
- To find each other, peers contact a rendezvous server; when a direct
  peer-to-peer connection is not possible, traffic is relayed. Session
  content (screen, input, files, audio, clipboard) is end-to-end encrypted
  between the two peers: rendezvous and relay servers cannot read it, but
  they do see connection metadata such as IP addresses, peer IDs, and timing.
- FiliDesk ships configured to use the public rendezvous/relay
  infrastructure of the upstream RustDesk project. If that is not acceptable
  for your use, configure your own server under
  **Settings → Network** (ID/relay server) — self-hosting is fully supported
  and the app works the same way.
- On a local network, peers can also discover and connect to each other
  directly (LAN discovery), without any server.

## Data stored on your device

- Configuration, recent peers, address book entries, and logs are stored
  locally in the app's configuration directory. They are not uploaded by
  FiliDesk.
- A permanent password, if you set one, is stored hashed. One-time passwords
  are generated on the device and change regularly.
- Session recordings, if you enable them, are saved locally.

## Updates

FiliDesk checks the project's GitHub Releases for newer versions. That
request goes to `api.github.com` and includes no personal data beyond what
any HTTPS request reveals (such as your IP address).

## Optional features

- The MCP server is disabled unless you enable it. When enabled, a local MCP
  client can request connections through FiliDesk; every connection and
  control request needs your explicit approval, and no network port is
  opened.
- Features that use third-party services (for example, an account/address
  book server you configure yourself) only contact the servers you set.

## Questions

Privacy questions and concerns can be raised in
[GitHub Issues](https://github.com/lunepot/FiliDesk/issues). For security
vulnerabilities, please follow [SECURITY.md](SECURITY.md) instead of opening
a public issue.
