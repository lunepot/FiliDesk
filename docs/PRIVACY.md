# Privacy

FiliDesk is a remote-desktop client. This document describes what data the
app handles and where it goes, so you can decide how to deploy it. It is a
technical description of the software in this repository, not a privacy
policy for any particular operator: if you run FiliDesk for other people, or
point it at servers you operate, you are responsible for your own notices
and legal basis. See also [TERMS.md](TERMS.md).

## Connections

- Each installation generates its own ID and key pair locally. Basic
  peer-to-peer use needs no FiliDesk account and no sign-up. Optional
  account, address-book, and device-management features exist and use an
  API server (see below).
- To find each other, peers contact a rendezvous server; when a direct
  peer-to-peer connection is not possible, traffic is relayed. In a normal
  authenticated session, session content (screen, input, files, audio,
  clipboard) is encrypted between the two peers. Rendezvous and relay
  servers still see connection metadata such as IP addresses, peer IDs, and
  timing, and encryption properties depend on the mode, configuration, and
  the other peer: do not treat any remote-desktop tool as a substitute for
  your own risk assessment.
- FiliDesk ships configured to use the public rendezvous/relay
  infrastructure of the upstream RustDesk project. If that is not acceptable
  for your use, configure your own server under
  **Settings → Network** (ID/relay server) — self-hosting is supported.
- On a local network, peers can also discover and connect to each other
  directly (LAN discovery), without any server. LAN discovery announces the
  device on the local network while it is enabled.

## Account and API server (default endpoint)

- If you use account sign-in, address book sync, or related API features
  without configuring your own API server, the app resolves the API endpoint
  to the upstream default, `https://admin.rustdesk.com`. Credentials and
  account data you submit then go to that operator, under their terms, not
  to the FiliDesk project. Configure your own API server if that is not what
  you want.
- Heartbeat and system-information upload are **disabled for the public
  endpoint**. They only run against a custom (non-public) API server you or
  your administrator configure. In that case the app periodically sends a
  heartbeat (device ID, a device UUID, app version, active connection IDs)
  and, when it changes, system information: CPU model/cores, total memory,
  operating system, hostname, and — on desktop platforms — the active
  username, plus any preset device/address-book fields your administrator
  configured. The server may also push strategy/configuration options back
  to the client.
- Session recording is saved locally when you enable it. A recording-upload
  code path exists for managed deployments: when a deployment enables it,
  recordings are uploaded to the configured API server. Review your
  deployment configuration before enabling recording on machines you manage,
  and tell the people using those machines.

## Data stored on your device

- Configuration, recent peers, address book entries, trusted devices, and
  logs are stored locally in the app's configuration directory.
- A permanent password, if you set one, is stored hashed. One-time passwords
  are generated on the device and change regularly.
- Logs can contain peer IDs, IP addresses, hostnames, usernames, file paths,
  connection times, and error details. They stay on the device until you
  delete them or the app rotates them; there is no automatic upload of logs
  in the default configuration. **Before attaching logs to a bug report or
  sending them to anyone, read them and remove anything you do not want to
  share.**

## Updates

If update checking is enabled, FiliDesk checks the project's GitHub Releases
for newer versions at startup. That request goes to `api.github.com` and
reveals what any HTTPS request reveals (such as your IP address and the
request time). You can turn it off under
**Settings → General → Check for software update on startup**.

## Optional features and third parties

- The MCP server is disabled unless you enable it. When enabled, a local MCP
  client can request connections and screenshots through FiliDesk; requests
  are subject to the approval controls in the app. Review those controls
  before enabling it, and only connect MCP clients you trust: an approved
  client can see and control the remote screen within the permissions you
  grant.
- In the web build, the terminal font may be downloaded at runtime from
  Google Fonts (which reveals your IP address to Google), unless a bundled
  local font is provided by the deployment. The native mobile and desktop
  builds use a system monospace font for the terminal.
- Features that use third-party services (for example, an account/address
  book server or identity provider you configure yourself) contact the
  servers you set, under those operators' terms.

## Questions

Privacy questions and concerns can be raised in
[GitHub Issues](https://github.com/lunepot/FiliDesk/issues). Do not post
passwords, keys, tokens, or unredacted logs there. For security
vulnerabilities, please follow [SECURITY.md](SECURITY.md) instead of opening
a public issue.
