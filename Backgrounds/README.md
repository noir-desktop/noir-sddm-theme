# Backgrounds

The theme ships nine wallpapers. Each one is generated with
[noir-wallpaper-gen](https://github.com/noir-desktop/noir-wallpaper-gen), so it uses only the
Terminal Noir palette and keeps an empty ellipse in the centre for the clock, the avatar and the
password field. They are released under the license of this repository (MIT).

| File | Style | Command (all with `--layout radial --size UWQHD`) |
|---|---|---|
| `noir-tri.png` | triangles | `--seed 1 --style tri --accent 0.04` |
| `noir-arcs.png` | arcs | `--seed 1 --style arcs --accent 0.03` |
| `noir-halftone.png` | halftone | `--seed 1 --style halftone --accent 0.02` |
| `noir-cubes.png` | isometric cubes | `--seed 1 --style cubes --accent 0.03` |
| `noir-hatch.png` | hatch | `--seed 1 --style hatch --accent 0.01` |
| `noir-honeycomb.png` | honeycomb | `--seed 1 --style honeycomb --accent 0.03` |
| `noir-orbits.png` | orbits | `--seed 1 --style orbits --accent 0.04` |
| `noir-blocks.png` | blocks | `--seed 6 --style blocks --accent 0.04` |
| `noir-waves.png` | waves | `--seed 4 --style waves --accent 0.04` |

Regenerate one with `python3 -m wallgen <options> --png <file>`. The SVG is identical byte for
byte between runs. The PNG has the same pixels, but ImageMagick writes different metadata each
time.

Every image is 3440x1440 and under 1 MB. The theme fills the screen with `PreserveAspectCrop`, so
other proportions crop an image instead of stretching it. Keep any replacement under 1 MB.
