# dotfiles

Personal software-development environment settings for macOS, managed with
[chezmoi](https://www.chezmoi.io/).

chezmoi keeps a *source state* (this repo) and applies it to the *target* (`$HOME`).
Files here are named with chezmoi attribute prefixes, e.g. `dot_zshrc` maps to
`~/.zshrc`.

## Source directory

This repo is chezmoi's source directory. It is set in `~/.config/chezmoi/chezmoi.toml`:

```toml
sourceDir = "/Users/krystian/Development/dotfiles"
```

## What this sets up

- **Shell:** Oh My Zsh (plugins, completions, aliases) with **Starship** as the
  prompt (`ZSH_THEME=""` so they do not conflict). See `dot_zshrc`.
- **Tooling:** a single `Brewfile` installs a dev/SRE/DevOps/SecOps toolset,
  applied by `scripts/install-tools.sh` and auto-run on `chezmoi apply`.
- **Config:** Starship, tmux, atuin (shell history), and `git-delta` as the git
  pager.
- **Git safety:** a tracked pre-commit hook (`.githooks/`) runs `gitleaks`
  (secret scanning) and `shellcheck`.

## Bootstrap a new machine

```bash
brew install chezmoi
mkdir -p ~/.config/chezmoi
printf 'sourceDir = "%s/Development/dotfiles"\n' "$HOME" > ~/.config/chezmoi/chezmoi.toml
git clone <this-repo-url> ~/Development/dotfiles
git -C ~/Development/dotfiles config core.hooksPath .githooks  # enable pre-commit hook
chezmoi diff     # preview what would change in $HOME
chezmoi apply    # write config AND install the Brewfile toolset (Oh My Zsh, tools)
```

`chezmoi apply` installs Oh My Zsh + its external plugins and runs
`brew bundle` against the `Brewfile`. Both steps are idempotent.

## Daily use

```bash
chezmoi add ~/.somerc      # start tracking a new file
chezmoi edit ~/.zshrc      # edit the source copy
chezmoi diff               # preview pending changes
chezmoi apply              # apply source -> $HOME
chezmoi managed            # list managed files
chezmoi cd                 # drop into the source repo, then use git normally
```

## Managed files

| Target | Source |
|---|---|
| `~/.zshrc` | `dot_zshrc` |
| `~/.gitconfig` | `dot_gitconfig` |
| `~/.tmux.conf` | `dot_tmux.conf` |
| `~/.config/starship.toml` | `dot_config/starship.toml` |
| `~/.config/atuin/config.toml` | `dot_config/atuin/config.toml` |
| `~/.config/kilo/kilo.jsonc` | `dot_config/kilo/kilo.jsonc` |

## Repo-only files (not deployed to `$HOME`)

Listed in `.chezmoiignore`; used by the automation, not copied to `$HOME`.

| File | Purpose |
|---|---|
| `Brewfile` | Single source of truth for CLI tools, casks, and taps. |
| `scripts/install-tools.sh` | Wrapper that runs `brew bundle` against the `Brewfile`. |
| `scripts/detect-terminal.sh`, `scripts/fix-terminal-font.sh` | Terminal detection + Nerd Font setup. |
| `.githooks/pre-commit` | Runs `gitleaks` + `shellcheck` on staged changes. |

Chezmoi `run_onchange_*` scripts (at repo root) bootstrap Oh My Zsh, run the
Brewfile install, and apply the terminal font on `chezmoi apply`.

## Issue tracking

This repo uses [beads](https://github.com/steveyegge/beads) (`bd`) for
lightweight, dependency-aware issue tracking. Issues are stored in `.beads/`
and exported to `.beads/issues.jsonl` (committed) on each commit.

```bash
bd list            # list issues
bd ready           # issues with no unmet dependencies
bd create "title"  # create an issue
bd close <id>      # close an issue
```

Note: `bd init` sets `core.hooksPath` to `.beads/hooks`; the repo's
`gitleaks` + `shellcheck` checks are preserved inside `.beads/hooks/pre-commit`
(which also runs the beads export).

For deeper details and session context, see `AGENTS.md`.
