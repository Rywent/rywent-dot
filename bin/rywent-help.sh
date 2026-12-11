#!/usr/bin/env bash
set -euo pipefail

script="$(readlink -f -- "${BASH_SOURCE[0]}")"
dot_dir="$(cd -- "$(dirname -- "$script")/.." && pwd -P)"

open_html() {
    local html="$1" desktop browser executable
    local -a preferred=()
    local -A tried=()

    desktop="$(xdg-settings get default-web-browser 2>/dev/null || true)"
    case "$desktop" in
        chromium.desktop|org.chromium.Chromium.desktop) preferred=(chromium chromium-browser) ;;
        firefox.desktop|org.mozilla.firefox.desktop) preferred=(firefox) ;;
        zen.desktop|zen-browser.desktop|app.zen_browser.zen.desktop) preferred=(zen-browser zen) ;;
        librewolf.desktop|io.gitlab.librewolf-community.desktop) preferred=(librewolf) ;;
        brave-browser.desktop|com.brave.Browser.desktop) preferred=(brave-browser brave) ;;
        google-chrome.desktop) preferred=(google-chrome-stable google-chrome) ;;
        vivaldi-stable.desktop|vivaldi.desktop) preferred=(vivaldi-stable vivaldi) ;;
    esac

    for browser in "${preferred[@]}" firefox chromium chromium-browser +        zen-browser zen librewolf brave-browser brave google-chrome-stable google-chrome vivaldi; do
        executable="$(command -v "$browser")" || continue
        [[ -z "${tried[$executable]:-}" ]] || continue
        tried["$executable"]=1
        "$executable" "$html" && return 0
    done
    xdg-open "$html"
}

for docs_dir in "${RYWENT_DOCS_DIR:-}" "$dot_dir/../rywent-doc/docs" "$HOME/rywent-doc/docs"; do
    [[ -n "$docs_dir" && -r "$docs_dir/index.html" ]] || continue
    html="$(readlink -f -- "$docs_dir/index.html")"
    if open_html "$html"; then
        exit 0
    fi
    notify-send 'Rywent Docs' "Could not open $html" || true
    exit 1
done

exec xdg-open "$dot_dir/README.md"
