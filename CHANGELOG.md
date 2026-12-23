# Changelog

All notable changes to this project will be documented in this file.

This project adheres to [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) and follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.5.0](https://github.com/noir-desktop/noir-sddm-theme/compare/v0.4.0...v0.5.0) (2026-12-23)


### Features

* **ui:** use noir-ui v0.9.0 Avatar component ([b126b0c](https://github.com/noir-desktop/noir-sddm-theme/commit/b126b0c7b903860b7c7f2b4120f8a24d96063c6b))

## [0.4.0](https://github.com/noir-desktop/noir-sddm-theme/compare/v0.3.0...v0.4.0) (2026-12-19)


### Features

* **caps-lock:** add status line rule with tests ([76b19e5](https://github.com/noir-desktop/noir-sddm-theme/commit/76b19e50190a8c9b1c26b619b221d1aba8a4785d))
* **caps-lock:** show Caps Lock notice in the password field ([4c95cb5](https://github.com/noir-desktop/noir-sddm-theme/commit/4c95cb5025402a9975fe5084c47ecb2484333ef5))
* **caps-lock:** wire keyboard caps lock and document manual checks ([56d585c](https://github.com/noir-desktop/noir-sddm-theme/commit/56d585c33cccfba9241d95ae15c1d5c4ab775589))

## [0.3.0](https://github.com/noir-desktop/noir-sddm-theme/compare/v0.2.0...v0.3.0) (2026-12-19)


### Features

* **animations:** add Animations value rule with tests ([0e6107c](https://github.com/noir-desktop/noir-sddm-theme/commit/0e6107c30a9e69cf0e972eae6a1676ac73c1adc5))
* **animations:** fade the greeter in over 300 ms ([e0d6417](https://github.com/noir-desktop/noir-sddm-theme/commit/e0d6417156af75ecd72d5b50d1be0135f3aae624))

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
