# noir-sddm-theme

A dark, minimal SDDM login theme in QML that matches the Noir Desktop lock screen.

> **Status: alpha.** The installer and the greeter pass their automated tests, and the maintainer has used it as the daily login since 2026-12-17. The real-login checklist in [docs/real-login-manual-test.md](docs/real-login-manual-test.md) is mostly done: every real-login check passed except a few that are still untested (fade and Caps Lock). Keep a TTY open when you try it.

![noir-sddm-theme running: a dark wallpaper, large clock, date, avatar, name, password field, session pill and three power buttons](docs/screenshot.png)

## Why

If you run Niri or Umbriel with a Noir desktop, the first screen after boot is the SDDM theme. It usually does not match the rest. The popular `sddm-astronaut-theme` is large, with video backgrounds, a virtual keyboard and many variants. It is also GPLv3+, and it looks nothing like a calm Noir desktop. Switching between two sessions, such as `niri` and `umbriel`, means editing the SDDM config by hand.

noir-sddm-theme shows only what a login needs: the clock, the date, your photo, your name, a password field, a session picker and power buttons. It is MIT licensed and stays inside its own folder.

It targets the [Noir Desktop](https://github.com/noir-desktop) setup with SDDM 0.21, a Qt 6 greeter, and Qt 6.12 in tests.

## Features

- Shows the same column as the Noir lock screen: large clock, date, avatar, name and password field.
- Picks one of nine Noir wallpapers at random on every start, or pins one from the config.
- Lets you choose the session (`niri`, `umbriel`, whatever SDDM lists) from a pill that opens with the keyboard, and passes it to the login.
- Powers off, restarts or suspends from the login screen, with no password and no confirmation.
- Shows "Wrong password. Try again." and clears the field when the password is wrong. Shows "Caps Lock is on" under the field while Caps Lock is on.
- Carries its own font and icons, so it works for the `sddm` user, which cannot read your home folder.

## Install

Requires SDDM 0.21 with the Qt 6 greeter and `bash` 4 or newer. For `--background`, it also needs the `magick` binary from ImageMagick (the `imagemagick` package on Arch). **First open a second TTY with `Ctrl+Alt+F3` and log in there**, so you can recover (see [Recovery](#recovery)).

```bash
git clone --recurse-submodules https://github.com/noir-desktop/noir-sddm-theme
cd noir-sddm-theme
sudo ./install.sh
```

Log out to see the greeter. The installer copies the theme to `/usr/share/sddm/themes/noir`, points SDDM at it in `/etc/sddm.conf.d/theme.conf`, and leaves every other theme installed. Do not set `InputMethod=qtvirtualkeyboard` in the SDDM config: it opens a large on-screen keyboard over the greeter.

To preview the theme in a window without logging out:

```bash
sddm-greeter-qt6 --test-mode --theme "$PWD"
```

## Usage

You configure the theme in `theme.conf` inside the installed folder. The installer has its own flags, listed below:

| Key | Default | Effect |
| --- | --- | --- |
| `Background` | `random` | `random` picks one image from `Backgrounds` at every start. A file name, such as `noir-waves.png`, always shows that file. |
| `Backgrounds` | the nine bundled files | Comma-separated list of images the theme may pick. They must live in the theme's `Backgrounds` folder. |
| `Animations` | `true` | `false` turns every theme animation off, including the entry fade. The greeter does not read the system motion preference. |

An image that does not load falls back to a solid `#0B0B0C`. To pin a wallpaper without editing the shipped file, create `theme.conf.user` next to `theme.conf`:

```ini
[General]
Background=noir-honeycomb.png
```

### Your own background

```bash
sudo ./install.sh --background ~/Pictures/wall.png
```

The installer fits the image inside 3840x2160 and flattens transparency over `#0B0B0C`. It strips metadata and pins the file in `theme.conf.user`. A large PNG becomes a JPEG to stay within 1 MB. When not even quality 60 fits, the installer fails with code 1 and installs nothing. To return to the random pick, delete the installed `theme.conf.user` or set `Background=random` in it. A later `--background` only replaces the `Background=` line and keeps the other keys.

### Installer flags

| Flag | Default | Effect |
| --- | --- | --- |
| `--background <image>` | none | Install the image as the fixed background, as above |
| `--dry-run`, `-n` | off | Print what would change and change nothing |
| `--destdir <dir>` | none (real `/`) | Prepend `dir` to both destinations, for packaging and tests |
| `--max-bytes <n>` | 1048576 | Largest background file in bytes |
| `--help`, `-h` | off | Print the help and exit |
| `--version`, `-V` | off | Print the theme version and exit |

Exit codes: 0 for success, 1 for a failed operation, 2 for a usage error.

[noir-wallpaper-gen](https://github.com/noir-desktop/noir-wallpaper-gen) generates the nine wallpapers in the Terminal Noir palette. See [Backgrounds/README.md](Backgrounds/README.md) for the commands. The theme fills the screen with `PreserveAspectCrop`, so any proportion works. Each wallpaper keeps a calm, empty area in the middle, so the text stays readable.

On a multi-monitor setup, only the primary monitor shows the login column. The other monitors show the background.

## Recovery

If the greeter does not appear or you cannot log in:

1. Press `Ctrl+Alt+F3` and log in on the TTY.
2. Find the file that sets the theme with `grep -rn Current /etc/sddm.conf /etc/sddm.conf.d`.
3. Change `Current=` back to your previous theme, for example `sddm-astronaut-theme`.
4. Restart SDDM with `sudo systemctl restart sddm`.

The installer keeps a copy of the first file it changes as `theme.conf.bak`, next to the changed file, created only the first time. It also warns on stderr when another SDDM file sets `Current=` to something else, since that file may win over the new setting.

How SDDM behaves with a broken theme is not verified here, so keep the TTY open until the theme has logged you in once.

## Security

The theme (runs in the greeter):

- **Password:** it goes only to `sddm.login`, SDDM's own authentication call. The theme never logs it, writes it to disk or sends it anywhere, and clears the field after a failed or accepted attempt.
- **Network:** the theme makes no network calls. A source search finds no URL fetch, socket or external open in the QML or JavaScript. The vendored `noir-ui` submodule holds token and icon files only and runs no network code.
- **Commands:** it runs no commands. Power off, restart and suspend are SDDM calls (`powerOff`, `reboot`, `suspend`). They ask for no confirmation, so one stray click on power off ends the session.
- **Files:** it reads only its own folder (font, icons, wallpapers, config) and your photo, from the path SDDM gives for your user or from `/var/lib/AccountsService/icons/<user>`.
- **Root:** the theme itself runs as the `sddm` user and needs no root.

The installer (runs once):

- **Root:** it needs root only to write under `/usr/share/sddm/themes` and `/etc/sddm.conf.d`. It never calls `sudo` itself.
- **Commands:** it runs `magick` only on the `--background` image, passed as an absolute path with no shell in between. A source search finds no `eval`, no `sh -c` and no network call in `install.sh`.
- **Files:** it keeps `theme.conf.bak` next to the first SDDM file it changes, created only the first time.
- **Limitation:** both are an alpha written by one person and have had no external audit. To report a problem, open a GitHub issue without pasting passwords or logs with secrets.

## Development

The tests need Qt 6 (`qmltestrunner` and `qmllint` live in `/usr/lib/qt6/bin`):

```bash
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
python3 -m unittest tests/test_contrast.py
python3 tests/check_contrast.py
```

The palette, the Lucide icons and the shared QML core come from the [`noir-ui`](https://github.com/noir-desktop/noir-ui) submodule at `vendor/noir-ui` (pinned at `v0.5.0`, read through the `Components/ui` symlink, with icons in `Components/ui/icons`). To bump it, check out the new tag inside `vendor/noir-ui` and commit the changed gitlink. A clone without `--recurse-submodules` leaves a dangling symlink; run `git submodule update --init` in that case, or the installer exits 1.

`tests/render.sh <file.png>` renders the greeter in `--test-mode` on a Wayland session and saves a screenshot. `tests/render_all.sh` renders every wallpaper and checks that they differ. `tests/check_contrast.py` checks that the text keeps a 4.5:1 contrast over all nine wallpapers. Real login, session and power checks cannot run in test mode, so they live in [docs/real-login-manual-test.md](docs/real-login-manual-test.md).

## Contributing

Issues and pull requests are welcome. Run the tests above before you open a pull request.

## Acknowledgements

Uses the [Inter](https://github.com/rsms/inter) font (SIL OFL 1.1, in [Fonts/OFL.txt](Fonts/OFL.txt)) and [Lucide](https://lucide.dev) icons (ISC, in [vendor/noir-ui/icons/LICENSE](vendor/noir-ui/icons/LICENSE)). The layout follows [noir-lock](https://github.com/noir-desktop/noir-lock).

## License

MIT, Fernando Moreira. See [LICENSE](LICENSE).
