# ProxmoxBar

Monitor your Proxmox VE servers and control VMs and containers from the macOS menu bar.

[Fork releases](https://github.com/lfatal1ty/proxmoxbar-macos/releases) · [Source](#build-from-source) · [Original project](https://github.com/ryzenixx/proxmoxbar-macos)

<p align="center">
  <img src=".github/assets/machines.png" alt="ProxmoxBar dashboard showing virtual machines and containers" width="320">
  <img src=".github/assets/storage.png" alt="ProxmoxBar storage view showing datastore usage" width="320">
</p>

## What it does

- Switch between servers and check node health, CPU, memory and storage.
- Search and sort VMs and containers. Start, shut down, restart, force stop or resume them from the panel.
- Get notifications for guest and node status changes across your servers.
- Add a desktop widget for a server, or show cluster CPU or the running guest count in the menu bar.

## Install

This fork requires **macOS 15 or later**. Install its first direct Release build manually. In Settings, use **Check Now** or enable hourly Sparkle checks. Only signed releases listed in this fork's appcast are offered. Debug and App Store builds do not use Sparkle.

### Publishing a local update

Increase CURRENT_PROJECT_VERSION and MARKETING_VERSION in Configuration/Shared.xcconfig before building. Sign and notarize the direct build with your Apple credentials. Put only ProxmoxBar.dmg in a fresh directory. With Sparkle's tools on PATH and the fork's signing key in Keychain, run from the project root:

```sh
bash scripts/fork-appcast.sh /path/to/directory
```

Upload that exact DMG to the matching GitHub release before committing appcast.xml to main. The inherited Actions release workflow separately requires a configured Xcode runner, Apple credentials and MACOS_SPARKLE_PRIVATE_KEY.

## Connect a server

Enter your server's HTTPS address, token ID and token secret. A typical address is `https://pve.example.net:8006` and a token ID looks like `proxmoxbar@pve!menubar`. If macOS asks for local network access, allow it so the app can reach your server.

### Create a restricted API token

In the Proxmox VE web interface:

1. Under **Datacenter → Permissions → Roles**, create a role named `ProxmoxBar` with the privileges below.
2. Under **Users**, create `proxmoxbar` in the Proxmox VE authentication server realm. Assign the role to that user at `/` with **Propagate** enabled.
3. Under **API Tokens**, create a token for `proxmoxbar@pve`. With **Privilege Separation** enabled, grant the token the same role and scope. Alternatively, disable separation to inherit the dedicated user's permissions.
4. Copy the secret when Proxmox shows it. ProxmoxBar uses the token for API requests and stores the secret in the macOS Keychain.

| Privilege | Used for |
| --- | --- |
| `VM.Audit` | Reading VM and container state |
| `VM.PowerMgmt` | Running power actions |
| `Sys.Audit` | Reading node status |
| `Datastore.Audit` | Reading storage usage |

### Verify the certificate

A default Proxmox VE certificate is signed by the cluster's own CA. If macOS does not recognize it, ProxmoxBar shows its SHA-256 fingerprint before you connect. Compare the fingerprint with the certificate on the node you intended to add, using a trusted connection.

## Build from source

Open [ProxmoxBar.xcodeproj](ProxmoxBar.xcodeproj) in **Xcode 27 or later**, select **ProxmoxBar**, then press **⌘R**. Xcode resolves Sparkle through Swift Package Manager. Use **ProxmoxBar MAS** for the App Store build.

[Contributing](CONTRIBUTING.md) · [Privacy](PRIVACY.md) · [Security](.github/SECURITY.md) · [MIT License](LICENSE)
