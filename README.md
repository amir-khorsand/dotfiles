# Dotfiles

Fedora developer configuration for **Fish**, **Kitty**, **Neovim**, **Fastfetch**, **tmux**, **LazyGit**, and **Docker Engine + Compose**. Neovim and Kitty use the **Kanagawa Wave** theme; Kitty uses JetBrainsMono Nerd Font Mono.

## Install on Fedora

```bash
git clone https://github.com/CodeOpsHQ/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` is idempotent. It checks for Fedora, installs the development packages with `dnf`, configures Docker's official Fedora repository, enables Docker, and adds your user to the `docker` group. Existing Neovim, Kitty, and Fastfetch configurations are moved to `~/.dotfiles_backup_<YYYYMMDD_HHMMSS>` before GNU Stow links this checkout into your home directory.

Fish is installed as a package only. This repository does not create or manage Fish configuration. To optionally make it your login shell, run this yourself after installation:

```bash
chsh -s "$(which fish)"
```

Log out and back in after installation so the Docker group membership takes effect. Membership in the `docker` group is root-equivalent; only grant it to trusted users.

Complete the local account setup with:

```bash
gh auth login
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

To refresh the links after pulling changes:

```bash
cd ~/dotfiles
stow --restow --target="$HOME" .
```

## Configuration

- `.config/nvim/init.lua` — standalone Neovim configuration with Kanagawa Wave, Telescope, Neo-tree, Treesitter, LSP, completion, and formatting.
- `.config/kitty/kitty.conf` — Kanagawa Wave palette, JetBrainsMono Nerd Font Mono, and confirmation for large pastes.
- `.config/fastfetch/config.jsonc` — Fastfetch layout and system modules.
- `.config/tmux/tmux.conf` — tmux configuration using Fish as its default shell.

`bootstrap.sh` is retained as a compatibility wrapper; use `install.sh` for new installations.

For the bilingual Persian/English cheat sheet, see [the developer first-aid guide](<Firs Aid Help for my dummy and lazy friend.md>). The guide is excluded from Stow and remains in the checkout rather than being linked into `$HOME`.

## License

MIT; see [LICENSE](LICENSE).
