#!/usr/bin/env bats
# Tests for install.sh argument parsing, help and usage errors (Task 1).
# Run from the repository root with:
#   env -i HOME="$HOME" PATH="/usr/bin:/bin" TERM=dumb bash <bats> tests/install.bats

bats_require_minimum_version 1.5.0

setup() {
  INSTALL="$BATS_TEST_DIRNAME/../install.sh"
  TMP="$BATS_TEST_TMPDIR"
}

@test "--help prints Usage to stdout and exits 0" {
  run --separate-stderr bash "$INSTALL" --help
  [ "$status" -eq 0 ]
  [ -z "$stderr" ]
  [[ "$output" == *"Usage:"* ]]
  [[ "$output" == *"--background"* ]]
  [[ "$output" == *"--destdir"* ]]
  [[ "$output" == *"--dry-run"* ]]
  [[ "$output" == *"--max-bytes"* ]]
  [[ "$output" == *"--help"* ]]
  [[ "$output" == *"--version"* ]]
}

@test "--help shows two examples" {
  run --separate-stderr bash "$INSTALL" --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"sudo ./install.sh"* ]]
  [[ "$output" == *"--background"* ]]
  [[ "$output" == *"./install.sh --dry-run"* ]]
}

@test "-h matches --help" {
  run --separate-stderr bash "$INSTALL" --help
  [ "$status" -eq 0 ]
  help_out="$output"
  run --separate-stderr bash "$INSTALL" -h
  [ "$status" -eq 0 ]
  [ "$output" = "$help_out" ]
}

@test "--version prints install.sh and the metadata version" {
  run --separate-stderr bash "$INSTALL" --version
  [ "$status" -eq 0 ]
  [ "$output" = "install.sh 0.1.0" ]
}

@test "-V matches --version" {
  run --separate-stderr bash "$INSTALL" -V
  [ "$status" -eq 0 ]
  [ "$output" = "install.sh 0.1.0" ]
}

@test "unknown flag exits 2 with error on stderr and empty stdout" {
  run --separate-stderr bash "$INSTALL" --frobnicate
  [ "$status" -eq 2 ]
  [ -z "$output" ]
  [[ "$stderr" == *"error:"* ]]
  [[ "$stderr" == *"Usage:"* ]]
}

@test "--background without a value exits 2" {
  run --separate-stderr bash "$INSTALL" --background
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
}

@test "--background with an empty value exits 2" {
  run --separate-stderr bash "$INSTALL" --background=
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
}

@test "--destdir without a value exits 2" {
  run --separate-stderr bash "$INSTALL" --destdir
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
}

@test "--max-bytes rejects non-numeric, zero and out of range values" {
  run --separate-stderr bash "$INSTALL" --dry-run --max-bytes abc
  [ "$status" -eq 2 ]
  run --separate-stderr bash "$INSTALL" --dry-run --max-bytes 0
  [ "$status" -eq 2 ]
  run --separate-stderr bash "$INSTALL" --dry-run --max-bytes=-5
  [ "$status" -eq 2 ]
  run --separate-stderr bash "$INSTALL" --dry-run --max-bytes 1099511627777
  [ "$status" -eq 2 ]
}

@test "--max-bytes accepts 1 and 2^40" {
  run --separate-stderr bash "$INSTALL" --dry-run --destdir "$TMP" --max-bytes 1
  [ "$status" -eq 0 ]
  run --separate-stderr bash "$INSTALL" --dry-run --destdir "$TMP" --max-bytes 1099511627776
  [ "$status" -eq 0 ]
}

@test "--background with a missing file exits 2 and creates nothing" {
  run --separate-stderr bash "$INSTALL" --destdir "$TMP/empty" --background "$TMP/does-not-exist.png"
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
  [ ! -e "$TMP/empty" ]
}

@test "--background with a coder prefix exits 2" {
  run --separate-stderr bash "$INSTALL" --destdir "$TMP" --background "msl:x"
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
}

@test "--background with a directory exits 2" {
  run --separate-stderr bash "$INSTALL" --destdir "$TMP" --background /tmp
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
}

@test "--background with glob characters exits 2 with a rename hint" {
  run --separate-stderr bash "$INSTALL" --destdir "$TMP" --background "$TMP/bad[1].png"
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
  [[ "$stderr" == *"renam"* ]]
}

@test "a stray positional argument exits 2" {
  run --separate-stderr bash "$INSTALL" extra
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
}

@test "arguments after -- are stray and exit 2" {
  run --separate-stderr bash "$INSTALL" -- extra
  [ "$status" -eq 2 ]
  [[ "$stderr" == *"error:"* ]]
}

@test "-n matches --dry-run" {
  run --separate-stderr bash "$INSTALL" --dry-run --destdir "$TMP"
  [ "$status" -eq 0 ]
  dry_out="$output"
  run --separate-stderr bash "$INSTALL" -n --destdir "$TMP"
  [ "$status" -eq 0 ]
  [ "$output" = "$dry_out" ]
}

@test "--destdir with a trailing slash is normalized" {
  run --separate-stderr bash "$INSTALL" --dry-run --destdir "$TMP/"
  [ "$status" -eq 0 ]
  [[ "$output" == *"$TMP/usr/share/sddm/themes/noir"* ]]
  [[ "$output" != *"$TMP/"*"/usr"* ]]
}

@test "a relative --destdir is resolved to absolute" {
  mkdir -p "$TMP/rel"
  cd "$TMP/rel"
  run --separate-stderr bash "$INSTALL" --dry-run --destdir sub
  [ "$status" -eq 0 ]
  [[ "$output" == *"$TMP/rel/sub/usr/share/sddm/themes/noir"* ]]
}

@test "piped output contains no ANSI escape sequences" {
  bash "$INSTALL" --help | cat >"$TMP/help.txt"
  run grep -c "$(printf '\033')" "$TMP/help.txt"
  [ "$status" -eq 1 ]
  [ "$output" = "0" ]
}

@test "nothing blocks with stdin closed" {
  run timeout 10 bash "$INSTALL" --help </dev/null
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage:"* ]]
  run timeout 10 bash "$INSTALL" --dry-run --destdir "$TMP" </dev/null
  [ "$status" -eq 0 ]
}

# Task 2: install the theme and point SDDM at it without removing anything.

install_theme() {
  bash "$INSTALL" --destdir "$1"
}

@test "install copies the runtime files and nothing else" {
  D="$TMP/d"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  [[ "$output" == *"installed: $D/usr/share/sddm/themes/noir"* ]]
  T="$D/usr/share/sddm/themes/noir"
  for f in metadata.desktop theme.conf Main.qml LICENSE; do
    [ -f "$T/$f" ]
  done
  [ -f "$T/Components/wallpaper.js" ]
  [ -f "$T/Components/Theme.qml" ]
  [ -f "$T/Fonts/Inter-Regular.ttf" ]
  [ -f "$T/Assets/icons/power.svg" ]
  [ -f "$T/Backgrounds/noir-waves.png" ]
  [ ! -e "$T/tests" ]
  [ ! -e "$T/docs" ]
  [ ! -e "$T/README.md" ]
  [ ! -e "$T/Backgrounds/README.md" ]
  [ "$(stat -c %a "$T/Main.qml")" = "644" ]
  [ "$(stat -c %a "$T/Components")" = "755" ]
}

@test "install without a conf dir creates theme.conf with Current=noir" {
  D="$TMP/d"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  C="$D/etc/sddm.conf.d/theme.conf"
  [ -f "$C" ]
  grep -q '^\[Theme\]$' "$C"
  grep -q '^Current=noir$' "$C"
}

@test "install preserves other sections, swaps only Current and keeps a backup" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  cat >"$D/etc/sddm.conf.d/theme.conf" <<'INI'
[General]
InputMethod=qtvirtualkeyboard

[Theme]
Current=sddm-astronaut-theme
INI
  cp "$D/etc/sddm.conf.d/theme.conf" "$TMP/orig.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  C="$D/etc/sddm.conf.d/theme.conf"
  grep -q '^\[General\]$' "$C"
  grep -q '^InputMethod=qtvirtualkeyboard$' "$C"
  grep -q '^Current=noir$' "$C"
  ! grep -q 'astronaut' "$C"
  cmp "$D/etc/sddm.conf.d/theme.conf.bak" "$TMP/orig.conf"
}

@test "a second run leaves an identical tree" {
  D="$TMP/d"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  sums1="$(cd "$D" && find . -type f -exec sha256sum {} + | sort | sha256sum)"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  sums2="$(cd "$D" && find . -type f -exec sha256sum {} + | sort | sha256sum)"
  [ "$sums1" = "$sums2" ]
}

@test "install leaves another installed theme byte identical" {
  D="$TMP/d"
  mkdir -p "$D/usr/share/sddm/themes/sddm-astronaut-theme"
  echo "astronaut" >"$D/usr/share/sddm/themes/sddm-astronaut-theme/qml.qml"
  before="$(sha256sum "$D/usr/share/sddm/themes/sddm-astronaut-theme/qml.qml")"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  after="$(sha256sum "$D/usr/share/sddm/themes/sddm-astronaut-theme/qml.qml")"
  [ "$before" = "$after" ]
}

@test "another file setting Current warns on stderr and still exits 0" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  printf '[Theme]\nCurrent=sddm-astronaut-theme\n' >"$D/etc/sddm.conf.d/other.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  [[ "$stderr" == *"other.conf"* ]]
}

@test "--dry-run prints actions and changes nothing" {
  D="$TMP/d"
  run --separate-stderr bash "$INSTALL" --dry-run --destdir "$D"
  [ "$status" -eq 0 ]
  [[ "$output" == *"would copy"*"$D/usr/share/sddm/themes/noir"* ]]
  [[ "$output" == *"would set Current=noir"*"$D/etc/sddm.conf.d/theme.conf"* ]]
  [ ! -e "$D" ]
}

@test "an unwritable destination fails with a sudo hint and installs nothing" {
  if [ "$(id -u)" -eq 0 ]; then
    skip "needs a non-root user for permission checks"
  fi
  D="$TMP/d"
  mkdir -p "$D"
  chmod a-w "$D"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 1 ]
  [[ "$stderr" == *"error:"* ]]
  [[ "$stderr" == *"run it with sudo"* ]]
  [ -z "$(ls -A "$D")" ]
  chmod u+w "$D"
}

@test "Current with spaces is replaced" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  printf '[Theme]\nCurrent = sddm-astronaut-theme\n' >"$D/etc/sddm.conf.d/theme.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  grep -q '^Current=noir$' "$D/etc/sddm.conf.d/theme.conf"
}

@test "a commented Current line is left alone" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  printf '[Theme]\n#Current=sddm-astronaut-theme\n' >"$D/etc/sddm.conf.d/theme.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  C="$D/etc/sddm.conf.d/theme.conf"
  grep -q '^#Current=sddm-astronaut-theme$' "$C"
  grep -q '^Current=noir$' "$C"
}

@test "a file without Theme gains a Theme section at the end" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  printf '[General]\nFoo=bar\n' >"$D/etc/sddm.conf.d/theme.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  C="$D/etc/sddm.conf.d/theme.conf"
  grep -q '^Foo=bar$' "$C"
  grep -q '^\[Theme\]$' "$C"
  grep -q '^Current=noir$' "$C"
}

@test "a Theme section without Current gains the line below the header" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  printf '[Theme]\n\n[General]\nX=1\n' >"$D/etc/sddm.conf.d/theme.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  C="$D/etc/sddm.conf.d/theme.conf"
  [ "$(grep -A1 '^\[Theme\]$' "$C" | tail -1)" = "Current=noir" ]
  grep -q '^X=1$' "$C"
}

@test "with two Theme sections only the first changes" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  printf '[Theme]\nCurrent=a\n[Theme]\nCurrent=b\n' >"$D/etc/sddm.conf.d/theme.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  C="$D/etc/sddm.conf.d/theme.conf"
  [ "$(grep -c '^Current=noir$' "$C")" = "1" ]
  grep -q '^Current=b$' "$C"
}

@test "the Current warning skips theme.conf, bak files, but not sddm.conf" {
  D="$TMP/d"
  mkdir -p "$D/etc/sddm.conf.d"
  printf '[Theme]\nCurrent=other\n' >"$D/etc/sddm.conf.d/theme.conf"
  printf '[Theme]\nCurrent=other\n' >"$D/etc/sddm.conf.d/old.conf.bak"
  printf '[Theme]\nCurrent=other\n' >"$D/etc/sddm.conf"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  [[ "$stderr" != *"theme.conf"* ]]
  [[ "$stderr" != *"old.conf.bak"* ]]
  [[ "$stderr" == *"etc/sddm.conf"* ]]
}

@test "reinstall keeps a previous user background and user config" {
  D="$TMP/d"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  T="$D/usr/share/sddm/themes/noir"
  echo "fake-png" >"$T/Backgrounds/user-background.png"
  printf '[General]\nBackground=user-background.png\n' >"$T/theme.conf.user"
  run --separate-stderr install_theme "$D"
  [ "$status" -eq 0 ]
  [ -f "$T/Backgrounds/user-background.png" ]
  grep -q '^Background=user-background.png$' "$T/theme.conf.user"
}
