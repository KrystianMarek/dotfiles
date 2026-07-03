# Brewfile - single source of truth for CLI tools/apps.
# Applied idempotently by `scripts/install-tools.sh` (which runs `brew bundle`),
# itself wired into `chezmoi apply` via run_onchange_after_install-tools.sh.tmpl.
# `brew bundle` skips anything already installed, so re-runs are safe.
#
# Manual use:  brew bundle --file=Brewfile   (or: scripts/install-tools.sh)

# ---------------------------------------------------------------------------
# Core CLI / modern Unix replacements
# ---------------------------------------------------------------------------
brew "ripgrep"        # rg: fast grep
brew "fd"             # friendly find
brew "bat"            # cat with syntax highlighting
brew "eza"            # modern ls
brew "fzf"            # fuzzy finder
brew "zoxide"         # smarter cd
brew "jq"             # JSON processor
brew "yq"             # YAML/JSON/XML processor
brew "git-delta"      # syntax-highlighting git pager
brew "lazygit"        # git TUI
brew "gh"             # GitHub CLI
brew "tealdeer"       # tldr: concise command examples
brew "btop"           # resource monitor
brew "dust"           # du, visual
brew "duf"            # df, friendly
brew "procs"          # ps, modern
brew "sd"             # sed, simpler find/replace
brew "shellcheck"     # shell linter (used by the pre-commit hook)

# ---------------------------------------------------------------------------
# Shell / session / environments
# ---------------------------------------------------------------------------
brew "starship"       # cross-shell prompt
brew "atuin"          # searchable, synced shell history
brew "direnv"         # per-directory environments
brew "mise"           # runtime/version manager + task runner
brew "tmux"           # terminal multiplexer

# ---------------------------------------------------------------------------
# SRE / DevOps: Kubernetes, containers, cloud, IaC
# ---------------------------------------------------------------------------
brew "kubernetes-cli" # kubectl
brew "kubectx"        # kubectx + kubens
brew "kubecolor"      # colorized kubectl output
brew "k9s"            # Kubernetes TUI
brew "stern"          # multi-pod log tailing
brew "helm"           # Kubernetes package manager
brew "kustomize"      # Kubernetes config management
brew "kind"           # Kubernetes in Docker
brew "k3d"            # k3s in Docker
brew "lazydocker"     # docker TUI
brew "dive"           # explore docker image layers
brew "ctop"           # container metrics TUI
brew "opentofu"       # Terraform-compatible IaC engine (tofu), homebrew-core
brew "terraform-docs" # generate Terraform/OpenTofu docs
brew "awscli"         # AWS CLI
# For upstream Terraform + tflint (third-party taps require `brew trust`):
#   brew tap hashicorp/tap && brew trust hashicorp/tap
#   brew install hashicorp/tap/terraform
#   brew tap terraform-linters/tap && brew trust terraform-linters/tap
#   brew install terraform-linters/tap/tflint

# ---------------------------------------------------------------------------
# SecOps / DevSecOps
# ---------------------------------------------------------------------------
brew "gitleaks"       # secret scanning (used by the pre-commit hook)
brew "trufflehog"     # deep secret detection
brew "trivy"          # vuln/IaC/container/SBOM scanner
brew "checkov"        # IaC misconfiguration scanning
brew "tfsec"          # Terraform security scanner
brew "hadolint"       # Dockerfile linter
brew "shfmt"          # shell formatter
brew "grype"          # vulnerability scanner
brew "syft"           # SBOM generator
brew "cosign"         # sign/verify artifacts & images
brew "sops"           # encrypted secrets
brew "age"            # modern file encryption (sops backend)

# ---------------------------------------------------------------------------
# Fonts (Nerd Font provides Starship/powerline glyphs)
# ---------------------------------------------------------------------------
cask "font-hack-nerd-font"

# ---------------------------------------------------------------------------
# GUI apps (uncomment the ones you want on a given host)
# ---------------------------------------------------------------------------
# cask "visual-studio-code"
# cask "orbstack"            # fast Docker/K8s runtime for macOS
# cask "wireshark"
# cask "rectangle"           # window management
