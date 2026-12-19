#!/bin/bash
# Prepare one app release for the public download repository.
#
# Usage: scripts/publish-release.sh <app> <zip>
#   <app>  catalog id (power3d, powerscan, powerslicer, powerprint, powercut)
#          or powerlauncher (PowerSuite: its entry keeps this id and Power Launcher.app,
#          for copies from before 0.4.0; pass the PowerLauncher-<version> zip)
#   <zip>  the release zip, with the .app at its top level
#
# It reads the version and bundle identifier from the app inside the zip, computes the
# zip's SHA-256 and size, updates catalog.json (version, url, sha256, size; PowerSuite's
# own entry is added if missing), writes SHA256SUMS beside the zip, and prints the
# `gh release create` command to run. It runs nothing on GitHub itself.
#
# Release files are named <App name without spaces>-<version>-macos-arm64.zip plus
# SHA256SUMS, for example PowerSlicer-0.1.36-alpha-macos-arm64.zip. PowerSuite's release also
# carries PowerSuite-<version>-macos-arm64.zip (the same app as PowerSuite.app): add it and
# its SHA256SUMS line to the release by hand.
set -euo pipefail
REPO="PowerPickle/power-apps"
here="$(cd "$(dirname "$0")/.." && pwd)"
app="${1:?usage: publish-release.sh <app> <zip>}"
zip="${2:?usage: publish-release.sh <app> <zip>}"
[ -f "$zip" ] || { echo "no such file: $zip" >&2; exit 2; }
zip="$(cd "$(dirname "$zip")" && pwd)/$(basename "$zip")"

work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
plist_path="$(/usr/bin/unzip -Z1 "$zip" | grep -E '^[^/]+\.app/Contents/Info\.plist$' | head -1 || true)"
[ -n "$plist_path" ] || { echo "the zip has no .app at its top level" >&2; exit 1; }
/usr/bin/unzip -p "$zip" "$plist_path" > "$work/Info.plist"
read_plist() { /usr/bin/plutil -extract "$1" raw -o - "$work/Info.plist" 2>/dev/null || true; }
version="$(read_plist CFBundleShortVersionString)"
bundle_id="$(read_plist CFBundleIdentifier)"
bundle="${plist_path%%/*}"
[ -n "$version" ] || { echo "the app in the zip has no version" >&2; exit 1; }
sha="$(/usr/bin/shasum -a 256 "$zip" | awk '{print $1}')"
size="$(/usr/bin/stat -f %z "$zip")"
asset="${bundle%.app}"; asset="${asset// /}-${version}-macos-arm64.zip"
tag="${app}-v${version}"
title="${bundle%.app}"; [ "$app" = powerlauncher ] && title="PowerSuite"
url="https://github.com/${REPO}/releases/download/${tag}/${asset}"

/usr/bin/python3 - "$here/catalog.json" "$app" "$version" "$url" "$sha" "$size" "$bundle" "$bundle_id" <<'PY'
import json, sys
path, app, version, url, sha, size, bundle, bundle_id = sys.argv[1:]
with open(path) as f:
    catalog = json.load(f)
entry = next((a for a in catalog["apps"] if a["id"] == app), None)
if entry is None and app == "powerlauncher":
    # PowerSuite reads its own entry to offer its own updates; it never shows it as an app.
    entry = {"id": "powerlauncher", "name": "PowerSuite",
             "tagline": "Install, update and open the Power apps", "category": "Power apps",
             "bundle": "Power Launcher.app", "bundle_id": "com.rkservicespdx.powerlauncher",
             "accent": [60, 66, 79]}
    catalog["apps"].append(entry)
if entry is None:
    sys.exit(f"{app} is not in catalog.json")
if entry["bundle"] != bundle:
    sys.exit(f"the zip holds {bundle}, but catalog.json expects {entry['bundle']}")
if entry.get("bundle_id") and entry["bundle_id"] != bundle_id:
    sys.exit(f"the app's identifier is {bundle_id}, but catalog.json expects {entry['bundle_id']}")
entry.update(version=version, url=url, sha256=sha, size=int(size))
if all(a.get("sha256") for a in catalog["apps"]):
    catalog.pop("todo", None)
with open(path + ".tmp", "w") as f:
    json.dump(catalog, f, indent=2)
    f.write("\n")
import os
os.replace(path + ".tmp", path)
PY
echo "catalog.json: $app $version, sha256 $sha, $size bytes"
sums="$(dirname "$zip")/SHA256SUMS"
printf '%s  %s\n' "$sha" "$asset" > "$sums"
echo "SHA256SUMS: $sums"

cat <<CMD

Next (not run): upload the zip as a release, then commit and push catalog.json.

  dir=\$(mktemp -d) && cp "$zip" "\$dir/$asset" && cp "$sums" "\$dir/SHA256SUMS"
  gh release create "$tag" "\$dir/$asset" "\$dir/SHA256SUMS" --repo "$REPO" --title "$title $version" --notes "SHA-256: $sha"
  git -C "$here" commit -am "$app $version" && git -C "$here" push

The download address will be:
  $url
CMD
