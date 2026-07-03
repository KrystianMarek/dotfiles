#!/usr/bin/env bash
#
# fix-terminal-font.sh — set a Nerd Font on the current terminal so glyphs
# (e.g. Starship prompt icons) render instead of showing blank boxes.
#
# Detects the terminal via detect-terminal.sh and applies the appropriate fix.
# Currently automated for: iTerm2 (macOS). Other terminals print guidance.
#
# Usage:
#   fix-terminal-font.sh                 # use defaults (Hack Nerd Font Mono 12)
#   FONT_PS="HackNFM-Regular" FONT_SIZE=13 fix-terminal-font.sh
#
# Env overrides:
#   FONT_PS    PostScript font name iTerm2 stores (default: HackNFM-Regular)
#   FONT_SIZE  point size (default: 12)
#
# iTerm2 keeps preferences in memory and rewrites its plist on quit, which would
# clobber a live edit. So when iTerm2 is running we schedule the change to apply
# after it quits (a detached waiter). When it is not running (e.g. bootstrapping
# a fresh machine) we patch the plist immediately.

set -euo pipefail

FONT_PS="${FONT_PS:-HackNFM-Regular}"
FONT_SIZE="${FONT_SIZE:-12}"
FONT="$FONT_PS $FONT_SIZE"

SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname "$SELF")"
PLIST="$HOME/Library/Preferences/com.googlecode.iterm2.plist"
PB=/usr/libexec/PlistBuddy
LOG="${TMPDIR:-/tmp}/terminal-font-fix.log"

# shellcheck disable=SC2009  # matching the full comm path is intentional here
iterm2_running() { ps -Ao comm | grep -q "MacOS/iTerm2"; }

ensure_font_installed() {
  if ls ~/Library/Fonts/HackNerdFont* /Library/Fonts/HackNerdFont* >/dev/null 2>&1; then
    return 0
  fi
  echo "Warning: Hack Nerd Font not found in ~/Library/Fonts." >&2
  echo "Install it with: brew install font-hack-nerd-font" >&2
}

# Returns 0 if every iTerm2 profile already uses the target font (idempotency
# guard). Returns non-zero if any profile differs or has no font set.
iterm2_font_matches() {
  local count i cur
  count="$("$PB" -c "Print :'New Bookmarks'" "$PLIST" 2>/dev/null | grep -c "Guid =")" || count=0
  [ "$count" -eq 0 ] && return 1
  for ((i = 0; i < count; i++)); do
    cur="$("$PB" -c "Print :'New Bookmarks':$i:'Normal Font'" "$PLIST" 2>/dev/null)" || return 1
    [ "$cur" = "$FONT" ] || return 1
  done
  return 0
}

patch_iterm2_plist() {
  local count i key
  count="$("$PB" -c "Print :'New Bookmarks'" "$PLIST" 2>/dev/null | grep -c "Guid =")" || count=0
  [ "$count" -eq 0 ] && count=1
  for ((i = 0; i < count; i++)); do
    for key in "Normal Font" "Non Ascii Font"; do
      if "$PB" -c "Print :'New Bookmarks':$i:'$key'" "$PLIST" >/dev/null 2>&1; then
        "$PB" -c "Set :'New Bookmarks':$i:'$key' $FONT" "$PLIST"
      else
        "$PB" -c "Add :'New Bookmarks':$i:'$key' string $FONT" "$PLIST"
      fi
    done
  done
}

# Internal mode: wait for iTerm2 to fully quit, then patch the plist. Invoked
# detached by schedule_deferred_patch below.
if [ "${1:-}" = "--_apply-after-quit" ]; then
  {
    echo "[$(date)] waiting for iTerm2 to quit before applying '$FONT'..."
    while iterm2_running; do sleep 1; done
    sleep 2
    killall cfprefsd 2>/dev/null || true
    sleep 1
    patch_iterm2_plist
    killall cfprefsd 2>/dev/null || true
    echo "[$(date)] applied iTerm2 font: $FONT"
  } >>"$LOG" 2>&1
  exit 0
fi

schedule_deferred_patch() {
  : >"$LOG"
  FONT="$FONT" nohup "$SELF" --_apply-after-quit </dev/null >>"$LOG" 2>&1 &
  disown
}

fix_iterm2() {
  if iterm2_font_matches; then
    echo "iTerm2 font already set to '$FONT'; nothing to do."
    return 0
  fi
  ensure_font_installed
  if iterm2_running; then
    schedule_deferred_patch
    echo "iTerm2 is running. Scheduled font change to apply after it quits."
    echo "Quit iTerm2 completely (Cmd+Q) and reopen. Target font: $FONT"
    echo "Log: $LOG"
  else
    killall cfprefsd 2>/dev/null || true
    patch_iterm2_plist
    killall cfprefsd 2>/dev/null || true
    echo "Applied iTerm2 font: $FONT"
  fi
}

main() {
  local term
  term="$("$SCRIPT_DIR/detect-terminal.sh" --id)"
  echo "Detected terminal: $term"
  case "$term" in
    iterm2)
      fix_iterm2
      ;;
    *)
      echo "No automated font fix for '$term' yet."
      echo "Set your terminal font to 'Hack Nerd Font Mono' manually, or extend this script."
      exit 0
      ;;
  esac
}

main "$@"
