#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ] || [ "$(uname -m)" != x86_64 ] || [ ! -f /etc/alpine-release ]; then
    printf '%s\n' 'Run as root on x86_64 Alpine Linux.' >&2
    exit 1
fi

for path in /etc/init.d/remark42 /etc/conf.d/remark42 /usr/local/bin/remark42 /var/lib/remark42; do
    if [ -e "$path" ] || [ -L "$path" ]; then
        printf 'Existing installation path: %s\n' "$path" >&2
        exit 1
    fi
done
if id remark42 >/dev/null 2>&1 || getent group remark42 >/dev/null; then
    printf '%s\n' 'The remark42 account or group already exists.' >&2
    exit 1
fi
listeners=$(ss -H -ltn 'sport = :18042')
if [ -n "$listeners" ]; then
    printf '%s\n' 'TCP port 18042 is already in use.' >&2
    exit 1
fi

templates=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
for template in remark42.initd remark42.confd.example; do
    if [ ! -r "$templates/$template" ]; then
        printf 'Missing installation template: %s\n' "$template" >&2
        exit 1
    fi
done
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
cd "$stage"

asset=remark42.linux-amd64.tar.gz
curl -fLO --retry 2 "https://github.com/umputun/remark42/releases/download/v1.19.0/$asset"
printf '%s  %s\n' c9f0f07623e4dc9119dc4f91b5d3bb513322caa381dc1a33e8788816a738e12f "$asset" |
    sha256sum -c -
tar -xzf "$asset" remark42.linux-amd64

umask 077
signing_secret=$(openssl rand -hex 32)
admin_password=$(openssl rand -hex 32)
cp "$templates/remark42.confd.example" remark42.confd
printf "\nexport SECRET='%s'\nexport ADMIN_PASSWD='%s'\n" \
    "$signing_secret" "$admin_password" >> remark42.confd

install -m 0755 remark42.linux-amd64 /usr/local/bin/remark42
addgroup -S remark42
adduser -S -D -H -h /var/lib/remark42 -s /sbin/nologin -G remark42 remark42
install -d -m 0700 -o remark42 -g remark42 /var/lib/remark42
install -m 0755 "$templates/remark42.initd" /etc/init.d/remark42
install -m 0600 remark42.confd /etc/conf.d/remark42
rc-service remark42 start
response=$(curl --retry 5 --retry-connrefused -fsS http://127.0.0.1:18042/ping)
if [ "$response" != pong ]; then
    printf '%s\n' 'The local Remark42 health check did not return pong.' >&2
    exit 1
fi
printf '%s\n' 'Remark42 is healthy on http://127.0.0.1:18042.'
rc-update add remark42 default
