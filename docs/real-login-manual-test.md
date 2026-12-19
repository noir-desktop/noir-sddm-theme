# Real login manual test

The automated suite proves the login state machine with a fake backend.
Only a real SDDM session proves that `sddm.login` accepts the password
and opens the desktop. Run these steps yourself, with a TTY at hand.

## Recovery

Warning: if the greeter breaks, the graphical session may not come back
on its own. Before changing anything, switch to a TTY with Ctrl+Alt+F3
and log in there, so you always have a shell.

## Sign-off log

- 2026-12-19: the maintainer ran the manual install and the checks from a second TTY on a real SDDM session, and has used the theme as the daily login since 2026-12-17. Results are recorded per row below: 21 pass and 5 are not tested yet (fade, Animations=false and the three Caps Lock checks). The ultrawide row passes: the login column shows only on the primary screen, which is the laptop here, and the other monitors show the wallpaper.

Find the file that defines the current theme:

```sh
grep -rn Current /etc/sddm.conf /etc/sddm.conf.d
```

Today that value is `sddm-astronaut-theme`. To go back to it, set
`Current=` to that value in the same file and restart SDDM:

```sh
sudo systemctl restart sddm
```

The behavior of SDDM with a broken theme was not verified, so treat
every step below as potentially leaving you without a greeter, and keep
the TTY open until the real theme proves it logs in.

## Manual install

This is a provisional install. Sprint 3 replaces it with `install.sh`.
Copy only the runtime files, never `tests` or `docs`:

```sh
sudo mkdir -p /usr/share/sddm/themes/noir
sudo cp metadata.desktop theme.conf Main.qml /usr/share/sddm/themes/noir/
sudo cp -r Components Fonts Assets Backgrounds /usr/share/sddm/themes/noir/
```

Point SDDM at the copy without removing the astronaut theme. Edit the
same file found by the `grep` in Recovery, or create
`/etc/sddm.conf.d/theme.conf` with:

```ini
[Theme]
Current=noir
```

Use `pkexec` or `sudo` for the edit. To see the greeter, log out of the
current session instead of restarting SDDM.

Do not add `[General] InputMethod=qtvirtualkeyboard` (or any other input
method) to the SDDM configuration: it opens a large on-screen keyboard
over the greeter. Leave the input method unset.

## install.sh

The installer replaces the manual steps above with one command. It never
calls `sudo` itself, so run it with `sudo`. It never removes another theme.

| Step | Expected | Result | Notes |
| --- | --- | --- | --- |
| Run `sudo ./install.sh` | Installs without errors and leaves the astronaut theme installed | PASS 2026-12-19 |  |
| Log out and look at the greeter | The Noir theme shows instead of the previous theme | PASS 2026-12-19 |  |
| Run `sudo ./install.sh --background <image>` and log out | The greeter shows the image with no blur and no darkening | PASS 2026-12-19 |  |
| Look at the greeter on the ultrawide monitor | It fills the native resolution (DoD 6) | PASS 2026-12-19 | Behaves as designed (EC-003): the login column shows only on the primary screen, the laptop, and the two other monitors show the wallpaper. The primary screen is the first one SDDM lists and is not configurable in the theme yet. |
| Run `sudo ./install.sh` again | Nothing changes (same file hashes as the first install) | PASS 2026-12-19 |  |

## Checks

| Step | Expected | Result | Notes |
| --- | --- | --- | --- |
| Type the correct password and confirm | The session SDDM remembers opens (the last one used; the session picker arrives with the `session-selector` plan) | PASS 2026-12-19 |  |
| Type a wrong password and confirm | The error shows, the field is cleared, and focus stays in the field | PASS 2026-12-19 |  |
| Press Enter with the field empty | Nothing happens, no login call | PASS 2026-12-19 |  |
| Fail three times, then type the correct password | The session opens | PASS 2026-12-19 |  |
| Confirm and watch the field while SDDM verifies | The field stays disabled until SDDM answers | PASS 2026-12-19 |  |
| Look at the bottom-left pill | It lists `niri` and `umbriel` | PASS 2026-12-19 |  |
| Pick `umbriel` and enter | The Umbriel session opens (or record that it does not start from SDDM, EC-002) | PASS 2026-12-19 |  |
| Log out or reboot and look at the pill again | It shows the last session used | PASS 2026-12-19 |  |
| Press Tab from the password field | Focus moves to the session pill | PASS 2026-12-19 |  |
| Open the menu and press Esc | The menu closes without changing the session | PASS 2026-12-19 |  |
| Press Tab repeatedly from the password field | Focus goes password, session, power off, restart, suspend, then back to password | PASS 2026-12-19 |  |
| Choose power off | The machine powers off without asking for a password (this ends the session on this machine) | PASS 2026-12-19 |  |
| Choose restart | The machine restarts without asking for a password (this ends the session on this machine) | PASS 2026-12-19 |  |
| Choose suspend | The machine suspends without asking for a password (this ends the session on this machine) | PASS 2026-12-19 |  |
| Look at a button whose capability SDDM denies | The button shows disabled and does nothing | PASS 2026-12-19 |  |
| On the X11 greeter, inspect the power icons, session chevron and submit arrow. Type one character without submitting, then clear the field. | Available power icons use the foreground color, and unavailable ones use the faint foreground color. The chevron uses the muted foreground color. The arrow is faint when disabled and uses the theme background color on the enabled button. | PASS 2026-12-19 | If a glyph loses its expected tint, revert the greeter icon adoption commit and retest. |
| Open the greeter with the default config | The screen fades in over about 300 ms | TODO |  |
| Set Animations=false in theme.conf.user and open the greeter | The screen appears at once, with no fade | TODO |  |
| Turn Caps Lock on in the greeter | "Caps Lock is on" shows under the password field | TODO |  |
| Turn Caps Lock off | The notice disappears | TODO |  |
| With Caps Lock on, confirm a wrong password | The login error shows, not the Caps Lock notice | TODO |  |
