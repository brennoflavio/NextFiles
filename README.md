# NextFiles

Native Ubuntu Touch client for Nextcloud Files.

This project follows the same Ubuntu Touch development approach as NextNotes and NextNews. The Android app is used as a functional and layout reference only; Android code is not copied.

NextFiles is not affiliated with, endorsed by, or sponsored by Nextcloud GmbH or the Nextcloud project.

## Current Status

Pre-release (`0.0.x`). Not yet published on OpenStore; the first public release will be `0.1.0`.

## Features

- Use an existing Nextcloud or ownCloud account from Ubuntu Touch Online Accounts.
- Browse folders read-only over WebDAV.
- Search the current folder.
- Sort by name (A-Z, Z-A) or newest first; folders are always listed first.
- Sync status indicator with a status dialog and manual refresh.
- Follow the system language or choose English or Swedish.

## Not Implemented Yet

- File preview and download
- Upload
- Local cache and offline access
- Sync
- Integration with the other NextApps, for example sending a PDF to NextSign for signing or attaching files in NextNotes and NextDeck (via Content Hub)

## Authentication

NextFiles will always use Ubuntu Touch Online Accounts only. Users should add a Nextcloud or ownCloud account in Ubuntu Touch System Settings > Accounts. If the selected account has not allowed NextFiles yet, the app opens a guided prompt to the OS account settings, keeps the account selected, and verifies access automatically when the user returns. Credentials are kept only in memory.

## Shared Components

The app shell comes from two git submodules under `vendor/`:

- `vendor/NextCommon` - shared NextApps account, top bar, drawer, settings, language and about pages
- `vendor/UTControls` - generic Ubuntu Touch controls (buttons, dialogs, empty states)

Clone with submodules, or initialize them in an existing clone:

```bash
git clone --recurse-submodules <repository-url>
git submodule update --init --recursive
```

Each submodule is pinned to a tested commit. Change shared behavior in the NextCommon or UTControls repository first, then move the pin here.

## Build

```bash
~/.local/bin/clickable build --arch amd64
~/.local/bin/clickable build --arch arm64
```

## Run

```bash
~/.local/bin/clickable desktop --arch amd64
~/.local/bin/clickable script desktop-dark
scripts/desktop-test.sh
```

`scripts/desktop-test.sh` reads test credentials from `.env.test.local` (git-ignored), for example:

```bash
NEXTFILES_TEST_SERVER=https://cloud.example.com
NEXTFILES_TEST_USERNAME=testuser
NEXTFILES_TEST_APP_PASSWORD=app-password
```

The credentials are passed to the app at runtime only and are never committed.

## Test

```bash
~/.local/bin/clickable script test
```

## Android Reference

The official Nextcloud Android app (`https://github.com/nextcloud/android.git`, revision `2b84ff514a655f8ca4388c90e964d35a11f8f3ac`) is used as a functional and layout reference. It is a separate clone and is not part of this repository.

Use it to study behavior, API usage, navigation, and layout. Do not copy Android code.

## License

MIT License

Copyright (c) 2026 Etherghost
