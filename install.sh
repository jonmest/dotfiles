#!/usr/bin/env bash
set -euo pipefail

# Dotfiles installer
# Usage: ./install.sh [--no-packages]
#
# Sets up a fresh system with:
#   - Required packages and CLI tools
#   - Config files via GNU Stow
#   - Nerd Font (JetBrainsMono)

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
SKIP_PACKAGES=false

for arg in "$@"; do
  case "$arg" in
    --no-packages) SKIP_PACKAGES=true ;;
  esac
done

info()  { printf "\033[1;34m::\033[0m %s\n" "$1"; }
ok()    { printf "\033[1;32m::\033[0m %s\n" "$1"; }
warn()  { printf "\033[1;33m::\033[0m %s\n" "$1"; }
error() { printf "\033[1;31m::\033[0m %s\n" "$1"; }

# ---------- Detect OS ----------
if [ -f /etc/os-release ]; then
  . /etc/os-release
  DISTRO="$ID"
elif command -v brew &>/dev/null; then
  DISTRO="macos"
else
  DISTRO="unknown"
fi

# ---------- Package installation ----------
install_packages() {
  info "Installing system packages..."

  case "$DISTRO" in
    ubuntu|debian|pop|linuxmint)
      sudo apt update
      sudo apt install -y git stow fish curl unzip fontconfig build-essential pkg-config libssl-dev
      ;;
    fedora)
      sudo dnf install -y git stow fish curl unzip fontconfig gcc gcc-c++ make openssl-devel pkg-config
      ;;
    arch|manjaro|endeavouros)
      sudo pacman -Syu --noconfirm git stow fish curl unzip fontconfig base-devel openssl pkg-config
      ;;
    macos)
      if ! command -v brew &>/dev/null; then
        info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      fi
      # Xcode CLI tools (needed for cargo builds)
      if ! xcode-select -p &>/dev/null; then
        info "Installing Xcode Command Line Tools..."
        xcode-select --install
        warn "Press any key after Xcode CLI tools finish installing..."
        read -r
      fi
      brew install git stow fish curl
      ;;
    *)
      warn "Unknown distro '$DISTRO' — install git, stow, fish, curl manually"
      return
      ;;
  esac

  ok "System packages installed"
}

install_rust_tools() {
  # Ensure cargo is available
  if ! command -v cargo &>/dev/null; then
    info "Installing Rust toolchain..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
    ok "Rust installed"
  fi

  local tools=(eza bat git-delta zoxide starship difftastic just atuin)
  for tool in "${tools[@]}"; do
    local bin_name="$tool"
    # Map package names to binary names
    case "$tool" in
      git-delta) bin_name="delta" ;;
      difftastic) bin_name="difft" ;;
    esac

    if command -v "$bin_name" &>/dev/null; then
      ok "$bin_name already installed"
    else
      info "Installing $tool..."
      cargo install "$tool"
      ok "$tool installed"
    fi
  done
}

install_lazygit() {
  if command -v lazygit &>/dev/null; then
    ok "lazygit already installed"
    return
  fi

  info "Installing lazygit..."
  local version
  version=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | sed -n 's/.*"tag_name": "v\([^"]*\)".*/\1/p')

  local arch
  arch=$(uname -m)
  case "$arch" in
    x86_64) arch="x86_64" ;;
    aarch64|arm64) arch="arm64" ;;
  esac

  local os
  os=$(uname -s)

  local tmp
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${version}_${os}_${arch}.tar.gz" -o "$tmp/lazygit.tar.gz"
  tar -xf "$tmp/lazygit.tar.gz" -C "$tmp" lazygit
  mv "$tmp/lazygit" "$HOME/.cargo/bin/lazygit"
  chmod +x "$HOME/.cargo/bin/lazygit"
  rm -rf "$tmp"
  ok "lazygit installed"
}

install_editor_lsps() {
  # Language servers for Helix (and nvim). rust-analyzer comes with rustup and
  # haskell-language-server is managed separately (ghcup/nix); here we just
  # cover the TypeScript server, which has no other install path in this repo.
  if command -v typescript-language-server &>/dev/null; then
    ok "typescript-language-server already installed"
  elif command -v npm &>/dev/null; then
    info "Installing typescript-language-server..."
    npm install -g typescript typescript-language-server
    ok "typescript-language-server installed"
  else
    warn "npm not found — skipping typescript-language-server (install Node, then: npm i -g typescript typescript-language-server)"
  fi
}

install_kotlin_lsp() {
  # JetBrains' official Kotlin language server. Not installed via Mason: it
  # ships on IntelliJ EAP builds that expire after ~30 days and Mason's
  # registry lags behind, so the Mason package is usually already expired.
  # Bump KOTLIN_LSP_VERSION when the server starts printing "This build of
  # intellij-server has expired" (releases: github.com/Kotlin/kotlin-lsp).
  local version="${KOTLIN_LSP_VERSION:-263.4421.0}"
  local base="$HOME/.local/share/kotlin-lsp"
  local dest="$base/$version"

  if [ -x "$dest/kotlin-server-$version/bin/intellij-server" ]; then
    ok "kotlin-lsp $version already installed"
  else
    info "Installing kotlin-lsp $version..."
    local arch suffix
    arch=$(uname -m)
    case "$arch" in
      aarch64|arm64) suffix="-aarch64" ;;
      *) suffix="" ;;
    esac
    local file="kotlin-server-${version}${suffix}.tar.gz"
    local url="https://download.jetbrains.com/language-server/kotlin-server/${version}/${file}"
    local tmp
    tmp="$(mktemp -d)"
    curl -fsSL "$url" -o "$tmp/$file"
    curl -fsSL "$url.sha256" | awk -v f="$tmp/$file" '{print $1"  "f}' | sha256sum -c - >/dev/null
    mkdir -p "$dest"
    tar -xzf "$tmp/$file" -C "$dest"
    chmod +x "$dest/kotlin-server-$version/bin/intellij-server"
    rm -rf "$tmp"
    ok "kotlin-lsp $version installed"
  fi

  mkdir -p "$HOME/.local/bin"
  ln -sfn "$dest/kotlin-server-$version" "$base/current"
  ln -sfn "$base/current/bin/intellij-server" "$HOME/.local/bin/kotlin-lsp"
}

install_nerd_font() {
  local font_dir
  if [ "$DISTRO" = "macos" ]; then
    font_dir="$HOME/Library/Fonts"
  else
    font_dir="$HOME/.local/share/fonts"
  fi

  # Check if already installed
  if [ "$DISTRO" = "macos" ]; then
    if ls "$font_dir"/JetBrainsMono*.ttf &>/dev/null; then
      ok "JetBrainsMono Nerd Font already installed"
      return
    fi
  else
    if fc-list | grep -qi "JetBrainsMono Nerd Font"; then
      ok "JetBrainsMono Nerd Font already installed"
      return
    fi
  fi

  info "Installing JetBrainsMono Nerd Font..."
  mkdir -p "$font_dir"
  local tmp
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" -o "$tmp/jbm.tar.xz"
  tar -xf "$tmp/jbm.tar.xz" -C "$font_dir"
  rm -rf "$tmp"
  [ "$DISTRO" != "macos" ] && fc-cache -fv
  ok "JetBrainsMono Nerd Font installed"
}

install_iosevka() {
  # Primary coding font for wezterm/nvim (terminal-optimized cut, sans-serif).
  # For the slab-serif variant use PkgTTF-IosevkaTermSlab instead.
  local font_dir
  if [ "$DISTRO" = "macos" ]; then
    font_dir="$HOME/Library/Fonts"
  else
    font_dir="$HOME/.local/share/fonts/iosevka"
  fi

  if [ "$DISTRO" = "macos" ]; then
    if ls "$font_dir"/IosevkaTerm-*.ttf &>/dev/null; then
      ok "Iosevka Term already installed"
      return
    fi
  else
    if fc-list | grep -qi "Iosevka Term"; then
      ok "Iosevka Term already installed"
      return
    fi
  fi

  info "Installing Iosevka Term..."
  local version
  version=$(curl -s "https://api.github.com/repos/be5invis/Iosevka/releases/latest" | sed -n 's/.*"tag_name": "v\([^"]*\)".*/\1/p')
  mkdir -p "$font_dir"
  local tmp
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/be5invis/Iosevka/releases/download/v${version}/PkgTTF-IosevkaTerm-${version}.zip" -o "$tmp/iosevka.zip"
  unzip -o -q "$tmp/iosevka.zip" -d "$font_dir"
  rm -rf "$tmp"
  [ "$DISTRO" != "macos" ] && fc-cache -f "$font_dir" >/dev/null
  ok "Iosevka Term installed"
}

# ---------- Stow configs ----------
stow_configs() {
  info "Linking config files with stow..."
  cd "$DOTFILES_DIR"

  # These packages use ~/.config and stow normally on all platforms
  local packages=(wezterm bash fish starship nvim helix bat git lazygit fontconfig)
  for pkg in "${packages[@]}"; do
    if [ -d "$pkg" ]; then
      stow --adopt "$pkg" 2>/dev/null || true
      git checkout -- "$pkg" 2>/dev/null || true
      stow -R "$pkg"
      ok "Stowed $pkg"
    fi
  done

  # VS Code needs special handling — different paths on macOS vs Linux
  if [ -d "vscode" ]; then
    if [ "$DISTRO" = "macos" ]; then
      local vscode_dir="$HOME/Library/Application Support/Code/User"
      mkdir -p "$vscode_dir"
      ln -sf "$DOTFILES_DIR/vscode/.config/Code/User/settings.json" "$vscode_dir/settings.json"
      # Theme extension
      mkdir -p "$HOME/.vscode/extensions"
      cp -r "$DOTFILES_DIR/vscode/.vscode/extensions/custom.claude-theme-1.0.0" "$HOME/.vscode/extensions/"
    else
      stow --adopt vscode 2>/dev/null || true
      git checkout -- vscode 2>/dev/null || true
      stow -R vscode
    fi
    ok "Stowed vscode"
  fi
}

# ---------- Set default shell ----------
set_default_shell() {
  local bash_path
  bash_path="$(which bash)"

  if [ "$SHELL" = "$bash_path" ]; then
    ok "Bash is already the default shell"
    return
  fi

  if ! grep -qx "$bash_path" /etc/shells; then
    info "Adding bash to /etc/shells..."
    echo "$bash_path" | sudo tee -a /etc/shells
  fi

  info "Setting bash as default shell..."
  chsh -s "$bash_path"
  ok "Default shell set to bash (restart your session to take effect)"
}

# ---------- Main ----------
main() {
  info "Dotfiles installer"
  echo "  Dotfiles dir: $DOTFILES_DIR"
  echo "  OS: $DISTRO"
  echo ""

  if [ "$SKIP_PACKAGES" = false ]; then
    install_packages
    install_rust_tools
    install_lazygit
    install_nerd_font
    install_iosevka
    install_editor_lsps
    install_kotlin_lsp
  else
    warn "Skipping package installation (--no-packages)"
    if ! command -v stow &>/dev/null; then
      error "GNU Stow is required. Install it and re-run."
      exit 1
    fi
  fi

  stow_configs
  set_default_shell

  echo ""
  ok "All done! Open a new terminal to see the changes."
  info "If using wezterm, it will auto-reload."
  info "For neovim, run :Lazy sync on first launch."
}

main "$@"
