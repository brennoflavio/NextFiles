# Changelog

## Unreleased

- Aligned and hardened the Online Accounts flow with the rest of the Nextcloud suite: serialized verification, stale credential clearing on account switch, no normal diagnostic UI, and regression-test coverage.
- Improved the account setup prompt so a selected account stays selected and is verified automatically after the user returns from Ubuntu Touch account settings.
- Hardened account switching so stale Online Accounts callbacks and delayed WebDAV responses from a previous account are ignored after selecting another account.
- Added the shared top-bar sync status indicator and compact status dialog used by the suite.
- Added read-only WebDAV folder browsing for root and nested folders.

## 0.0.1 - 2026-06-14

- Initial Ubuntu Touch scaffold for NextFiles.
- Added Clickable/CMake project structure.
- Added QML placeholder UI and C++ launcher.
- Added minimal AppArmor/accounts/networking setup.
- Added themed icon and OpenStore banner draft.
- Added gettext translation structure.
