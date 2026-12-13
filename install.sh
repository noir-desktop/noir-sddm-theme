#!/usr/bin/env bash
# Install the Noir SDDM theme and point SDDM at it.
# Usage: install.sh [--background <image>] [--destdir <dir>] [--dry-run] [--max-bytes <n>]
set -euo pipefail

PROG="install.sh"
DEFAULT_MAX_BYTES=1048576
MAX_ALLOWED_BYTES=1099511627776
THEME_NAME="noir"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(grep '^Version=' "$SCRIPT_DIR/metadata.desktop" | cut -d'=' -f2)"

usage() {
    cat <<EOF
Usage: $PROG [options]

Install the Noir SDDM theme to /usr/share/sddm/themes/noir and set
Current=noir in the SDDM configuration without removing other themes.

Options:
  --background <image>  Use IMAGE as the greeter background, blurred and
                        pinned through theme.conf.user next to theme.conf
  --destdir <dir>       Prepend DIR to the install destinations, as in
                        packaging (for tests, never for a real install)
  --dry-run, -n         Print what would change and change nothing
  --max-bytes <n>       Largest background file in bytes (default 1048576)
  --help, -h            Print this help and exit
  --version, -V         Print the theme version and exit

Examples:
  sudo ./install.sh
  sudo ./install.sh --background ~/Pictures/wallpaper.png
  ./install.sh --dry-run
EOF
}

fail_usage() {
    printf '%s: error: %s\n' "$PROG" "$1" >&2
    usage >&2
    exit 2
}

fail_opt() {
    local opt="$1"
    shift
    if [ $# -lt 1 ] || [ -z "${1-}" ]; then
        fail_usage "option '$opt' needs a value"
    fi
}

background=""
destdir=""
dry_run=0
max_bytes="$DEFAULT_MAX_BYTES"

while [ $# -gt 0 ]; do
    case "$1" in
        --background|--destdir|--max-bytes)
            opt="$1"
            fail_opt "$opt" "${2-}"
            val="$2"
            case "$opt" in
                --background) background="$val" ;;
                --destdir) destdir="$val" ;;
                --max-bytes) max_bytes="$val" ;;
            esac
            shift 2
            ;;
        --background=*|--destdir=*|--max-bytes=*)
            opt="${1%%=*}"
            val="${1#*=}"
            fail_opt "$opt" "$val"
            case "$opt" in
                --background) background="$val" ;;
                --destdir) destdir="$val" ;;
                --max-bytes) max_bytes="$val" ;;
            esac
            shift
            ;;
        --dry-run|-n)
            dry_run=1
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        --version|-V)
            printf '%s %s\n' "$PROG" "$VERSION"
            exit 0
            ;;
        --)
            shift
            if [ $# -gt 0 ]; then
                fail_usage "unexpected argument '$1'"
            fi
            break
            ;;
        -*)
            fail_usage "unknown option '$1'"
            ;;
        *)
            fail_usage "unexpected argument '$1'"
            ;;
    esac
done

case "$max_bytes" in
    ''|*[!0-9]*|0*)
        fail_usage "option '--max-bytes' needs a positive integer up to $MAX_ALLOWED_BYTES"
        ;;
esac
if [ "${#max_bytes}" -gt "${#MAX_ALLOWED_BYTES}" ]; then
    fail_usage "option '--max-bytes' needs a positive integer up to $MAX_ALLOWED_BYTES"
fi
# Values reaching this point have at most 13 digits, so -gt is exact.
if [ "$max_bytes" -gt "$MAX_ALLOWED_BYTES" ]; then
    fail_usage "option '--max-bytes' needs a positive integer up to $MAX_ALLOWED_BYTES"
fi

if [ -n "$background" ]; then
    background="$(realpath -m "$background")"
    case "$background" in
        *\[*|*\]*|\**|*\?*)
            fail_usage "refusing path with glob characters '$background'; rename the file first"
            ;;
    esac
    if [ ! -f "$background" ] || [ ! -r "$background" ]; then
        fail_usage "background '$background' is not a readable regular file"
    fi
fi

if [ -n "$destdir" ]; then
    destdir="$(realpath -m "$destdir")"
fi
theme_dir="$destdir/usr/share/sddm/themes/$THEME_NAME"
conf_file="$destdir/etc/sddm.conf.d/theme.conf"

if [ "$dry_run" -eq 1 ]; then
    printf 'would copy theme files to %s\n' "$theme_dir"
    printf 'would set Current=noir in %s\n' "$conf_file"
    if [ -n "$background" ]; then
        printf 'would generate background from %s\n' "$background"
    fi
    exit 0
fi

exit 0
