# セットアップ手順

このリポジトリの dotfiles は `mise bootstrap` を中心に管理しています。

## 1. 新規 Mac の初回セットアップ

1. Xcode Command Line Tools をインストールします（初期状態の macOS には動作する `git` が入っていないため）。

```sh
xcode-select --install
```

2. [Homebrew](https://brew.sh/) をインストールし、インストール後の案内に従って `brew` に `PATH` を通します。

3. [mise](https://mise.jdx.dev/installing-mise.html) を公式手順に従ってインストールし、`~/.local/bin` に `PATH` が通っている状態にします。

4. `ghq` をインストールし、このリポジトリを HTTPS で clone します。まだ `git/config` の `[ghq] root = ~/projects` がリンクされておらず SSH 鍵も未設定のため、`GHQ_ROOT=~/projects` を明示して HTTPS で取得します。

```sh
brew install ghq
mkdir -p ~/projects
GHQ_ROOT=~/projects ghq get https://github.com/FromAtom/dotfiles.git
cd ~/projects/github.com/FromAtom/dotfiles
```

5. 用途に合わせてセットアップスクリプトを実行します。

```sh
# 個人用 Mac
./setup.sh personal

# 仕事用 Mac
./setup.sh work
```

6. SSH 鍵や 1Password の設定完了後、必要に応じてリモート URL を SSH に切り替えます。

```sh
git remote set-url origin git@github.com:FromAtom/dotfiles.git
```

## 2. 仕事用 Mac の追加セットアップ

`./setup.sh work` の完了後、仕事用の設定を追加します。

1. 仕事用の SSH 鍵を準備し、`./setup.sh work` が空で作成（`chmod 600`）した `~/.ssh/config.d/work.conf` に接続設定を記入します。
2. 仕事用の非公開リポジトリを clone し、その中の手順に従います。

## 3. 設定ファイルの役割と配置

公開設定とマシン固有・仕事用のローカル設定を分離するため、各ツールの設定ファイルは以下の役割で配置します。

| 対象 | ファイル | 用途 |
| --- | --- | --- |
| SSH | `~/.ssh/config` | ローカルのエントリーポイント。`~/.ssh/config.d/*.conf` と公開リポジトリの `ssh/config` を `Include` する |
| SSH | `~/.ssh/config.d/<profile>.conf` | プロファイル別（`personal` / `work`）のローカル接続設定（`chmod 600`） |
| SSH | `ssh/config`（公開リポジトリ） | 個人・仕事共通の SSH 設定 |
| Git | `~/.config/git/config` | ローカルのエントリーポイント。`config.common` と `config.local` を `[include]` する |
| Git | `~/.config/git/config.common` | 公開リポジトリの `git/config` へのシンボリックリンク（共通設定） |
| Git | `~/.config/git/config.local` | マシン固有・仕事用の Git 設定（非 Git 管理） |
| mise | `~/.config/mise/config.toml` | マシン固有のローカル設定（非 Git 管理） |
| mise | `~/.config/mise/conf.d/00-common.toml` | 公開リポジトリの `mise/common.toml` へのシンボリックリンク（共通設定） |
| mise | `~/.config/mise/conf.d/10-personal.toml` | `personal` プロファイル時のみ作成。公開リポジトリの `mise/personal.toml` へのシンボリックリンク |
| mise | `~/.config/mise/conf.d/*.toml` | 追加のローカル・仕事用設定ファイル |
| Zsh | `~/.zshrc` | 公開リポジトリの `.zshrc` へのシンボリックリンク（共通設定） |
| Zsh | `~/.zshrc.local` | マシン固有・仕事用のシェル設定（非 Git 管理） |

## 4. 日々の同期と確認コマンド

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
