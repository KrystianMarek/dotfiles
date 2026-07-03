# AGENTS.md — dotfiles

Guidance and session handover for any agent working in this repo.

## Purpose

Personal software-development environment settings for macOS, managed with
[chezmoi](https://www.chezmoi.io/). This repo is chezmoi's **source state**;
`chezmoi apply` writes it into `$HOME` (the target).

## How it is wired

- **Tool:** chezmoi (installed via Homebrew).
- **Source dir:** this repo, `~/Development/dotfiles`.
- **Config:** `~/.config/chezmoi/chezmoi.toml` sets `sourceDir` to this repo, so
  plain `chezmoi apply` works without flags.

  ```toml
  sourceDir = "/Users/krystian/Development/dotfiles"
  ```

## Conventions

- Source files use chezmoi attribute prefixes: `dot_zshrc` → `~/.zshrc`,
  `dot_gitconfig` → `~/.gitconfig`, `dot_config/...` → `~/.config/...`.
- Repo-only docs (`README.md`, `AGENTS.md`) are listed in `.chezmoiignore` so
  they are never deployed to `$HOME`.
- Never commit secrets in plaintext. If secrets are ever needed, use chezmoi's
  encryption (age/GPG) rather than committing raw values.
- Avoid em dashes in docs; prefer commas, parentheses, or separate sentences.

## Common commands

```bash
chezmoi add ~/.somerc      # start tracking a new file
chezmoi edit ~/.zshrc      # edit the source copy
chezmoi diff               # preview pending changes (source -> $HOME)
chezmoi apply              # apply changes
chezmoi managed            # list managed targets
chezmoi cd                 # cd into this repo, then use git normally
```

After changing source files, always run `chezmoi diff` before `chezmoi apply`,
and commit in this repo.

## Currently managed

| Target | Source |
|---|---|
| `~/.zshrc` | `dot_zshrc` |
| `~/.gitconfig` | `dot_gitconfig` |

## Repo scripts

Utility scripts live in `scripts/` (ignored by chezmoi, not deployed to `$HOME`):

| Script | Purpose |
|---|---|
| `scripts/detect-terminal.sh` | Detect the current terminal emulator, shell, and env. Modes: `--id`, `--json`, or human summary. Canonical ids include `iterm2`, `wezterm`, `kitty`, `alacritty`, `ghostty`, `apple-terminal`, etc. |
| `scripts/fix-terminal-font.sh` | Set a Nerd Font on the current terminal so glyphs render. Detects the terminal via `detect-terminal.sh`; automated for **iTerm2** today (defers the change until iTerm2 quits, since it rewrites its plist on quit; patches directly if not running). Env: `FONT_PS`, `FONT_SIZE`. |

These are the building blocks for future auto-configuration: detect the user's
terminal, then apply matching font/settings. To extend, add a new `case` branch
in `fix-terminal-font.sh` per terminal id. Eventually these could be wired into
a chezmoi `run_onchange_` script for automatic application on `chezmoi apply`.

## Session handover — current state

- Repo initialized on `main`; chezmoi source dir configured and verified
  (`chezmoi diff` clean, source matches live `$HOME` files).
- Imported so far: `~/.zshrc`, `~/.gitconfig`.

### Environment facts (this machine)

- macOS (darwin 25.5.0), shell **zsh**, terminal **iTerm2**.
- iTerm2 font was changed to **Hack Nerd Font Mono** (`HackNFM-Regular 12`) so
  Starship's Nerd Font glyphs render. Font files live in `~/Library/Fonts`
  (`font-hack-nerd-font` via brew).
- Prompt: **Starship**, initialized in `~/.zshrc`, running on **defaults**
  (no `~/.config/starship.toml` exists yet).

### Open / next steps

- [ ] No git **remote** set and nothing pushed. Create remote, then
  `git remote add origin <url>` and `git push -u origin main`.
- [ ] **Starship** config not tracked (no file yet). Option: add a
  version-controlled `dot_config/starship.toml`.
- [ ] Other `~/.config` candidates not yet imported: `fish`, `iterm2`, `kilo`,
  `packer`. Import selectively with `chezmoi add` if desired.
- [ ] Consider a `.chezmoiignore` review as more files are added.
