#!/usr/bin/env bash

spawn() { ( "$@" & ) >/dev/null 2>&1; disown; }

if [[ $# -eq 0 ]]; then
    cat <<'EOF'
  App Menu
  Code Editor
  Browser
  Screen Record
  Local Send
  File Manager
  Quit
EOF
    exit 0
fi

chosen="$*"
case "$chosen" in
    *"App Menu"*) spawn rofi -show drun ;;
    *"Code Editor"*) spawn code ;;
    *"Browser"*) spawn xdg-open https: ;;
    *"Screen Record"*) spawn $HOME/.local/bin/record.sh ;;
    *"Local Send"*) spawn localsend ;;
    *"File Manager"*) spawn xdg-open $HOME ;;
    *"Quit"*) spawn $HOME/.local/bin/shutdown.sh ;;
esac

exit 0
