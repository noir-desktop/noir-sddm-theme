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

writable_ancestor() {
    local p="$1"
    while [ ! -e "$p" ]; do
        p="$(dirname "$p")"
    done
    [ -w "$p" ]
}

for target in "$theme_dir" "$conf_file"; do
    if ! writable_ancestor "$target"; then
        printf '%s: error: %s is not writable; run it with sudo\n' "$PROG" "$target" >&2
        exit 1
    fi
done

copy_runtime_file() {
    local rel="$1"
    local dest="$theme_dir/$rel"
    install -d -m 0755 "$(dirname "$dest")"
    local tmp="$dest.tmp$$"
    install -m 0644 "$SCRIPT_DIR/$rel" "$tmp"
    mv "$tmp" "$dest"
}

for f in metadata.desktop theme.conf Main.qml LICENSE; do
    copy_runtime_file "$f"
done
for f in "$SCRIPT_DIR"/Components/* "$SCRIPT_DIR"/Fonts/* "$SCRIPT_DIR"/Assets/icons/* "$SCRIPT_DIR"/Backgrounds/*.png; do
    [ -e "$f" ] || continue
    copy_runtime_file "${f#"$SCRIPT_DIR"/}"
done

set_sddm_current() {
    install -d -m 0755 "$(dirname "$conf_file")"
    if [ ! -e "$conf_file" ]; then
        printf '[Theme]\nCurrent=noir\n' >"$conf_file"
        chmod 0644 "$conf_file"
        return 0
    fi
    local tmp_conf="$conf_file.tmp$$"
    awk '
        /^[[:space:]]*\[.*\][[:space:]]*$/ {
            if (need) { print "Current=noir"; done = 1; need = 0 }
            if (!seen && $0 ~ /^[[:space:]]*\[Theme\][[:space:]]*$/) {
                seen = 1; in_first = 1; print; need = 1; next
            }
            in_first = 0; print; next
        }
        need {
            need = 0
            print "Current=noir"; done = 1
            if ($0 !~ /^[[:space:]]*Current[[:space:]]*=/) { print }
            next
        }
        in_first && !done && /^[[:space:]]*Current[[:space:]]*=/ {
            print "Current=noir"; done = 1; next
        }
        { print }
        END {
            if (need) { print "Current=noir" }
            else if (!seen) { print "[Theme]"; print "Current=noir" }
            else if (!done) { print "Current=noir" }
        }
    ' "$conf_file" >"$tmp_conf"
    if ! cmp -s "$conf_file" "$tmp_conf"; then
        if [ ! -e "$conf_file.bak" ]; then
            cp -p "$conf_file" "$conf_file.bak"
        fi
        mv "$tmp_conf" "$conf_file"
    else
        rm -f "$tmp_conf"
    fi
}

warn_other_current() {
    local f line val
    for f in "$destdir/etc/sddm.conf" "$destdir"/etc/sddm.conf.d/*.conf "$destdir"/usr/lib/sddm/sddm.conf.d/*.conf; do
        [ -e "$f" ] || continue
        [ "$f" = "$conf_file" ] && continue
        case "$f" in *.bak) continue ;; esac
        line="$(grep -E '^[[:space:]]*Current[[:space:]]*=' "$f" | head -n 1 || true)"
        [ -n "$line" ] || continue
        val="$(printf '%s' "$line" | sed 's/^[^=]*=//;s/^[[:space:]]*//;s/[[:space:]]*$//')"
        if [ "$val" != "noir" ]; then
            printf '%s: warning: %s sets Current=%s, which may override Current=noir\n' "$PROG" "$f" "$val" >&2
        fi
    done
}

set_sddm_current
warn_other_current

printf 'installed: %s\n' "$theme_dir"
