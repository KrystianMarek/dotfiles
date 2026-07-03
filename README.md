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

## Bootstrap a new machine

```bash
brew install chezmoi
mkdir -p ~/.config/chezmoi
printf 'sourceDir = "%s/Development/dotfiles"\n' "$HOME" > ~/.config/chezmoi/chezmoi.toml
git clone <this-repo-url> ~/Development/dotfiles
chezmoi diff     # preview what would change in $HOME
chezmoi apply    # write the changes
```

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
