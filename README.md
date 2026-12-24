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

Requires SDDM 0.21 with the Qt 6 greeter and `bash` 4 or newer. For `--background`, it also needs the `magick` binary from ImageMagick (the `imagemagick` package on Arch). **First open a second TTY with `Ctrl+Alt+F3` and log in there**, so you can recover (see [Recovery](docs/recovery.md)).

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

To use your own image, run `sudo ./install.sh --background ~/Pictures/wall.png`. [docs/installer.md](docs/installer.md) covers that, every installer flag and the multi-monitor behavior.

## Recovery

If the greeter does not appear or you cannot log in, press `Ctrl+Alt+F3`, log in on the TTY, and set `Current=` back to your previous theme. The steps, and what the installer keeps for you, are in [docs/recovery.md](docs/recovery.md).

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

Run the tests with `QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests`. The full list, the render scripts and the noir-ui submodule are in [docs/development.md](docs/development.md).

## Contributing

Issues and pull requests are welcome. Run the tests above before you open a pull request.

## Acknowledgements

Uses the [Inter](https://github.com/rsms/inter) font (SIL OFL 1.1, in [Fonts/OFL.txt](Fonts/OFL.txt)) and [Lucide](https://lucide.dev) icons (ISC, in [vendor/noir-ui/icons/LICENSE](vendor/noir-ui/icons/LICENSE)). The layout follows [noir-lock](https://github.com/noir-desktop/noir-lock).

## License

MIT, Fernando Moreira. See [LICENSE](LICENSE).
