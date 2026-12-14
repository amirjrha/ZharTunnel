#!/usr/bin/env bash
# Disposable preview. No host configuration, external service or account needed.
set -euo pipefail
umask 077
cd "$(dirname "$(realpath "$0")")"
[[ $(uname -s) = Linux ]] || { echo 'This preview runs on Linux.'; exit 1; }
case $(uname -m) in x86_64) arch=amd64;; aarch64|arm64) arch=arm64;; *) echo 'Unsupported architecture'; exit 1;; esac
openssl dgst -sha256 -verify release.pub -signature SHA256SUMS.sig SHA256SUMS
sha256sum --quiet -c SHA256SUMS
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
install -m755 "dist/$arch/zt-panel" "$tmp/panel"
preview() {
 env -i PATH="$PATH" ZT_BIN="$tmp/engines" ZT_DATA="$tmp/data" ZT_HUB=127.0.0.1 ZT_LISTEN=127.0.0.1:8844 "$tmp/panel" "$@"
}
read -rsp 'Choose a temporary admin password (14–256 bytes): ' pass;echo
bytes=$(printf '%s' "$pass" | wc -c)
[[ $bytes -ge 14 && $bytes -le 256 && ! $pass =~ ^[[:space:]] && ! $pass =~ [[:space:]]$ ]] || { echo 'Invalid password length or whitespace.'; exit 2; }
printf '%s' "$pass" | preview reset-password
unset pass
echo 'ZharTunnel · http://127.0.0.1:8844 · user admin'
echo 'Temporary panel preview. Press Ctrl+C to stop and discard the preview data.'
preview
