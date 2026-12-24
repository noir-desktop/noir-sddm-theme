# Development

The tests need Qt 6 (`qmltestrunner` and `qmllint` live in `/usr/lib/qt6/bin`):

```bash
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
python3 -m unittest tests/test_contrast.py
python3 tests/check_contrast.py
```

The palette, the Lucide icons and the shared QML core come from the [`noir-ui`](https://github.com/noir-desktop/noir-ui) submodule at `vendor/noir-ui` (pinned at `v0.13.0`, read through the `Components/ui` symlink, with icons in `Components/ui/icons`). To bump it, check out the new tag inside `vendor/noir-ui` and commit the changed gitlink. A clone without `--recurse-submodules` leaves a dangling symlink; run `git submodule update --init` in that case, or the installer exits 1.

`tests/render.sh <file.png>` renders the greeter in `--test-mode` on a Wayland session and saves a screenshot. `tests/render_all.sh` renders every wallpaper and checks that they differ. `tests/check_contrast.py` checks that the text keeps a 4.5:1 contrast over all nine wallpapers. Real login, session and power checks cannot run in test mode, so they live in [docs/real-login-manual-test.md](real-login-manual-test.md).
