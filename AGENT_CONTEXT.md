# Agent context: OpenShelf (fork)

Shared context for AI coding agents. Last checked against the code: 2026-12-22 (`d1150e6`). `README.md` and `docs/SPEC.md` are the detailed sources; if this file disagrees with the code, trust the code and fix this file.

## What it is

A macOS 14+ menu bar app in Swift 6 for working with files mid-drag: hold a file, tap a key, and drop it on a wheel to convert, edit or share it. This repo is `askakhil/OpenShelf`, a fork of `Manan-Santoki/OpenShelf`.

## Current state

- `main` matches upstream. The fork's own work is one commit on `feature/finder-new-file`, not merged into `main`.
- What the fork adds:
  - A Finder right-click **New** menu on a folder's background: Text, Markdown, JSON, HTML or Other (any name).
  - Sparkle's update feed is removed and automatic checks are off (`Support/Info.plist`), so upstream builds do not replace the fork. The Updates section of `README.md` still describes upstream.
- `swift test`: 959 tests in 169 suites pass. The Finder menu has no automated tests.

## How the New menu works

1. `FinderExtension/FinderSync.swift` is a sandboxed Finder Sync extension. It only posts a distributed notification, `app.openshelf.newFile`, with the kind and the folder path.
2. `Sources/OpenShelf/NewFile/NewFileCreator.swift` runs in the main app, checks the payload, creates an empty file (numbered if the name exists) and reveals it in Finder. OpenShelf must be running.
3. `scripts/finder-extension.sh` builds the extension into the app bundle and `scripts/sign.sh` signs it with its own entitlements.

## Build, test, run

| Command | Does |
|---|---|
| `make app` | builds `build/OpenShelf.app`, ad-hoc signed unless `SIGN_IDENTITY` is set |
| `make run` | builds and opens it |
| `make test` or `swift test` | unit tests |
| `make release` | universal app, zipped |
| `make clean` | removes `.build` and `build` |

The first build downloads a pinned, checksummed Sparkle. `make` compiles with `swiftc` directly, and only `make` builds the Finder extension; `swift run` does not include it.

If something goes wrong:

- `SwiftUIMacros.StateMacro could not be found`: `make` picked the Command Line Tools SDK while Xcode is selected. Run `make app SDK="$(xcrun --sdk macosx --show-sdk-path)"`.
- `swift test` hangs while downloading Sparkle: run `swift test --disable-keychain`.

## Where things are

| Path | What |
|---|---|
| `Sources/OpenShelf/DragDetection`, `Wheel` | drag monitoring and the wheels |
| `Sources/OpenShelf/Convert`, `Tools` | conversions and editors |
| `Sources/OpenShelf/Shelf`, `WatchedFolders`, `Intents`, `Install` | shelves, watched folders, Shortcuts actions, optional tool installers |
| `Sources/OpenShelf/NewFile`, `FinderExtension/` | fork only: the New menu |
| `Tests/OpenShelfTests` | unit tests |
| `docs/SPEC.md` | behaviour and roadmap |

## Rules

- Open pull requests inside `askakhil/OpenShelf`. The `gh` CLI can default to the parent repo, so pass `--repo askakhil/OpenShelf`. Do not open anything upstream unless the owner asks.
- Do not restore `SUFeedURL`: upstream builds would replace the fork.
- Pushing a `CHANGELOG.md` change to `main` starts the Release workflow, which publishes any version that has no tag yet. Take care when syncing `main`.
- Results never overwrite an existing file.

## Next steps

1. Decide whether to merge `feature/finder-new-file` into the fork's `main`.
2. Add tests for `NewFileCreator` (`isValid` and `create`).
3. Note the New menu and the disabled updater in `README.md`.
