# dotfiles

`mise bootstrap` で管理している macOS 向けの dotfiles リポジトリです。

## クイックスタート

Xcode Command Line Tools、[Homebrew](https://brew.sh/)、[mise](https://mise.jdx.dev/installing-mise.html) をインストールした状態で以下を実行します（初回手順の詳細は [SETUP.md](./SETUP.md) を参照）。

```sh
brew install ghq
mkdir -p ~/projects
GHQ_ROOT=~/projects ghq get https://github.com/FromAtom/dotfiles.git
cd ~/projects/github.com/FromAtom/dotfiles

# 個人用 Mac
./setup.sh personal

# 仕事用 Mac
./setup.sh work
```

詳細な初回手順、仕事用 Mac の追加設定、設定ファイルの配置ルールは [SETUP.md](./SETUP.md) を参照してください。

## 日々の同期と確認コマンド

```sh
# 最新の dotfiles を取り込んで反映
git pull && mise bootstrap

# 変更内容の事前確認（ドライラン）
mise bootstrap --dry-run

# bootstrap 全体の状態確認
mise bootstrap status

# 未インストールパッケージの確認
mise bootstrap packages status --missing

# macOS defaults の差分確認
mise bootstrap macos defaults status

# dotfiles シンボリックリンクの状態確認
mise dot status
```

## ツール・パッケージのアップデート

```sh
# mise 本体の更新
mise self-update

# [tools]（言語ランタイム・mise 管理ツール）の更新
mise upgrade

# [bootstrap.packages]（Homebrew Formula / Cask）の更新
mise bootstrap packages upgrade

# 事前確認（ドライラン）
mise upgrade --dry-run
mise bootstrap packages upgrade --dry-run
```
