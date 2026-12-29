#!/usr/bin/env bash
# 使い方: ./setup.sh personal|work
set -euo pipefail

profile="${1:-}"
if [ "$profile" != "personal" ] && [ "$profile" != "work" ]; then
  echo "usage: $0 personal|work" >&2
  exit 1
fi

THIS_DIR="$(cd "$(dirname "$0")" && pwd)"

export PATH="$HOME/.local/bin:$PATH"
if ! command -v mise >/dev/null 2>&1; then
  echo "エラー: mise がインストールされていません。" >&2
  echo "以下からインストールしてから再実行してください:" >&2
  echo "  https://mise.jdx.dev/installing-mise.html" >&2
  exit 1
fi

# 1. mise: 公開設定は conf.d/00-common.toml へリンクし、~/.config/mise/config.toml はマシン固有のローカル設定とする
mkdir -p "$HOME/.config/mise/conf.d"
if [ -L "$HOME/.config/mise/config.toml" ]; then
  rm "$HOME/.config/mise/config.toml"
fi
if [ ! -e "$HOME/.config/mise/config.toml" ]; then
  cp "${THIS_DIR}/templates/mise-config.toml" "$HOME/.config/mise/config.toml"
fi
ln -snf "${THIS_DIR}/mise/common.toml" "$HOME/.config/mise/conf.d/00-common.toml"
mise trust "$HOME/.config/mise/config.toml"
mise trust "$HOME/.config/mise/conf.d/00-common.toml"
if [ "$profile" = "personal" ]; then
  ln -snf "${THIS_DIR}/mise/personal.toml" "$HOME/.config/mise/conf.d/10-personal.toml"
  mise trust "$HOME/.config/mise/conf.d/10-personal.toml"
else
  rm -f "$HOME/.config/mise/conf.d/10-personal.toml"
fi

# 2. SSH: ディレクトリのパーミッション設定
mkdir -p "$HOME/.ssh/config.d"
chmod 700 "$HOME/.ssh" "$HOME/.ssh/config.d"

# 既存の通常ファイル ~/.zshrc（Homebrew / mise 導入時に作られたもの等）があれば退避する
if [ -f "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
  backup="$HOME/.zshrc.bak.$(date +%Y%m%d%H%M%S)"
  mv "$HOME/.zshrc" "$backup"
  echo "既存の ~/.zshrc を ${backup} に退避しました。"
fi

# 既存の通常ディレクトリ ~/.config/karabiner があれば退避する
if [ -d "$HOME/.config/karabiner" ] && [ ! -L "$HOME/.config/karabiner" ]; then
  backup="$HOME/.config/karabiner.bak.$(date +%Y%m%d%H%M%S)"
  mv "$HOME/.config/karabiner" "$backup"
  echo "既存の ~/.config/karabiner を ${backup} に退避しました。"
fi

# 既存の通常ファイル ~/.config/herdr-app/{settings.json,keys.json} があれば退避する
for herdr_cfg in "$HOME/.config/herdr-app/settings.json" "$HOME/.config/herdr-app/keys.json"; do
  if [ -f "$herdr_cfg" ] && [ ! -L "$herdr_cfg" ]; then
    backup="${herdr_cfg}.bak.$(date +%Y%m%d%H%M%S)"
    mv "$herdr_cfg" "$backup"
    echo "既存の ${herdr_cfg} を ${backup} に退避しました。"
  fi
done

# 3. mise bootstrap 実行
# packages（karabiner-elements 等）導入前に dotfiles のリンクを張っておき、設定ディレクトリ競合を防ぐ
mise bootstrap --only dotfiles
mise bootstrap

if [ ! -f "$HOME/.safe-chain/scripts/init-posix.sh" ]; then
  echo ""
  echo "[safe-chain] 初期化スクリプトが未作成です。初回のみ \`safe-chain setup\` を実行してください。"
fi

if [ "$profile" = "work" ]; then
  cat <<'EOF'

============================================================
仕事用 Mac の追加セットアップ手順（詳細は SETUP.md を参照）
============================================================
1. 仕事用の SSH 鍵を準備し、~/.ssh/config.d/work.conf に接続設定を記入する
2. 仕事用の非公開リポジトリを clone し、その中の手順に従う
============================================================
EOF
fi
