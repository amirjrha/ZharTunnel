# ZharTunnel · 1.0.0-rc.3

Local verification on 14 December 2026. AMD64 ran natively on Linux. ARM64 programs ran under QEMU user-mode emulation. Each full-stack test used a temporary database and local services.

| Check | Result |
|---|---|
| TypeScript compilation, Go vet and unit tests | Passed |
| Native transport round trips with upstream engine executables | 11 passed on AMD64, including Backhaul TCPMux and Rathole Noise |
| ARM64 transport round trips | 10 passed. The upstream binary lacks native Rathole TLS. The feature check prevented its use |
| Go race detector | Passed for the AMD64 engine suite |
| Clean startup with only a panel and an agent | Passed on both architectures |
| Standalone login and authorization | First sign-in opened the dashboard. Missing authentication and malformed requests were rejected |
| Previous database test | An inactive rc.1 test database opened with its existing admin and viewer credentials. Both accounts retained their permissions and the new server record survived a restart |
| HTTPS on loopback | Passed with a temporary test certificate and a Secure, HttpOnly session cookie. Read-only changes were rejected |
| Registration and port validation | Seven server records, 13 disabled tunnel records and a 101-mapping preview succeeded. Reused pairing tokens, duplicate or occupied ports and a 513-mapping request were rejected |
| End-to-end data | Rathole Noise carried 48 additional random 4 KiB payloads across 16 workers. Traffic history and the target probe were verified |
| Recovery | Tunnel restart, disable/enable, port toggles and encrypted restore passed. A changed backup was rejected. AMD64 also switched to a standby agent and returned to the primary |
| Authentication | TOTP sign-in passed and replay was rejected |
| Chromium | Browser title, sign-in, account menu, dashboard, nine additional pages, a deployment preview, theme change and a 390 px mobile layout passed |
| Offline engine installation | Both architectures matched the expected upstream hashes and extracted executable bytes in a temporary path. Service restart was simulated |

## Scope

The tests used isolated processes and local network connections. They do not measure performance or reachability across production networks. No customer VPS, live systemd setup, public DNS, production certificates, firewall, Telegram bot or remote GitHub repository was changed or validated. Check those on the target hosts before using real traffic.
