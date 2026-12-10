#!/bin/bash

# Verification script for dotfiles installation
# This script checks if essential tools are installed correctly

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

FAILED=0
PASSED=0

# Detect OS
OS="$(uname -s)"
if [[ "$OS" == "Linux" ]]; then
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        DISTRO="$ID"
    else
        DISTRO="unknown"
    fi
elif [[ "$OS" == "Darwin" ]]; then
    DISTRO="macos"
else
    DISTRO="unknown"
fi

# desktop (default) or server — must match chezmoi data dotfiles_profile for Ansible/Windows
DOTFILES_PROFILE="${DOTFILES_PROFILE:-desktop}"

# Check if running inside a container
is_container() {
    [[ -f /.dockerenv ]] || [[ -f /run/.containerenv ]] || grep -qE 'docker|lxc|containerd' /proc/1/cgroup 2>/dev/null
}

check_command() {
    local cmd=$1
    local description=$2

    if command -v "$cmd" &> /dev/null; then
        echo -e "${GREEN}[PASS]${NC} $description ($cmd)"
        ((PASSED++)) || true
    else
        echo -e "${RED}[FAIL]${NC} $description ($cmd)"
        ((FAILED++)) || true
    fi
}

check_command_alternatives() {
    local cmds=$1
    local description=$2

    for cmd in $cmds; do
        if command -v "$cmd" &> /dev/null; then
            echo -e "${GREEN}[PASS]${NC} $description ($cmd)"
            ((PASSED++)) || true
            return
        fi
    done
    echo -e "${RED}[FAIL]${NC} $description ($cmds)"
    ((FAILED++)) || true
}

check_command_with_paths() {
    local cmd=$1
    local description=$2
    shift 2
    local fallback_paths=("$@")

    if command -v "$cmd" &> /dev/null; then
        echo -e "${GREEN}[PASS]${NC} $description ($cmd)"
        ((PASSED++)) || true
        return
    fi

    for path in "${fallback_paths[@]}"; do
        if [[ -x "$path" ]]; then
            echo -e "${GREEN}[PASS]${NC} $description ($path)"
            ((PASSED++)) || true
            return
        fi
    done

    echo -e "${RED}[FAIL]${NC} $description ($cmd)"
    ((FAILED++)) || true
}

check_command_with_path() {
    local cmd=$1
    local fallback_path=$2
    local description=$3

    check_command_with_paths "$cmd" "$description" "$fallback_path"
}

check_file() {
    local file=$1
    local description=$2

    if [[ -f "$file" ]]; then
        echo -e "${GREEN}[PASS]${NC} $description ($file)"
        ((PASSED++)) || true
    else
        echo -e "${RED}[FAIL]${NC} $description ($file)"
        ((FAILED++)) || true
    fi
}

check_dir() {
    local dir=$1
    local description=$2

    if [[ -d "$dir" ]]; then
        echo -e "${GREEN}[PASS]${NC} $description ($dir)"
        ((PASSED++)) || true
    else
        echo -e "${RED}[FAIL]${NC} $description ($dir)"
        ((FAILED++)) || true
    fi
}

check_flatpak() {
    local app_id=$1
    local description=$2

    if ! command -v flatpak &> /dev/null; then
        echo -e "${RED}[FAIL]${NC} $description - flatpak not available"
        ((FAILED++)) || true
        return
    fi

    if flatpak list --app 2>/dev/null | grep -q "$app_id"; then
        echo -e "${GREEN}[PASS]${NC} $description ($app_id)"
        ((PASSED++)) || true
    else
        echo -e "${RED}[FAIL]${NC} $description ($app_id)"
        ((FAILED++)) || true
    fi
}

check_mise_tool() {
    local tool=$1
    local description=$2

    if ! command -v mise &> /dev/null; then
        echo -e "${RED}[FAIL]${NC} $description - mise not available"
        ((FAILED++)) || true
        return
    fi

    # Source mise if available
    if [[ -f "$HOME/.local/bin/mise" ]]; then
        eval "$("$HOME/.local/bin/mise" activate bash 2>/dev/null)" || true
    elif command -v mise &> /dev/null; then
        eval "$(mise activate bash 2>/dev/null)" || true
    fi

    # `mise where` succeeds only if mise read the config and installed the
    # configured version. No PATH fallback: CI runners ship their own
    # runtimes, which would mask a broken mise setup.
    local install_path
    if install_path=$(mise where "$tool" 2>/dev/null) && [[ -n "$install_path" ]]; then
        echo -e "${GREEN}[PASS]${NC} $description (mise: $install_path)"
        ((PASSED++)) || true
    else
        echo -e "${RED}[FAIL]${NC} $description ($tool not installed by mise)"
        ((FAILED++)) || true
    fi
}

# Ansible's become plugin cannot parse sudo-rs password prompts, so the install
# script pins the traditional sudo. Guard against that pinning regressing.
check_sudo_not_sudo_rs() {
    if ! command -v sudo &> /dev/null; then
        echo -e "${RED}[FAIL]${NC} sudo is not installed"
        ((FAILED++)) || true
        return
    fi

    local version
    version="$(sudo -V 2>/dev/null | head -1)"

    if [[ "$version" == *sudo-rs* ]]; then
        echo -e "${RED}[FAIL]${NC} sudo is sudo-rs ($version) - Ansible become will time out"
        ((FAILED++)) || true
    else
        echo -e "${GREEN}[PASS]${NC} sudo is not sudo-rs ($version)"
        ((PASSED++)) || true
    fi
}

# Check Homebrew cask app (macOS)
check_cask_app() {
    local app_name=$1
    local description=$2

    if [[ -d "/Applications/$app_name.app" ]] || [[ -d "$HOME/Applications/$app_name.app" ]]; then
        echo -e "${GREEN}[PASS]${NC} $description ($app_name)"
        ((PASSED++)) || true
    else
        echo -e "${RED}[FAIL]${NC} $description ($app_name)"
        ((FAILED++)) || true
    fi
}

echo "============================================"
echo "Dotfiles Installation Verification"
echo "============================================"
echo "OS: $OS | Distro: $DISTRO | dotfiles_profile: $DOTFILES_PROFILE"
if is_container; then
    echo "Environment: Container (GUI apps not tested)"
fi
echo ""

# ===== CORE TOOLS (All platforms) =====
echo "--- Core Tools ---"
check_command_with_paths "chezmoi" "Chezmoi" "$HOME/bin/chezmoi" "$HOME/.local/bin/chezmoi" "/usr/local/bin/chezmoi"
check_command "mise" "mise version manager"
check_command "git" "Git"
check_command "gh" "GitHub CLI"

echo ""
echo "--- Shell & Terminal ---"
check_command "zsh" "Zsh shell"
check_command "tmux" "Tmux"
check_file "$HOME/.zshrc" "Zsh config"
check_file "$HOME/.tmux.conf" "Tmux config"
check_file "$HOME/.config/starship.toml" "Starship config"
check_file "$HOME/.local/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" "zsh-autosuggestions"
check_file "$HOME/.local/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" "zsh-syntax-highlighting"

echo ""
echo "--- Editors ---"
check_command "nvim" "Neovim"
check_dir "$HOME/.config/nvim" "Neovim config directory"

echo ""
echo "--- CLI Development Tools ---"
check_command "rg" "Ripgrep"
check_command "fzf" "FZF"
check_command_alternatives "fd fdfind" "fd-find"
check_command "bat" "bat"
check_command "lazygit" "Lazygit"
check_command "glow" "Glow"
check_command_alternatives "task go-task" "Task (go-task)"
check_command_with_path "poetry" "$HOME/.local/bin/poetry" "Poetry"
check_command "luarocks" "LuaRocks"

echo ""
echo "--- Build Tools ---"
check_command "gcc" "GCC"
check_command "make" "Make"
check_command "autoconf" "Autoconf"

# ===== LANGUAGE RUNTIMES =====
echo ""
echo "--- Language Runtimes (via mise) ---"
check_mise_tool "node" "Node.js"
check_mise_tool "python" "Python"
check_mise_tool "go" "Go"
check_mise_tool "rust" "Rust"
check_mise_tool "starship" "Starship prompt"
check_mise_tool "delta" "delta"

# ===== INFRASTRUCTURE (All platforms) =====
echo ""
echo "--- Infrastructure Tools ---"
check_command "kubectl" "kubectl"
check_command "helm" "Helm"
check_command "terraform" "Terraform"

# ===== OS-SPECIFIC TOOLS =====
echo ""
echo "--- OS-Specific Tools ---"

if [[ "$OS" == "Linux" ]]; then
    check_command_alternatives "inotifywait inotify-wait" "inotify-tools"
    check_command "docker" "Docker"
    check_sudo_not_sudo_rs

    if [[ "$DOTFILES_PROFILE" != "server" ]]; then
        check_command "gnome-tweaks" "GNOME Tweaks"
        check_command "flatpak" "Flatpak"
    fi

    # GUI apps and flatpak apps require display server, not testable in containers
    if ! is_container && [[ "$DOTFILES_PROFILE" != "server" ]]; then
        echo ""
        echo "--- GUI Applications (Native) ---"
        check_command "brave-browser" "Brave Browser"
        check_command "codium" "VSCodium"
        check_command "blender" "Blender"

        echo ""
        echo "--- Flatpak Applications ---"
        check_flatpak "com.obsproject.Studio" "OBS Studio"
        check_flatpak "org.videolan.VLC" "VLC Media Player"
        check_flatpak "org.tenacityaudio.Tenacity" "Tenacity Audio"
        check_flatpak "md.obsidian.Obsidian" "Obsidian"
        check_flatpak "org.gimp.GIMP" "GIMP"
        check_flatpak "rest.insomnia.Insomnia" "Insomnia"
        check_flatpak "com.github.johnfactotum.Foliate" "Foliate"
        check_flatpak "org.gnome.meld" "Meld"
        check_flatpak "org.sqlitebrowser.sqlitebrowser" "DB Browser for SQLite"
    fi

elif [[ "$OS" == "Darwin" ]]; then
    check_command "fswatch" "fswatch"
    check_command "mo" "Mole"
    check_command "pinentry-mac" "pinentry-mac"

    if [[ "$DOTFILES_PROFILE" != "server" ]]; then
        echo ""
        echo "--- GUI Applications (Homebrew Cask) ---"
        check_cask_app "Brave Browser" "Brave Browser"
        check_cask_app "VSCodium" "VSCodium"
        check_cask_app "Blender" "Blender"
        check_cask_app "OBS" "OBS Studio"
        check_cask_app "VLC" "VLC Media Player"
        check_cask_app "Obsidian" "Obsidian"
        check_cask_app "GIMP" "GIMP"
        check_cask_app "Insomnia" "Insomnia"
        check_cask_app "Meld" "Meld"
        check_cask_app "DB Browser for SQLite" "DB Browser for SQLite"
    fi
fi

# ===== FONTS =====
echo ""
echo "--- Fonts ---"
if [[ "$OS" == "Darwin" ]]; then
    FONT_DIR="$HOME/Library/Fonts"
else
    FONT_DIR="$HOME/.fonts"
fi

if ls "$FONT_DIR"/JetBrainsMono* &> /dev/null 2>&1; then
    echo -e "${GREEN}[PASS]${NC} JetBrains Mono Nerd Font"
    ((PASSED++)) || true
else
    echo -e "${RED}[FAIL]${NC} JetBrains Mono Nerd Font ($FONT_DIR)"
    ((FAILED++)) || true
fi

# macOS installs D2Coding through a Homebrew cask, which the server profile skips
if [[ "$OS" == "Linux" ]]; then
    if ls "$FONT_DIR"/D2Coding/D2Coding*.ttf &> /dev/null 2>&1; then
        echo -e "${GREEN}[PASS]${NC} D2Coding font"
        ((PASSED++)) || true
    else
        echo -e "${RED}[FAIL]${NC} D2Coding font ($FONT_DIR)"
        ((FAILED++)) || true
    fi
fi

# ===== SUMMARY =====
echo ""
echo "============================================"
echo "Results Summary"
echo "============================================"
echo -e "  ${GREEN}Passed${NC}:  $PASSED"
echo -e "  ${RED}Failed${NC}:  $FAILED"
echo "============================================"

if [[ $FAILED -gt 0 ]]; then
    echo -e "${RED}Some checks failed!${NC}"
    exit 1
else
    echo -e "${GREEN}All checks passed!${NC}"
    exit 0
fi
