#!/usr/bin/env bash
# Idempotent Oh My Zsh bootstrap, run by `chezmoi apply` (run_onchange_before_).
# Installs Oh My Zsh and the external plugins referenced by dot_zshrc. The CLI
# tools (fzf, zoxide, eza, ...) are installed separately from the Brewfile via
# scripts/install-tools.sh. Re-runs only when this file's hash changes.
#
# bump-to-force-rerun: 2
set -euo pipefail

ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"

# 1. Oh My Zsh itself. Keep our chezmoi-managed .zshrc, do not chsh, do not
#    launch a nested zsh at the end of the installer.
if [ ! -d "$ZSH" ]; then
	echo "Installing Oh My Zsh..."
	RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
		sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# 2. External plugins (not bundled with Oh My Zsh).
clone_plugin() {
	repo="$1"
	dest="$2"
	if [ ! -d "$dest" ]; then
		echo "Cloning $(basename "$dest")..."
		git clone --depth=1 "$repo" "$dest"
	fi
}
clone_plugin https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone_plugin https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
clone_plugin https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"
clone_plugin https://github.com/Aloxaf/fzf-tab "$ZSH_CUSTOM/plugins/fzf-tab"
