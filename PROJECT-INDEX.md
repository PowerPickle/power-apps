# `Power apps downloads` — Project Index

This repository is public. Everything here, this file included, is published when it is
pushed: keep it free of personal paths, accounts and anything private.

| Field | Value |
|---|---|
| Registry name | `unregistered` |
| Canonical location | GitHub `PowerPickle/power-apps`; local checkout under `~/Projects/business/` |
| Category | business |
| Type | Public download repository: app list (`catalog.json`), release downloads, terms |
| Status | active |
| Last verified | `2026-12-03` |
| Remote | `origin` = `github.com/PowerPickle/power-apps` (public) |

## 1. What this is

The public home of the Power apps for Mac: `catalog.json` is the app list Power Launcher
reads, each app's release zip is attached to a GitHub release here, and the terms,
privacy and security policies the apps link to live here. No app source code.

## 2. Current state

- Five public apps in `catalog.json` (Power3D, PowerScan, PowerSlicer, PowerPrint,
  PowerCut), each with version, download address, SHA-256 and size.
- 2026-12-03: release files are named `<App name without spaces>-<version>-macos-arm64.zip`
  with a `SHA256SUMS` file; `scripts/publish-release.sh` also adds Power Launcher's own
  entry the first time it publishes it (Power Launcher reads it to offer its own update).
  Accent colours match the app icons. Releases already published keep their `<App>.zip`
  names and addresses.

## 3. Layout

| Path | What lives there |
|---|---|
| `catalog.json` | The app list (format 1) |
| `scripts/publish-release.sh` | Fills in one app's release in `catalog.json`, writes `SHA256SUMS`, prints the `gh release create` command (runs nothing on GitHub) |
| `README.md` | What the apps are, how to install, how to publish |
| `TERMS.md`, `PRIVACY.md`, `SECURITY.md`, `.well-known/security.txt` | Policies the apps link to |

## 4. Stack and dependencies

Plain files; the script needs `bash`, `python3`, `unzip`, `shasum` and `plutil` (macOS).

## 5. Build, run, and test

Nothing to build. Check a publish on a copy first: `scripts/publish-release.sh <app> <zip>`.

## 6. Deploy and operations

A release is published by uploading its zip and `SHA256SUMS` with the printed
`gh release create` command, then pushing `catalog.json`. Tags are `<app>-v<version>`.

## 7. External services, accounts, and credentials

| What | Where it is stored | Notes |
|---|---|---|
| GitHub releases | the publisher's own `gh` sign-in | Nothing is stored in this repository |

## 8. Git and branches

Branch `main`. Agents commit locally only; the maintainer reviews and pushes.

## 9. Known issues and gotchas

- `TERMS.md`, `PRIVACY.md` and `SECURITY.md` keep their upper-case names: the shipped apps
  link to them by these names.
- The local folder still has its earlier name; the naming standard names it after the
  repository (`power-apps`). A prepared script renames it and every reference.

## 10. Open work and next steps

1. Rename the local folder to `power-apps` (prepared script, run after the 2026-12-03 pass).

## 11. Key documents

| File | What it covers |
|---|---|
| `README.md` | Install and publish |
| `AGENTS.md` | Rules for agents working here |

## 12. Index changelog

| Date | Change | By |
|---|---|---|
| `2026-12-03` | Index created; release names `<App>-<version>-macos-arm64.zip` + `SHA256SUMS`; Power Launcher's own entry; accents from the icons. | Claude Opus 5.5 |
