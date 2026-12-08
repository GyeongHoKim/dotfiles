# dotfiles

[![Linux & macOS](https://github.com/GyeongHoKim/dotfiles/actions/workflows/test-install.yml/badge.svg)](https://github.com/GyeongHoKim/dotfiles/actions/workflows/test-install.yml)

This repo contains the configuration to setup my machines for web development. It uses [Chezmoi](https://chezmoi.io) as the dotfile manager.

Supported platforms: **Fedora**, **Debian/Ubuntu**, **macOS**, and **Windows 11**

## Continuous integration

[`.github/workflows/test-install.yml`](.github/workflows/test-install.yml) exercises **only the server profile** (`dotfiles_profile=server`), matching headless GitHub-hosted runners: **Fedora**, **Ubuntu**, and **Debian** via Docker, plus **macOS** on `macos-latest` and **Windows Server** on `windows-latest`. Each job runs `tests/verify_install.sh` (or `tests/verify_install.ps1` on Windows) with `DOTFILES_PROFILE=server`, then applies a second time, and a third time after clearing chezmoi's script state, so that every script is also run on top of a finished installation. On Windows the first apply runs the scripts under Windows PowerShell 5.1, as on a new machine, and the later ones under PowerShell 7. On pull requests, `tests/check_orphans.sh` reports targets that left the source state without an entry in `.chezmoiremove`. Desktop/GUI installs are not tested in CI; GitHub-hosted x64 Windows runners are Windows Server, so the Windows 11 desktop packages are not covered.

## Quick install

**Linux / macOS** — default (includes GUI desktop apps where applicable):

```shell
export GITHUB_USERNAME=GyeongHoKim
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply $GITHUB_USERNAME
```

On **macOS**, install [Homebrew](https://brew.sh) first; the setup stops with an error without it.

The first apply replaces existing files such as `~/.zshrc` and `~/.ssh/config`. Before it does, it copies every file it is about to replace to `~/.local/state/dotfiles/backup/<timestamp>/` (Windows: `%LOCALAPPDATA%\dotfiles\backup\<timestamp>\`). To review the changes before anything is written, run `chezmoi init $GITHUB_USERNAME` and `chezmoi diff` first, then `chezmoi apply`.

**Headless / server (no GUI packages):** if you want to install **without** GUI-oriented applications—especially on **server machines**—use `dotfiles_profile=server`. Pass it on the first apply:

```shell
export GITHUB_USERNAME=GyeongHoKim
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply $GITHUB_USERNAME --override-data '{"dotfiles_profile":"server"}'
```

Or after setup, run:

```shell
chezmoi apply --override-data '{"dotfiles_profile":"server"}'
```

To keep this choice permanently, add to `~/.config/chezmoi/chezmoi.toml`:

```toml
[data]
    dotfiles_profile = "server"
```

The default profile is `desktop` (see `.chezmoi.toml.tmpl`). With `server`, the playbooks and Windows script skip things like Flatpak/GUI apps, WezTerm, Brave/VSCodium/Blender, macOS Casks and Docker Desktop DMG, and the listed Windows GUI winget packages.

---

**Windows 11:**

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process
$env:GITHUB_USERNAME = "GyeongHoKim"
& ([scriptblock]::Create((irm 'https://get.chezmoi.io/ps1'))) init --apply $env:GITHUB_USERNAME
```

**Windows, headless / server (no GUI packages):**

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process
$env:GITHUB_USERNAME = "GyeongHoKim"
& ([scriptblock]::Create((irm 'https://get.chezmoi.io/ps1'))) init --apply $env:GITHUB_USERNAME --override-data '{"dotfiles_profile":"server"}'
```

---

## Recovering from a failed install

`chezmoi apply` stops at the first script that fails. A script that failed is not recorded as finished, and every script can run more than once, so **running `chezmoi apply` again continues where it stopped**. If the failure needs a fix in this repo, fetch it first with `chezmoi update`.

The Ansible playbook has two kinds of steps:

- **Core steps** (system packages, zsh, mise and the language runtimes) stop the playbook when they fail, because the rest of the setup depends on them.
- **Optional steps** (GUI apps, Docker, kubectl, Terraform, fonts and the like) are skipped when they fail. The playbook lists them at the end of its output and in `~/.local/state/dotfiles/bootstrap-failed`, and the next `chezmoi apply` runs the playbook again. When the same steps fail a second time it is not retried automatically; start it again with `chezmoi state delete-bucket --bucket=entryState` followed by `chezmoi apply`.

On Windows the package script exits with an error while any package fails to install, so chezmoi runs it again on every apply until all of them succeed.

### Restoring files replaced by the first apply

The originals are in `~/.local/state/dotfiles/backup/<timestamp>/` (Windows: `%LOCALAPPDATA%\dotfiles\backup\<timestamp>\`), under the same relative paths. Copy a file back to restore it; the next `chezmoi apply` asks before it replaces a file that was changed after chezmoi wrote it.

### Starting over

Use this when chezmoi keeps using an old source checkout, or to run every script again from the beginning.

#### Linux / macOS

**Option A — full clean restart (recommended after a fix release)**

Removes chezmoi's source, config, and script state. Files already applied to your home directory are kept; bootstrap scripts run again on the next apply.

```shell
export GITHUB_USERNAME=GyeongHoKim
# Add --override-data when using the server profile (see Quick install above).

chezmoi purge --force

sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply $GITHUB_USERNAME
# Server profile example:
# sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply $GITHUB_USERNAME --override-data '{"dotfiles_profile":"server"}'
```

**Option B — keep chezmoi, refresh source and re-run scripts**

Use this if you prefer not to remove chezmoi's configuration entirely. Requires `chezmoi` on your `PATH` (often `~/bin` or `~/.local/bin` after the first install attempt).

```shell
export GITHUB_USERNAME=GyeongHoKim

# Fetch the latest dotfiles from GitHub and re-apply
chezmoi update --init --apply
# Server profile example:
# chezmoi update --init --apply --override-data '{"dotfiles_profile":"server"}'

# Force run_once_* scripts (e.g. Ansible bootstrap) to run again
chezmoi state delete-bucket --bucket=scriptState
chezmoi apply
# Server profile example:
# chezmoi apply --override-data '{"dotfiles_profile":"server"}'
```

If `run_onchange_*` hooks should also re-run (for example after `dot_bootstrap/setup.yml` changed), clear their state as well:

```shell
chezmoi state delete-bucket --bucket=entryState
chezmoi apply
```

**Linux only — package manager errors after a partial run**

The playbook removes the empty keyrings that an interrupted key download used to leave in `/usr/share/keyrings/`. If `apt update` or the playbook still fails with conflicting repo settings (for example duplicate `Signed-By` keyrings), fix or remove the broken entries under `/etc/apt/sources.list.d/` (or the equivalent DNF repo files), then run **Option A** or **Option B** again.

#### Windows 11

```powershell
$env:GITHUB_USERNAME = "GyeongHoKim"

chezmoi purge --force

& ([scriptblock]::Create((irm 'https://get.chezmoi.io/ps1'))) init --apply $env:GITHUB_USERNAME
# Server profile example:
# & ([scriptblock]::Create((irm 'https://get.chezmoi.io/ps1'))) init --apply $env:GITHUB_USERNAME --override-data '{"dotfiles_profile":"server"}'
```

If you prefer not to purge, run `chezmoi update --init --apply`, then `chezmoi state delete-bucket --bucket=scriptState`, then `chezmoi apply` (with `--override-data` if you use the server profile).

---

## What gets installed

Versions for language runtimes are **“latest” / LTS** at install time (see `dot_config/mise/config.toml`). Only the zsh plugins are pinned to a release. Reverting a commit of this repo therefore restores the configuration, not the versions of the tools that were installed.

**Shell and terminal:** zsh, [Oh My Zsh](https://ohmyz.sh/) with zsh-autosuggestions and zsh-syntax-highlighting, [Starship](https://starship.rs) prompt (shared with PowerShell), tmux, JetBrains Mono Nerd Font and D2Coding (download). Terminals, tmux and Neovim share the [Kanagawa](https://github.com/rebelot/kanagawa.nvim) Wave palette.

**Editor:** Neovim (LazyVim-oriented layout from this repo).

**Language runtimes and tools ([mise](https://mise.jdx.dev)):** Node.js LTS, Python, Go, Rust, Starship, [delta](https://github.com/dandavison/delta) (via `mise install` and related hooks).

**CLI:** Git, GitHub CLI (`gh`), ripgrep, fzf, fd, lazygit, [glow](https://github.com/charmbracelet/glow) (terminal markdown reader), go-task, zoxide, build tooling (gcc, make, autoconf, etc.), Poetry (after Python), LuaRocks, Bun (install script).

**Infra:** kubectl, helm, terraform.

**Linux (Fedora, Debian/Ubuntu):** Docker CE (+ compose/buildx plugins), GNOME Tweaks, inotify-tools, flatpak, podman-compose, Brave Browser, VSCodium (`codium`), Blender, WezTerm (Fedora COPR / Debian repo), Flatpak apps from Flathub (OBS, VLC, Tenacity, Obsidian, GIMP, Insomnia, Foliate, Meld, DB Browser for SQLite), Tailscale install script.

**macOS:** Homebrew formulae (git, mise, kubectl, terraform, fswatch, etc.), Homebrew Casks (VSCodium, Brave, Blender, OBS, VLC, Obsidian, GIMP, Insomnia, Meld, DB Browser for SQLite, WezTerm, Ghostty, D2Coding font), Docker Desktop (DMG when not in CI), Rosetta 2 on Apple Silicon when applicable.

**Windows:** winget installs Git, gh, Vim, Neovim, Visual Studio Code, Windows Terminal, WezTerm, PowerShell 7+, fzf, GlazeWM, Zebar, Docker Desktop, kubectl, Terraform, Pulumi, Helm, Task, Node LTS, GNU Make, ripgrep, glow, fd, zoxide, lazygit, Gpg4win, Brave, Obsidian, GIMP, VLC, OBS, Insomnia, mise, Bun (script), and Poetry when `py` is available. JetBrains Mono Nerd Font and D2Coding are downloaded and installed per user. With the server profile, the GUI apps (VS Code, Windows Terminal, WezTerm, GlazeWM, Zebar, Docker Desktop, Gpg4win, Brave, Obsidian, GIMP, VLC, OBS, Insomnia) are skipped.

---

## How the setup runs

**Linux / macOS** — roughly: back up the files about to be replaced, write the dotfiles, install Ansible, run `ansible-playbook` on `dot_bootstrap/setup.yml` with `dotfiles_profile` from Chezmoi data, Oh My Zsh and other `run_once_*` hooks, then `mise install`, which runs again whenever `dot_config/mise/config.toml` changes.

**Windows** — back up the files about to be replaced, write the dotfiles, link the Neovim config, then install the fonts and the packages. Packages are driven by the rendered PowerShell script and the same `dotfiles_profile` value; the script also runs `mise install` and runs again whenever the mise config changes.

### Changes outside the home directory

chezmoi only writes inside the home directory, but the setup scripts also change the system. Removing the dotfiles does not undo these:

- **Linux** — the login shell becomes zsh (`chsh -s /bin/bash` to go back), the user joins the `docker` group, and third-party package repositories are added under `/etc/apt/sources.list.d/` or `/etc/yum.repos.d/`. On Ubuntu 25.10 and newer the `sudo` alternative is switched from sudo-rs to `/usr/bin/sudo.ws`, because Ansible cannot use sudo-rs; `sudo update-alternatives --auto sudo` switches it back.
- **macOS** — the login shell becomes zsh, and Rosetta 2 is installed on Apple Silicon.
- **Windows** — when the script runs elevated, OpenSSH Server is installed and set to start automatically, inbound TCP port 22 is opened in the firewall, and PowerShell 7 becomes the default shell for SSH sessions. To undo: `Stop-Service sshd; Set-Service sshd -StartupType Disabled; Remove-NetFirewallRule -Name OpenSSH-Server-In-TCP`.

---

## Managing language versions

```bash
mise current
mise use -g node@20
mise use python@3.11
cd my-project && mise use node@18
```
