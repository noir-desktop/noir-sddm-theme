# Changelog

All notable changes to this project will be documented in this file.

This project adheres to [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) and follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

## [0.2.0] - 2026-12-17

### Changed

- Read theme palette tokens from the `noir-ui` submodule `Theme` singleton (`v0.8.1`).
- Draw greeter icons using the shared `noir-ui` `Ui.Icon` component.

---

## [0.1.0] - 2026-12-13

### Added

- Add the SDDM greeter column with clock, date, user avatar, user name, password field and submit button.
- Add bundled static Inter font weights (400 to 700) and seven Lucide icons.
- Add nine generated Noir wallpapers with random selection and solid-color fallback.
- Wire `sddm.login` authentication with wrong-password feedback and focus management.
- Add keyboard-navigable session selector pill and power action bar (power off, restart, suspend).
- Add `install.sh` with `--background` blurred/cropped wallpaper support, BATS test suite, `README.md` and manual login runbook.

### Fixed

- Harden login, photo loading, keyboard tab/backtab cycle and row highlighting for real SDDM sessions.

---
