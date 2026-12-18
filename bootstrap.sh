#!/usr/bin/env bash
# 在一台新 Mac 上一键应用这份配置。
# 用法：  git clone <你的仓库> ~/nix-config && cd ~/nix-config && ./bootstrap.sh
set -euo pipefail

CONFIG_DIR="$(cd "$(dirname "$0")" && pwd)"
HOST="$(scutil --get LocalHostName)"
USER_NAME="$(id -un)"
case "$(uname -m)" in
  arm64) SYSTEM="aarch64-darwin" ;;
  *)     SYSTEM="x86_64-darwin" ;;
esac

echo "==> 主机名: $HOST   用户: $USER_NAME   架构: $SYSTEM"

# 1. Xcode 命令行工具（git 需要）
if ! xcode-select -p >/dev/null 2>&1; then
  echo "==> 安装 Xcode Command Line Tools，装完后重新运行本脚本"
  xcode-select --install
  exit 0
fi

# 2. Nix
if ! command -v nix >/dev/null 2>&1; then
  if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    # shellcheck disable=SC1091
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  else
    echo "==> 安装 Nix（官方安装器，多用户模式）"
    sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --daemon --yes
    # shellcheck disable=SC1091
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  fi
fi

# 3. Homebrew（只用来装图形界面 App，由 nix-darwin 声明式管理）
if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ] && [ ! -x /usr/local/bin/brew ]; then
  echo "==> 安装 Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# 4. 本机是否已登记在 hosts/default.nix
if ! grep -q "\"$HOST\"" "$CONFIG_DIR/hosts/default.nix"; then
  echo
  echo "!! 这台 Mac 还没登记。请把下面这行加进 hosts/default.nix 的大括号里，然后重新运行："
  echo
  echo "  \"$HOST\" = { system = \"$SYSTEM\"; user = \"$USER_NAME\"; };"
  echo
  exit 1
fi

# flake 只认 git 跟踪的文件
git -C "$CONFIG_DIR" add -A

# 5. 应用配置
if command -v darwin-rebuild >/dev/null 2>&1; then
  sudo darwin-rebuild switch --flake "$CONFIG_DIR#$HOST"
else
  echo "==> 首次运行 nix-darwin"
  sudo nix --extra-experimental-features "nix-command flakes" \
    run nix-darwin/nix-darwin-26.05#darwin-rebuild -- switch --flake "$CONFIG_DIR#$HOST"
fi

echo
echo "==> 完成。打开一个新的终端窗口即可生效。以后改完配置运行: rebuild"
