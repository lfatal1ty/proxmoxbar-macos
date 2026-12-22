#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
account=lfatal1ty.proxmoxbar-macos
repo=https://github.com/lfatal1ty/proxmoxbar-macos
version=$(awk '/^MARKETING_VERSION = / {print $3}' Configuration/Shared.xcconfig)
build=$(awk '/^CURRENT_PROJECT_VERSION = / {print $3}' Configuration/Shared.xcconfig)
key=$(awk '/^SPARKLE_PUBLIC_ED_KEY = / {print $3}' Configuration/Direct.xcconfig)
dmg="${1:?Specify the directory containing ProxmoxBar.dmg}/ProxmoxBar.dmg"
[[ -s "$dmg" ]] || { echo "Missing or empty $dmg" >&2; exit 1; }
[[ -n "$key" && "$(generate_keys --account "$account" -p)" == "$key" ]] || {
    echo "Sparkle signing key does not match the app" >&2
    exit 1
}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$dmg" "$tmp/ProxmoxBar.dmg"
prefix="$repo/releases/download/v$version/"
generate_appcast --account "$account" --download-url-prefix "$prefix" --link "$repo" "$tmp"
python3 - "$tmp/appcast.xml" "$prefix" "$version" "$build" <<'PY'
import sys
import xml.etree.ElementTree as ET

path, prefix, version, build = sys.argv[1:]
ns = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
item, = ET.parse(path).findall("./channel/item")
asset = item.find("enclosure")
if (asset.get("url") != prefix + "ProxmoxBar.dmg" or not asset.get(ns + "edSignature")
        or item.findtext(ns + "shortVersionString") != version
        or item.findtext(ns + "version") != build):
    sys.exit("Unexpected download URL, signature or version")
for old in ET.parse("appcast.xml").findall("./channel/item"):
    if int(old.findtext(ns + "version")) >= int(build):
        sys.exit("Increase CURRENT_PROJECT_VERSION first")
PY
cp "$tmp/appcast.xml" appcast.xml
