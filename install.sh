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
  --background <image>  Use IMAGE as the greeter background, resized to
                        fit and pinned through theme.conf.user next to theme.conf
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

if [ -n "$background" ]; then
    if ! command -v magick >/dev/null 2>&1; then
        printf '%s: error: magick is not installed\n' "$PROG" >&2
        exit 1
    fi
    if ! magick identify "${background}[0]" >/dev/null 2>&1; then
        printf '%s: error: background %s is not an image magick can read\n' "$PROG" "$background" >&2
        exit 1
    fi
fi

if [ ! -f "$SCRIPT_DIR/vendor/noir-ui/qml/Tokens.qml" ]; then
    printf '%s: error: noir-ui submodule missing: run git submodule update --init\n' "$PROG" >&2
    exit 1
fi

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

work_dir=""
bg_work=""
bg_name=""
if [ -n "$background" ]; then
    work_dir="$(mktemp -d)"
    trap 'if [ -n "${work_dir-}" ]; then rm -rf "$work_dir"; fi' EXIT
fi

file_size() {
    wc -c <"$1" | tr -d ' '
}

generate_background() {
    magick "${background}[0]" -auto-orient -background '#0B0B0C' \
        -alpha remove -alpha off -resize '3840x2160>' \
        -strip "$work_dir/bg.png"
    if [ "$(file_size "$work_dir/bg.png")" -le "$max_bytes" ]; then
        bg_work="$work_dir/bg.png"
        bg_name="user-background.png"
        return 0
    fi
    local q
    for q in 90 80 70 60; do
        magick "$work_dir/bg.png" -quality "$q" "$work_dir/bg.jpg"
        if [ "$(file_size "$work_dir/bg.jpg")" -le "$max_bytes" ]; then
            bg_work="$work_dir/bg.jpg"
            bg_name="user-background.jpg"
            rm -f "$work_dir/bg.png"
            return 0
        fi
    done
    printf '%s: error: background does not fit in %s bytes\n' "$PROG" "$max_bytes" >&2
    exit 1
}

set_ini_key() {
    local file="$1" section="$2" key="$3" value="$4" backup="${5-}"
    if [ ! -e "$file" ]; then
        printf '[%s]\n%s=%s\n' "$section" "$key" "$value" >"$file"
        chmod 0644 "$file"
        return 0
    fi
    local tmp="$file.tmp$$"
    awk -v section="$section" -v key="$key" -v value="$value" '
        BEGIN {
            section_re = "^[[:space:]]*\\[" section "\\][[:space:]]*$"
            key_re = "^[[:space:]]*" key "[[:space:]]*="
        }
        /^[[:space:]]*\[.*\][[:space:]]*$/ {
            if (need) { print key "=" value; done = 1; need = 0 }
            if (!seen && $0 ~ section_re) {
                seen = 1; in_first = 1; print; need = 1; next
            }
            in_first = 0; print; next
        }
        need {
            need = 0
            print key "=" value; done = 1
            if ($0 ~ key_re) { next }
            print
            next
        }
        in_first && $0 ~ key_re {
            if (!done) { print key "=" value; done = 1 }
            next
        }
        { print }
        END {
            if (need) { print key "=" value }
            else if (!seen) { print "[" section "]"; print key "=" value }
            else if (!done) { print key "=" value }
        }
    ' "$file" >"$tmp"
    if ! cmp -s "$file" "$tmp"; then
        if [ -n "$backup" ] && [ ! -e "$file$backup" ]; then
            cp -p "$file" "$file$backup"
        fi
        mv "$tmp" "$file"
    else
        rm -f "$tmp"
    fi
}

set_sddm_current() {
    install -d -m 0755 "$(dirname "$conf_file")"
    set_ini_key "$conf_file" "Theme" "Current" "noir" ".bak"
}

install_user_background() {
    local dest_bg_dir="$theme_dir/Backgrounds"
    install -d -m 0755 "$dest_bg_dir"
    rm -f "$dest_bg_dir/user-background.png" "$dest_bg_dir/user-background.jpg"
    local tmp="$dest_bg_dir/$bg_name.tmp$$"
    install -m 0644 "$bg_work" "$tmp"
    mv "$tmp" "$dest_bg_dir/$bg_name"
    set_ini_key "$theme_dir/theme.conf.user" "General" "Background" "$bg_name"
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

if [ -n "$background" ]; then
    generate_background
fi

for f in metadata.desktop theme.conf Main.qml LICENSE; do
    copy_runtime_file "$f"
done
for f in "$SCRIPT_DIR"/Components/* "$SCRIPT_DIR"/Fonts/* "$SCRIPT_DIR"/Backgrounds/*.png; do
    [ -e "$f" ] || continue
    [ "$f" = "$SCRIPT_DIR/Components/ui" ] && continue
    copy_runtime_file "${f#"$SCRIPT_DIR"/}"
done
install -d -m 0755 "$theme_dir/Components/ui"
cp -RL "$SCRIPT_DIR/vendor/noir-ui/qml/." "$theme_dir/Components/ui/"
while IFS= read -r icon; do
    copy_runtime_file "Assets/icons/$icon.svg"
done <"$SCRIPT_DIR/Assets/icons.txt"
copy_runtime_file "Assets/icons/LICENSE"
if [ -n "$background" ]; then
    install_user_background
fi

set_sddm_current
warn_other_current

printf 'installed: %s\n' "$theme_dir"
