#!/usr/bin/env bash
#
# detect-terminal.sh — identify the current terminal emulator and environment.
#
# Usage:
#   detect-terminal.sh            # human-readable summary
#   detect-terminal.sh --id       # print canonical terminal id only
#   detect-terminal.sh --json     # machine-readable JSON
#
# Canonical ids: iterm2, apple-terminal, wezterm, kitty, alacritty, ghostty,
#   vscode, warp, hyper, tabby, konsole, gnome-terminal, tmux, unknown
#
# Designed to be sourced or called by other scripts (e.g. fix-terminal-font.sh)
# to detect the user's terminal and apply settings automatically.

set -euo pipefail

detect_terminal_id() {
  # tmux masks the underlying terminal; report it explicitly.
  if [ -n "${TMUX:-}" ]; then echo "tmux"; return; fi

  case "${TERM_PROGRAM:-}" in
    iTerm.app)      echo "iterm2";         return ;;
    Apple_Terminal) echo "apple-terminal"; return ;;
    WezTerm)        echo "wezterm";        return ;;
    vscode)         echo "vscode";         return ;;
    Hyper)          echo "hyper";          return ;;
    WarpTerminal)   echo "warp";           return ;;
    ghostty)        echo "ghostty";        return ;;
    Tabby)          echo "tabby";          return ;;
  esac

  [ -n "${WEZTERM_PANE:-}" ]                          && { echo "wezterm";   return; }
  [ -n "${KITTY_WINDOW_ID:-}" ]                       && { echo "kitty";     return; }
  [ -n "${ALACRITTY_SOCKET:-}${ALACRITTY_WINDOW_ID:-}" ] && { echo "alacritty"; return; }
  [ -n "${GHOSTTY_RESOURCES_DIR:-}${GHOSTTY_BIN_DIR:-}" ] && { echo "ghostty"; return; }
  [ -n "${KONSOLE_VERSION:-}" ]                       && { echo "konsole";   return; }
  [ -n "${VTE_VERSION:-}" ]                           && { echo "gnome-terminal"; return; }

  case "${TERM:-}" in
    xterm-kitty)   echo "kitty";   return ;;
    xterm-ghostty) echo "ghostty"; return ;;
  esac

  echo "unknown"
}

TERM_ID="$(detect_terminal_id)"
TERM_PROG="${TERM_PROGRAM:-}"
TERM_VER="${TERM_PROGRAM_VERSION:-}"
SHELL_NAME="$(basename "${SHELL:-unknown}")"
OS="$(uname -s)"

mode="${1:-summary}"
case "$mode" in
  --id)
    echo "$TERM_ID"
    ;;
  --json)
    printf '{"terminal":"%s","term_program":"%s","term_program_version":"%s","shell":"%s","term":"%s","colorterm":"%s","os":"%s","tmux":%s}\n' \
      "$TERM_ID" "$TERM_PROG" "$TERM_VER" "$SHELL_NAME" "${TERM:-}" "${COLORTERM:-}" "$OS" \
      "$([ -n "${TMUX:-}" ] && echo true || echo false)"
    ;;
  summary|"")
    echo "terminal : $TERM_ID"
    echo "program  : ${TERM_PROG:-(unset)} ${TERM_VER:+($TERM_VER)}"
    echo "shell    : $SHELL_NAME"
    echo "TERM     : ${TERM:-(unset)}"
    echo "COLORTERM: ${COLORTERM:-(unset)}"
    echo "os       : $OS"
    if [ -n "${TMUX:-}" ]; then echo "note     : running inside tmux"; fi
    ;;
  *)
    echo "usage: $(basename "$0") [--id|--json]" >&2
    exit 2
    ;;
esac
