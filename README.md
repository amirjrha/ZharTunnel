<p align="center">
  <img src="assets/mark.svg" width="60" height="60" alt="">
</p>
<h1 align="center">ZharTunnel</h1>
<p align="center">Manage tunnels, ports and traffic across your Linux servers.</p>
<p align="center">
  <a href="https://github.com/amirjrha/ZharTunnel/releases">Releases</a> &nbsp;·&nbsp;
  <a href="#installation">Installation</a> &nbsp;·&nbsp;
  <a href="README.fa.md">راهنمای فارسی</a> &nbsp;·&nbsp;
  <a href="TEST_REPORT.md">Test report</a>
</p>

![ZharTunnel dashboard showing a connected server, a running tunnel and live traffic](assets/dashboard.png)

ZharTunnel connects a self-hosted control panel to agents on your servers. Start with Rathole Noise or select a Backhaul transport such as TCPMux. Preview port mappings before deploying, follow live traffic and switch to a standby server when the primary goes offline.

## Installation

Use **ZharTunnel.zip** on both hosts. It includes the panel and agent for Linux AMD64 and ARM64. Extract the archive into a new folder, then open a terminal in the folder containing `install.sh`.

| Host | Role | Verification command |
| --- | --- | --- |
| Panel | Dashboard and tunnel listeners | `bash install.sh panel --check` |
| Agent | Local service connections | `bash install.sh agent --check` |

Each command verifies the package without installing a service.

<details>
<summary>Preview the dashboard on a Linux computer</summary>

Run `bash try.sh` as an ordinary user. Set a temporary password, then visit `http://127.0.0.1:8844` on the same computer and sign in as `admin`. Press Ctrl+C to discard the temporary data. The preview runs without a system service or tunnel engines.

</details>

### Connect two servers

Use a supported Linux system with systemd, Bash, OpenSSL, coreutils, curl, CA certificates, tar, unzip, useradd and runuser. Download from a trusted source and confirm the archive digest independently when available. The bundled public key checks package consistency and provides the initial update pin.

1. On the panel host, point a DNS name to the server and prepare a reverse proxy for HTTPS. Replace the example hostname in `Caddyfile.example`. Route the entire site to `127.0.0.1:8844`. Overwrite the X-Real-IP header with the actual peer address. Keep port 8844 private. The installer leaves the proxy and firewall unchanged.
2. Run these commands on the panel host.

```bash
bash install.sh panel --check
sudo bash install.sh panel
sudo zhartunnel engines
sudo zhartunnel status
```

3. Supply the exact browser origin, for example `https://panel.example.org` without a trailing slash. For the hub, enter a directly reachable DNS name or IPv4 address for the panel host. Choose a unique 14–256 byte password. A blank origin enables loopback-only access for local use.
4. Open the HTTPS origin, sign in as `admin` and enable two-factor authentication in Settings. Select **Add server**, enter a name and select **Create enrollment**. Each token can be used once within ten minutes. Keep the token private.
5. On the agent host, use the same release. Supply the panel HTTPS origin and the token.

```bash
bash install.sh agent --check
sudo bash install.sh agent
sudo zhartunnel engines
sudo zhartunnel status
```

6. Wait for the server to appear online. Use **New tunnel**, choose the server and select **Recommended** for Rathole Noise. A mapping such as `8080 -> 9000` connects the service port on the panel host to port 9000 on the agent's loopback interface. Use distinct control and service ports.
7. The local listener is the default. A remote agent needs a reachable control port. Before enabling the all-IPv4 option, restrict the control port to your agents and the service ports to the intended clients. The option affects both port types. Verify the mapping by connecting to the intended service. A green process indicator alone cannot establish end-to-end reachability.

### Ports and transports

A tunnel supports up to 512 mappings, with ports in the range 1024–65535. Duplicate, reserved and occupied ports are rejected. Host and network resources determine how many tunnels can run concurrently. Keep plain transports within trusted networks. The standard ARM64 Rathole build lacks native TLS. Noise is available on both architectures.

<details>
<summary>Offline engine installation</summary>


Backhaul and Rathole run as separate executables. `sudo zhartunnel engines` retrieves the pinned versions from upstream, verifies SHA-256 and restarts the service. Alternatively, download the two original archives for your architecture on another machine. Copy them unchanged to one directory on the server and run `sudo zhartunnel engines /absolute/path/to/archives`.

| Architecture | [Backhaul 0.7.2](https://github.com/Musixal/Backhaul/releases/tag/v0.7.2) | [Rathole 0.5.0](https://github.com/rathole-org/rathole/releases/tag/v0.5.0) |
|---|---|---|
| AMD64 | `backhaul_linux_amd64.tar.gz` | `rathole-x86_64-unknown-linux-gnu.zip` |
| ARM64 | `backhaul_linux_arm64.tar.gz` | `rathole-aarch64-unknown-linux-musl.zip` |

</details>

## Administration

Run `sudo zhartunnel` for the terminal menu. Use `sudo zhartunnel help` for all commands. A host runs one role. Configuration lives in `/etc/zhartunnel/service.env`. The service uses its own account and stores data in `/var/lib/zhartunnel`. Keep server data and secrets outside repositories. Optional Telegram notifications are off by default.

| Command after `sudo zhartunnel` | Purpose |
|---|---|
| `status`, `logs`, `info` | Inspect the service and origin |
| `viewer` | Set a read-only panel password |
| `reset-password`, `reset-otp` | Recover access on the panel host |
| `enroll` | Pair an existing agent with a fresh token |
| `backup` | Create an encrypted panel configuration snapshot |
| `restore /absolute/path/backup.zht` | Replace tunnel, server and settings records after confirmation |

## Backup and upgrade

Store snapshots and a separate protected copy of `storage.key`. Keep a secure copy of the full service directory, configuration, old executable and unit before any migration. Stop the service before copying a live database. A panel configuration restore preserves the current user credentials. Snapshots exclude the traffic table. The agent has separate identity data in `agent.json`.

The installer refuses to overwrite an existing installation. On an already installed host, `sudo zhartunnel update /path/to/extracted-release` accepts a matching signing key and replaces only the service binary. This package uses a new, one-time distribution key. A previous release will reject the new signature. For an earlier installation, use an isolated migration with a verified backup and the matching storage key. Check the copy before switching traffic. An rc.1 panel database opened with this version automatically drops obsolete access records. Existing snapshots remain unchanged.

---

<p align="center">Developed by <strong>AmirJrh</strong> &nbsp;·&nbsp; ZharNet &nbsp;·&nbsp; v1.0.0-rc.3</p>
<p align="center"><a href="THIRD_PARTY_NOTICES.md">Third-party notices</a></p>
