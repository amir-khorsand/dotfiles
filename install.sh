#!/usr/bin/env bash
#
# Fedora developer dotfiles installer.
#
#   ./install.sh
#
# The script is safe to run again: package and service operations are
# idempotent, existing configs are backed up before linking, and links
# already owned by this checkout are left in place.
# Fish is installed as a package only; no Fish configuration is managed.
set -euo pipefail

# ---------------------------------------------------------------- helpers
bold=$'\e[1m' green=$'\e[32m' yellow=$'\e[33m' red=$'\e[31m' reset=$'\e[0m'
step() { printf '\n%s==>%s %s%s%s\n' "$green" "$reset" "$bold" "$*" "$reset"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '    %s!%s %s\n' "$yellow" "$reset" "$*"; }
die()  { printf '%sx%s %s\n' "$red" "$reset" "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# ---------------------------------------------------------------- setup
REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
[[ -d "$REPO_DIR/.config" && -f "$REPO_DIR/.stow-local-ignore" ]] \
  || die "run this script from a dotfiles checkout (missing .config or .stow-local-ignore in $REPO_DIR)"
USER_NAME="${USER:-$(id -un)}"
SUDO=()
if ((EUID != 0)); then
  have sudo || die "sudo is needed to install packages"
  SUDO=(sudo)
fi

# ---------------------------------------------------------------- 1. OS check
step "Checking operating system"
[[ -r /etc/os-release ]] || die "can't detect the distro (/etc/os-release missing)"
grep -q '^ID=fedora' /etc/os-release \
  || die "this installer targets Fedora only (found: $(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2- | tr -d '\"' || echo unknown))"
info "Fedora detected"

# ---------------------------------------------------------------- 2. core packages
step "Installing core packages (dnf)"
"${SUDO[@]}" dnf install -y \
  git gh stow fish kitty neovim tmux fastfetch fzf zoxide ripgrep fd-find bat \
  curl unzip dnf-plugins-core
info "git, gh, stow, fish, kitty, neovim, tmux, fastfetch, fzf, zoxide, ripgrep, fd, bat, curl, unzip"

# ---------------------------------------------------------------- 3. LazyGit
step "Installing LazyGit (COPR)"
if ! rpm -q lazygit >/dev/null 2>&1; then
  "${SUDO[@]}" dnf copr enable -y atim/lazygit
  "${SUDO[@]}" dnf install -y lazygit
  info "lazygit installed from atim/lazygit"
else
  info "lazygit is already installed"
fi

# ---------------------------------------------------------------- 4. Docker
step "Installing Docker Engine + Compose"
# Official Docker Fedora repository (idempotent: skip if already configured).
if [[ ! -f /etc/yum.repos.d/docker-ce.repo ]]; then
  "${SUDO[@]}" dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
  info "added Docker Fedora repo"
else
  info "Docker Fedora repo already configured"
fi

"${SUDO[@]}" dnf install -y \
  docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
info "docker-ce, docker-ce-cli, containerd.io, docker-buildx-plugin, docker-compose-plugin"

"${SUDO[@]}" systemctl enable --now docker
info "docker service enabled and started"

# WARNING: Membership in the 'docker' group is effectively root-equivalent.
# Any user in this group can gain root by running a privileged container
# (for example: docker run --privileged -v /:/host alpine chroot /host).
# Only add users you trust. Log out and back in (or run 'newgrp docker')
# for the group change to take effect.
if ! getent group docker >/dev/null 2>&1; then
  die "the docker group was not created by the Docker package installation"
fi
if id -nG "$USER_NAME" | grep -qw docker; then
  info "user $USER_NAME is already in the docker group"
else
  "${SUDO[@]}" usermod -aG docker "$USER_NAME"
  info "added user $USER_NAME to the docker group (log out and back in to take effect)"
fi

# ---------------------------------------------------------------- 5. backup
step "Backing up existing configs"
BACKUP_DIR=""
backed_up=0

# Return success when a path resolves inside this checkout. readlink -f
# handles both absolute and relative links, including links in parent dirs.
is_repo_path() {
  local path=$1 resolved
  resolved="$(readlink -f -- "$path" 2>/dev/null || true)"
  [[ -n $resolved && ( $resolved == "$REPO_DIR" || $resolved == "$REPO_DIR"/* ) ]]
}

# A real directory containing only links into this checkout is already
# managed by Stow; do not move it or create a backup on every rerun.
has_only_repo_links() {
  local dir=$1 entry resolved
  [[ -d $dir && ! -L $dir ]] || return 1
  while IFS= read -r -d '' entry; do
    # Directories are traversed by find; all non-directories must be our links.
    [[ -d $entry && ! -L $entry ]] && continue
    resolved="$(readlink -f -- "$entry" 2>/dev/null || true)"
    [[ -n $resolved && ( $resolved == "$REPO_DIR" || $resolved == "$REPO_DIR"/* ) ]] || return 1
  done < <(find "$dir" -mindepth 1 -print0)
  return 0
}

make_backup_dir() {
  if [[ -z $BACKUP_DIR ]]; then
    local stamp base candidate n
    stamp="$(date +%Y%m%d_%H%M%S)"
    base="$HOME/.dotfiles_backup_$stamp"
    candidate=$base
    n=0
    # Avoid merging with an earlier backup if two runs share a timestamp.
    while [[ -e $candidate ]]; do
      n=$((n + 1))
      candidate="${base}_$n"
    done
    mkdir -p -- "$candidate"
    BACKUP_DIR=$candidate
  fi
}

display_path() {
  local path=$1
  if [[ $path == "$HOME"/* ]]; then
    printf '~/%s' "${path#"$HOME"/}"
  else
    printf '%s' "$path"
  fi
}

for rel in .config/nvim .config/kitty .config/fastfetch; do
  target="$HOME/$rel"
  [[ -e $target || -L $target ]] || continue
  is_repo_path "$target" && continue
  has_only_repo_links "$target" && continue
  make_backup_dir
  mkdir -p -- "$BACKUP_DIR/$(dirname -- "$rel")"
  mv -- "$target" "$BACKUP_DIR/$rel"
  info "$rel -> $(display_path "$BACKUP_DIR")/$rel"
  backed_up=1
done
if ((backed_up)); then
  info "backup saved in $(display_path "$BACKUP_DIR")"
else
  info "nothing to back up"
fi

# ---------------------------------------------------------------- 6. link
step "Linking configs with stow"
# The explicit target keeps this correct even when the checkout is not
# directly beneath $HOME; the package operation is stow --restow . from root.
( cd "$REPO_DIR" && stow --restow . --target="$HOME" )
info "stowed $REPO_DIR -> $HOME"

# ---------------------------------------------------------------- summary
printf '\n%s✓ Fedora dotfiles installed%s\n' "$green$bold" "$reset"
printf '  Log out and back in so the docker group change takes effect.\n'
printf '  To make Fish your default login shell, run manually:\n'
printf '    chsh -s "$(which fish)"\n'
printf '  This script does not create or manage any Fish configuration.\n'
printf '  Authenticate GitHub CLI and set your Git identity:\n'
printf '    gh auth login\n'
printf '    git config --global user.name "Your Name"\n'
printf '    git config --global user.email "you@example.com"\n'
if ((backed_up)); then
  printf '  Your old configs are in %s\n' "$(display_path "$BACKUP_DIR")"
fi
