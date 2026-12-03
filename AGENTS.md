# Power apps downloads — agent notes

- This repository is public. Never push, tag or create releases from an agent session:
  commit locally; the maintainer reviews and publishes.
- Nothing personal or private here: no home-folder paths, account names, keys, customer
  data, or apps that are not public (the launcher's tests check the list for them).
- `catalog.json` is read by every installed Power Launcher: keep it valid JSON (format 1),
  one entry per public app, `sha256` and `size` matching the published zip.
- Release files: `<App name without spaces>-<version>-macos-arm64.zip` plus `SHA256SUMS`,
  tagged `<app>-v<version>`; `scripts/publish-release.sh` fills these in.
- Update `PROJECT-INDEX.md` in the same change.
