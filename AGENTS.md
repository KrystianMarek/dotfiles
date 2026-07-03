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
- **Warning: some config files embed secrets and must never be versioned in
  git.** Be especially careful with files that hold tokens, passwords, private
  keys, or other credentials, for example `~/.kube/config` (kubeconfig, holds
  cluster tokens/client certs), `~/.ssh/*` (private keys), `~/.aws/credentials`,
  `~/.docker/config.json`, `~/.config/gh/hosts.yml`, and `.env` files. Do not
  `chezmoi add` these unless the sensitive values are encrypted first. When in
  doubt, inspect a file's contents before tracking it.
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
| `~/.tmux.conf` | `dot_tmux.conf` |
| `~/.config/starship.toml` | `dot_config/starship.toml` |
| `~/.config/atuin/config.toml` | `dot_config/atuin/config.toml` |
| `~/.config/kilo/kilo.jsonc` | `dot_config/kilo/kilo.jsonc` |

## Repo scripts

Utility scripts live in `scripts/` (ignored by chezmoi, not deployed to `$HOME`):

| Script | Purpose |
|---|---|
| `scripts/detect-terminal.sh` | Detect the current terminal emulator, shell, and env. Modes: `--id`, `--json`, or human summary. Canonical ids include `iterm2`, `wezterm`, `kitty`, `alacritty`, `ghostty`, `apple-terminal`, etc. |
| `scripts/fix-terminal-font.sh` | Set a Nerd Font on the current terminal so glyphs render. Detects the terminal via `detect-terminal.sh`; automated for **iTerm2** today. **Idempotent**: if the font already matches it exits immediately (no plist patch, no deferred waiter). Otherwise it defers the change until iTerm2 quits (iTerm2 rewrites its plist on quit) or patches directly if iTerm2 is not running. Env: `FONT_PS`, `FONT_SIZE`. |

These are the building blocks for auto-configuration: detect the user's
terminal, then apply matching font/settings. To extend, add a new `case` branch
in `fix-terminal-font.sh` per terminal id.

## Tooling: Brewfile + single brew wrapper

This repo is **configuration-focused**; tool *installation* is centralized so
config and packages stay separate but reproducible.

- **`Brewfile`** (repo root, chezmoi-ignored) is the single source of truth for
  CLI tools, casks, and taps. `brew bundle` is idempotent, so it lists tools
  regardless of whether they are already installed.
- **`scripts/install-tools.sh`** is the one brew wrapper: it runs
  `brew bundle --file Brewfile`. Run it manually any time, or let chezmoi run it.
- **`run_onchange_after_install-tools.sh.tmpl`** wires the wrapper into
  `chezmoi apply`, embedding sha256 hashes of the Brewfile and the wrapper so it
  re-runs only when either changes.
- To add a tool: add a `brew "..."` / `cask "..."` line to the `Brewfile`. To
  change *config*, edit the relevant `dot_*` file. Keep these two concerns
  separate.

Installed set covers modern CLI (ripgrep, fd, bat, jq, yq, git-delta, lazygit,
gh, tealdeer, btop, dust, duf, procs, sd), shell/env (starship, atuin, direnv,
mise, tmux), SRE/DevOps (k9s, stern, kubectx, kubecolor, helm, kustomize, kind,
k3d, lazydocker, dive, ctop, opentofu, terraform-docs, awscli), and SecOps
(gitleaks, trufflehog, trivy, checkov, tfsec, hadolint, shfmt, grype, syft,
cosign, sops, age). The Brewfile stays tap-free so `brew bundle` runs
non-interactively; upstream Terraform/tflint live behind third-party taps that
need `brew trust` (commented instructions in the Brewfile).

### Shell tool integrations

`dot_zshrc` initializes `mise`, `direnv`, `zoxide`, and `atuin` via
`command -v`-guarded `eval` lines (each a no-op if the tool is absent). `atuin`
loads last because it rebinds Ctrl-R. `eza` is enabled as an OMZ plugin for its
`ls` aliases. Prompt config lives in `dot_config/starship.toml` (k8s/aws modules
enabled); git uses `git-delta` as pager (side-by-side) via `dot_gitconfig`.

## Shell: Oh My Zsh + Starship

The zsh config is built on **Oh My Zsh** (behavior: plugins, completions,
aliases, keybindings) with **Starship** as the prompt. These have almost no
overlap: the only shared concern is the prompt, so `ZSH_THEME=""` leaves the
prompt entirely to Starship while OMZ owns everything else.

- **Config source:** `dot_zshrc` holds the version-controlled `plugins=(...)`
  list. To add/remove a plugin, edit that array (and, for external plugins, add
  a clone line in the bootstrap script below).
- **`~/.oh-my-zsh` is not tracked.** It is a git clone that self-updates
  (`omz update`); committing it would bloat the repo. It is recreated on new
  hosts by the bootstrap script.
- **Bootstrap:** `run_onchange_before_install-oh-my-zsh.sh` runs during
  `chezmoi apply`. It installs OMZ unattended (`KEEP_ZSHRC=yes RUNZSH=no
  CHSH=no`, so it never clobbers our managed `.zshrc` or changes the login
  shell), clones the external plugins (`zsh-autosuggestions`,
  `zsh-syntax-highlighting`, `zsh-completions`, `fzf-tab`) into
  `$ZSH_CUSTOM/plugins`, and `brew install`s the CLI tools the plugins need
  (`fzf`, `zoxide`, `eza`). It is idempotent and re-runs only when its content
  hash changes (bump the `bump-to-force-rerun` counter to force a rerun).
- **Plugin ordering matters:** `fzf-tab` must load after `fzf` and before the
  widget-wrapping plugins; `zsh-syntax-highlighting` must be **last** in the
  array. `zoxide` is not an OMZ plugin; it is initialized via an `eval` line
  guarded by `command -v zoxide`.

## Git hooks

A tracked pre-commit hook lives in `.githooks/pre-commit`. It runs, in order:
1. **gitleaks** secret scan of staged changes (`gitleaks git --staged`, with a
   fallback to the older `protect --staged`), aborting on any detected secret.
2. **shellcheck** on staged `*.sh` files, aborting on any finding (chezmoi
   `*.sh.tmpl` templates are skipped because they contain Go template syntax).

Both tools are required; they are provided by the `Brewfile`.

`core.hooksPath` is **local** git config and is not carried over by `git clone`,
so on a fresh clone enable the hook once:

```bash
git config core.hooksPath .githooks   # point git at the tracked hooks dir
scripts/install-tools.sh              # installs shellcheck + gitleaks (+ all tools)
```

### Automatic application via chezmoi

`run_onchange_after_apply-terminal-font.sh.tmpl` wires the fixer into
`chezmoi apply`. It calls `{{ .chezmoi.sourceDir }}/scripts/fix-terminal-font.sh`
and embeds sha256 hashes of both scripts, so chezmoi re-runs it only when the
scripts change. Because the fixer is idempotent, running it on every relevant
apply is safe (it no-ops when the font is already correct).

## Session handover — current state

- Repo initialized on `main`; chezmoi source dir configured and verified
  (`chezmoi diff` clean, source matches live `$HOME` files).
- Imported so far: `~/.zshrc`, `~/.gitconfig`, `~/.config/kilo/kilo.jsonc`.
- Terminal tooling landed and verified: `scripts/detect-terminal.sh`,
  idempotent `scripts/fix-terminal-font.sh`, and the
  `run_onchange_after_apply-terminal-font.sh.tmpl` hook that runs the fixer on
  `chezmoi apply` (no-ops when the font already matches).
- Shell stack moved to **Oh My Zsh + Starship**: `dot_zshrc` carries the
  `plugins=(...)` list and `run_onchange_before_install-oh-my-zsh.sh`
  bootstraps OMZ and external plugins on apply.
- Tooling centralized in a `Brewfile` + `scripts/install-tools.sh`, auto-run via
  `run_onchange_after_install-tools.sh.tmpl` (dev/SRE/DevOps/SecOps toolset).
- Config added: `dot_config/starship.toml`, `dot_tmux.conf`,
  `dot_config/atuin/config.toml`, and `git-delta` in `dot_gitconfig`.
- A tracked pre-commit hook lives in `.githooks/` running **gitleaks** +
  **shellcheck** (enable per clone with `git config core.hooksPath .githooks`).
- Git remote is set: `origin` at `ssh://git@git.gocy.org:2222/krystian/dotfiles.git`.

### Environment facts (this machine)

- macOS (darwin 25.5.0), shell **zsh**, terminal **iTerm2**.
- iTerm2 font was changed to **Hack Nerd Font Mono** (`HackNFM-Regular 12`) so
  Starship's Nerd Font glyphs render. Font files live in `~/Library/Fonts`
  (`font-hack-nerd-font` via brew).
- Prompt: **Starship**, initialized in `~/.zshrc`, config tracked at
  `dot_config/starship.toml` (k8s/aws modules enabled).
- Shell framework: **Oh My Zsh** (theme empty; Starship owns the prompt).

### Open / next steps

- [x] Toolset (Brewfile) installed and config applied on this host; verified via
  `chezmoi diff` (clean) and a fresh-shell load check.
- [x] Committed and pushed to `origin/main` (in sync).
- [ ] Optional: `atuin login`/`atuin sync` to enable synced history (off by
  default).
- [ ] Other `~/.config` candidates not yet imported: `fish`, `iterm2`,
  `packer`. Import selectively with `chezmoi add` if desired.
- [ ] Consider a `.chezmoiignore` review as more files are added.

<!-- BEGIN BEADS INTEGRATION v:1 profile:minimal hash:7510c1e2 -->
## Beads Issue Tracker

This project uses **bd (beads)** for issue tracking. Run `bd prime` to see full workflow context and commands.

### Quick Reference

```bash
bd ready              # Find available work
bd show <id>          # View issue details
bd update <id> --claim  # Claim work
bd close <id>         # Complete work
```

### Rules

- Use `bd` for ALL task tracking — do NOT use TodoWrite, TaskCreate, or markdown TODO lists
- Run `bd prime` for detailed command reference and session close protocol
- Use `bd remember` for persistent knowledge — do NOT use MEMORY.md files

**Architecture in one line:** issues live in a local Dolt DB; sync uses `refs/dolt/data` on your git remote; `.beads/issues.jsonl` is a passive export. See https://github.com/gastownhall/beads/blob/main/docs/SYNC_CONCEPTS.md for details and anti-patterns.

## Session Completion

**When ending a work session**, you MUST complete ALL steps below. Work is NOT complete until `git push` succeeds.

**MANDATORY WORKFLOW:**

1. **File issues for remaining work** - Create issues for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **PUSH TO REMOTE** - This is MANDATORY:
   ```bash
   git pull --rebase
   git push
   git status  # MUST show "up to date with origin"
   ```
5. **Clean up** - Clear stashes, prune remote branches
6. **Verify** - All changes committed AND pushed
7. **Hand off** - Provide context for next session

**CRITICAL RULES:**
- Work is NOT complete until `git push` succeeds
- NEVER stop before pushing - that leaves work stranded locally
- NEVER say "ready to push when you are" - YOU must push
- If push fails, resolve and retry until it succeeds
<!-- END BEADS INTEGRATION -->
