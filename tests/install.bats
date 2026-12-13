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
