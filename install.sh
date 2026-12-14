#!/usr/bin/env bash
# Run from an extracted, trusted release. No remote shell pipelines.
set -euo pipefail
umask 077
cd "$(dirname "$(realpath "$0")")"
role=${1:-panel}
case "$role" in panel|agent) ;; *) echo 'Usage: install.sh panel|agent [--check]';exit 2;; esac
[[ $# -le 2 && ( $# -lt 2 || $2 = --check ) ]] || { echo 'Usage: install.sh panel|agent [--check]';exit 2; }
case $(uname -m) in x86_64) arch=amd64;; aarch64|arm64) arch=arm64;; *) echo 'Unsupported architecture';exit 1;;esac
test "$(uname -s)" = Linux
echo "ZharTunnel · $role / $arch"
for cmd in openssl sha256sum systemctl curl tar unzip;do command -v "$cmd" >/dev/null || { echo "Missing $cmd";exit 1; };done
openssl dgst -sha256 -verify release.pub -signature SHA256SUMS.sig SHA256SUMS
sha256sum --quiet -c SHA256SUMS
test -s "dist/$arch/zt-$role" || { echo 'Role unavailable in this package';exit 1; }
if [[ ${2:-} = --check ]];then echo "Verified Linux $arch / $role";exit 0;fi
for cmd in useradd runuser install;do command -v "$cmd" >/dev/null || { echo "Missing $cmd";exit 1; };done
[[ $EUID = 0 ]] || { echo 'Run with sudo';exit 1; }
test -d /run/systemd/system || { echo 'systemd required';exit 1; }
app=/opt/zhartunnel
data=/var/lib/zhartunnel
etc=/etc/zhartunnel
if [[ -e $etc/role || -e $data/storage.key || -e $data/agent.json ]];then echo 'Existing data detected. Stop here and read the backup and upgrade notes in README.md.';exit 1;fi
if ! id zhartunnel >/dev/null 2>&1; then useradd --system --user-group -d "$data" -s /usr/sbin/nologin zhartunnel;fi
install -d -m755 "$app" "$app/engines"
install -d -m700 "$etc"
install -d -m700 -o zhartunnel -g zhartunnel "$data"
cfg=$(mktemp)
trap 'rm -f "$cfg"' EXIT
echo "ZT_DATA=$data" > "$cfg"
origin(){
 local v
 read -rp "$1 (https://host, no slash): " v
 [[ $v =~ ^https://[a-zA-Z0-9.-]+(:[0-9]{1,5})?$ ]] || { echo 'HTTPS origin required' >&2;exit 2; }
 echo "$v"
}
port=8844
if [[ $role = agent ]];then
 host=$(origin 'Panel origin')
 echo "ZT_PANEL=$host" >>"$cfg"
 read -rsp 'Enrollment token: ' token;echo
 [[ $token =~ ^[A-Za-z0-9_-]{43}$ ]] || { echo 'Invalid one-time enrollment token'; exit 2; }
 printf '%s' "$token" >"$data/join"
 chown zhartunnel:zhartunnel "$data/join"
else
 read -rp "Public HTTPS origin or blank for local access: " url
 [[ -z $url || $url =~ ^https://[a-zA-Z0-9.-]+(:[0-9]{1,5})?$ ]] || exit 2
 echo "ZT_URL=${url:-http://127.0.0.1:$port}" >>"$cfg"
 echo "ZT_LISTEN=127.0.0.1:$port" >>"$cfg"
 if [[ -n $url ]];then echo 'ZT_TRUST_PROXY=1' >>"$cfg";fi
 read -rp 'Hub DNS name / IPv4 for agents: ' hub
 [[ $hub =~ ^[a-zA-Z0-9.-]+$ ]] || { echo 'Enter just a DNS name or IPv4 address.'; exit 2; }
 echo "ZT_HUB=$hub" >>"$cfg"
 read -rsp 'Initial admin password (14–256 bytes): ' pass;echo
 passbytes=$(printf %s "$pass" | wc -c)
 [[ $passbytes -ge 14 && $passbytes -le 256 && ! $pass =~ ^[[:space:]] && ! $pass =~ [[:space:]]$ ]] || { echo 'Invalid password length or whitespace'; exit 2; }
 read -rsp 'Repeat password: ' again;echo;[[ $pass = "$again" ]] || { echo 'Passwords differ'; exit 2; }
fi
install -m755 "dist/$arch/zt-$role" "$app/current"
install -m755 zhartunnel /usr/local/sbin/zhartunnel
install -m600 "$cfg" "$etc/service.env"
install -m644 release.pub "$etc/release.pub"
echo "$role" >"$etc/role"
install -m644 zhartunnel.service /etc/systemd/system/
systemctl daemon-reload
if [[ $role != agent ]];then
 printf '%s' "$pass" | runuser -u zhartunnel -- env ZT_DATA="$data" "$app/current" reset-password
 unset pass again
fi
systemctl enable --now zhartunnel
sleep 2
systemctl is-active zhartunnel
echo "Installed ZharTunnel · $role. Check with sudo zhartunnel status."
if [[ $role = panel ]];then
 echo "Sign in as admin at ${url:-http://127.0.0.1:8844}"
 if [[ -n $url ]];then echo "Route this HTTPS origin to 127.0.0.1:8844 using your reverse proxy.";fi
fi
echo "Install the tunnel engines on both hosts with sudo zhartunnel engines."
