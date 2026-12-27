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

詳細な手順、仕事用 Mac の追加設定、日々の同期コマンドなどは [SETUP.md](./SETUP.md) を参照してください。
