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

# 2. Git: ~/.config/git/config をローカルのエントリーポイントとし、公開設定 (config.common) とローカル設定 (config.local) を include する
mkdir -p "$HOME/.config/git"
if [ -L "$HOME/.config/git/config" ]; then
  rm "$HOME/.config/git/config"
fi
if [ ! -e "$HOME/.config/git/config" ]; then
  cp "${THIS_DIR}/templates/git-config" "$HOME/.config/git/config"
elif ! grep -Fq "config.common" "$HOME/.config/git/config"; then
  echo "エラー: ~/.config/git/config がすでに存在し、config.common の include が含まれていません。" >&2
  echo "既存の設定を ~/.config/git/config.local に退避して ~/.config/git/config を削除するか、以下の [include] を追記してから再実行してください:" >&2
  echo "  [include]" >&2
  echo "      path = ~/.config/git/config.common" >&2
  echo "  [include]" >&2
  echo "      path = ~/.config/git/config.local" >&2
  exit 1
fi

# 3. SSH: ~/.ssh/config をローカルのエントリーポイントとし、~/.ssh/config.d/*.conf と公開設定を Include する
mkdir -p "$HOME/.ssh/config.d"
chmod 700 "$HOME/.ssh" "$HOME/.ssh/config.d"
if [ -L "$HOME/.ssh/config" ] && [ ! -e "$HOME/.ssh/config" ]; then
  rm "$HOME/.ssh/config"
fi
if [ ! -e "$HOME/.ssh/config" ]; then
  cp "${THIS_DIR}/templates/ssh-config" "$HOME/.ssh/config"
  chmod 600 "$HOME/.ssh/config"
elif ! grep -Fq "${THIS_DIR}/ssh/config" "$HOME/.ssh/config" && ! grep -Fq "~/projects/github.com/FromAtom/dotfiles/ssh/config" "$HOME/.ssh/config"; then
  echo "エラー: ~/.ssh/config がすでに存在し、${THIS_DIR}/ssh/config の Include が含まれていません。" >&2
  echo "既存の設定を ~/.ssh/config.d/${profile}.conf に退避して ~/.ssh/config を削除するか、以下の Include を追記してから再実行してください:" >&2
  echo "  Include ~/.ssh/config.d/*.conf" >&2
  echo "  Include \"${THIS_DIR}/ssh/config\"" >&2
  exit 1
fi
if [ ! -e "$HOME/.ssh/config.d/${profile}.conf" ]; then
  touch "$HOME/.ssh/config.d/${profile}.conf"
  chmod 600 "$HOME/.ssh/config.d/${profile}.conf"
fi

# 4. mise bootstrap 実行
mise bootstrap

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
