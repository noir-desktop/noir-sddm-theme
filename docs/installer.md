# Installer and backgrounds

Set your own background, read the installer flags, and place the wallpapers.

## Your own background

```bash
sudo ./install.sh --background ~/Pictures/wall.png
```

The installer fits the image inside 3840x2160 and flattens transparency over `#0B0B0C`. It strips metadata and pins the file in `theme.conf.user`. A large PNG becomes a JPEG to stay within 1 MB. When not even quality 60 fits, the installer fails with code 1 and installs nothing. To return to the random pick, delete the installed `theme.conf.user` or set `Background=random` in it. A later `--background` only replaces the `Background=` line and keeps the other keys.

## Installer flags

| Flag | Default | Effect |
| --- | --- | --- |
| `--background <image>` | none | Install the image as the fixed background, as above |
| `--dry-run`, `-n` | off | Print what would change and change nothing |
| `--destdir <dir>` | none (real `/`) | Prepend `dir` to both destinations, for packaging and tests |
| `--max-bytes <n>` | 1048576 | Largest background file in bytes |
| `--help`, `-h` | off | Print the help and exit |
| `--version`, `-V` | off | Print the theme version and exit |

Exit codes: 0 for success, 1 for a failed operation, 2 for a usage error.

[noir-wallpaper-gen](https://github.com/noir-desktop/noir-wallpaper-gen) generates the nine wallpapers in the Terminal Noir palette. See [Backgrounds/README.md](../Backgrounds/README.md) for the commands. The theme fills the screen with `PreserveAspectCrop`, so any proportion works. Each wallpaper keeps a calm, empty area in the middle, so the text stays readable.

On a multi-monitor setup, only the primary monitor shows the login column. The other monitors show the background.
