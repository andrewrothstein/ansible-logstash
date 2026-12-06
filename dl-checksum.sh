#!/usr/bin/env sh
set -e

APP=logstash
MIRROR=https://artifacts.elastic.co/downloads/${APP}

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl() {
    ver=$1
    os=$2
    arch=$3
    archive_type=$4
    platform="${os}-${arch}"
    file="${APP}-${ver}-${platform}.${archive_type}"
    url="${MIRROR}/${file}.sha512"
    lfile="${DIR}/${file}.sha512"
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    sum=$(awk 'NR==1 {print $1}' "$lfile")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{128}$'; then
        echo "ERROR: invalid sha512 from $url" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha512:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" linux x86_64 tar.gz
    dl "$ver" linux aarch64 tar.gz
    dl "$ver" darwin x86_64 tar.gz
    dl "$ver" darwin aarch64 tar.gz
    dl "$ver" windows x86_64 zip
}

for v in "${@:-9.5.7}"; do
    dl_ver "$v"
done
