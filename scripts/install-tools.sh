#!/usr/bin/env bash
# Single brew wrapper: installs all recommended tools from the repo Brewfile.
# Idempotent (brew bundle skips what is already installed). Repo-only (ignored
# by chezmoi); invoked on `chezmoi apply` via the run_onchange tools hook, or
# run manually.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
brewfile="${1:-$repo_root/Brewfile}"

if ! command -v brew >/dev/null 2>&1; then
	echo "install-tools: Homebrew not found. Install it first: https://brew.sh" >&2
	exit 1
fi

if [ ! -f "$brewfile" ]; then
	echo "install-tools: Brewfile not found at $brewfile" >&2
	exit 1
fi

echo "install-tools: applying $brewfile ..."
brew bundle --file="$brewfile"
echo "install-tools: done."
