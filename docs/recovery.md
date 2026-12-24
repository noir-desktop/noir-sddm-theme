# Recovery

If the greeter does not appear or you cannot log in:

1. Press `Ctrl+Alt+F3` and log in on the TTY.
2. Find the file that sets the theme with `grep -rn Current /etc/sddm.conf /etc/sddm.conf.d`.
3. Change `Current=` back to your previous theme, for example `sddm-astronaut-theme`.
4. Restart SDDM with `sudo systemctl restart sddm`.

The installer keeps a copy of the first file it changes as `theme.conf.bak`, next to the changed file, created only the first time. It also warns on stderr when another SDDM file sets `Current=` to something else, since that file may win over the new setting.

How SDDM behaves with a broken theme is not verified here, so keep the TTY open until the theme has logged you in once.
