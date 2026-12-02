# NextFiles

Native but simple Ubuntu Touch client for Nextcloud Files.

This project follows the same Ubuntu Touch development approach as NextNotes and NextNews. The Android app is used as a functional and layout reference only; Android code is not copied.

NextFiles is not affiliated with, endorsed by, or sponsored by Nextcloud GmbH or the Nextcloud project.

## Current Status

Shared Ubuntu Touch application shell is in place: hamburger/search/sync-status/avatar top bar, hamburger navigation, settings, language selection, about page, Online Accounts/AppArmor declarations, icons, translation scaffold, desktop dark debug support, and desktop test-account support. The account page discovers Ubuntu Touch Nextcloud/ownCloud accounts, guides the user to allow NextFiles in OS account settings when needed, keeps the selected account while the user grants OS permission, verifies automatically after the user returns, serializes verification while running, clears stale in-memory credentials when switching accounts, ignores delayed auth/WebDAV responses from the previous account, and keeps technical diagnostics out of the normal UI. Read-only WebDAV folder browsing is implemented for root and nested folders, with search and sorting (name A-Z, name Z-A, newest first; folders first). The top-bar sync icon shows loading/success/error state and opens a compact status dialog. File previews/downloads, upload, cache, and sync are not implemented yet.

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

`scripts/desktop-test.sh` reads `.env.test.local` if present, otherwise the existing sibling NextNews/NextNotes test env files. It maps the test account into `NEXTFILES_*` variables at runtime and does not commit credentials.

## Test

```bash
~/.local/bin/clickable script test
```

## Android Reference

Reference repository: `AndroidNextcloudFilesReference`

Reference revision: `2b84ff514a655f8ca4388c90e964d35a11f8f3ac`

Upstream URL: `https://github.com/nextcloud/android.git`

Use it to study behavior, API usage, navigation, and layout. Do not copy Android code.

## License

MIT License

Copyright (c) 2026 Etherghost
