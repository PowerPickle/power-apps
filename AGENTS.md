# Power apps downloads — agent notes

- This repository is public. Never push, tag or create releases from an agent session
  unless the maintainer approved that one publish: otherwise commit locally; the
  maintainer reviews and publishes.
- Nothing personal or private here: no home-folder paths, account names, keys, customer
  data, or apps that are not public (the launcher's tests check the list for them).
- `catalog.json` is read by every installed PowerSuite (and Power Launcher,
  its name before 0.4.0): keep it valid JSON (format 1),
  one entry per public app, `sha256` and `size` matching the published zip.
- Release files: `<App name without spaces>-<version>-macos-arm64.zip` plus `SHA256SUMS`,
  tagged `<app>-v<version>`; `scripts/publish-release.sh` fills these in.
- PowerSuite is one word. Its entry keeps the id `powerlauncher` and the bundle
  `Power Launcher.app` while copies from before 0.4.0 are in use; add no `powersuite` entry
  (those copies would show it as a second app). README, "For publishers", has the steps.
- Update `PROJECT-INDEX.md` in the same change.
