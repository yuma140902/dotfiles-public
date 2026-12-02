# dotfiles

[![Neovim Benchmark](https://github.com/yuma140902/dotfiles-public/actions/workflows/benchmark.yml/badge.svg)](https://github.com/yuma140902/dotfiles-public/actions/workflows/benchmark.yml)
[![Dotfiles setup test](https://github.com/yuma140902/dotfiles-public/actions/workflows/tests.yml/badge.svg)](https://github.com/yuma140902/dotfiles-public/actions/workflows/tests.yml)

## Requirements

- Python3

## Install

まずリポジトリをクローンする。クローン先は `~/repos/dotfiles-public/` 推奨。

```sh
git clone https://github.com/yuma140902/dotfiles-public ~/repos/dotfiles-public/
cd ~/repos/dotfiles-public
```

`./dotfiles` スクリプトを使用してアプリケーションごとに設定ファイルのインストールができる。
例えば Neovim の設定ファイルをインストールするには 

```sh
./dotfiles install neovim
```

を実行する。`./dotfiles` は設定ファイルの設置のみを行い、アプリケーション自体のインストールは行わない。

インストール可能なモジュールの一覧は `./dotfiles list` で確認できる。

## Neovim プラグインの更新前レビュー

Git とログイン済みの Codex CLI を用意し、lazy.nvim でプラグインをアップデートする前に実行するとよい。

```sh
./dotfiles review-nvim-plugins
./dotfiles review-nvim-plugins oil.nvim nvim-treesitter
```

インストール済みの各プラグインについて、ローカルの `HEAD` を `lazy-lock.json` のブランチに対応する `origin` の最新コミットと比較する。
差分はプラグイン単位で Codex に送信され、レビュー結果が表示される。レビュー結果は clean, incomplete, suspicious の 3 通りである。
差分が大きすぎる場合等は手動レビューが必要という扱いになる。

## Mise

Mise を使ってツール類のインストールができる。まず

```sh
./dotfiles install mise
```

で mise の設定ファイルを設置する。そして、何らかの方法で mise 自体をインストールし、`mise i` で設定ファイルをもとにツール達をインストールする。

## zsh

### neovim でコマンドラインを編集

`Ctrl-K`, `Ctrl-L` でコマンドラインの内容を neovim で編集できる。これは ZLE 自体が持っている機能で、普通はキーバインドが設定されていない。

### 自然言語からワンライナーを生成

ログイン済みの Codex CLI を用意する。zsh のコマンドラインに自然言語でやりたいことを入力し、Enter を押さずに `Ctrl-K`, `Ctrl-J` を押す。
生成されたコマンドが入力欄に入るので、内容を確認・編集してから Enter で実行する。

## 追加の設定

このリポジトリが提供している設定を微調整したり設定を追加したりしたい場合があると思うので、そのための方法を用意してある。

### git の email, name 等の設定

`~/.gitconfig.private` に以下のような内容を書く。このファイルは .gitconfig から読み込まれるように設定されている。

例:

```gitconfig
[user]
    name = "hogehoge"
    email = "hogehoge@example.com"
[credential]
    helper = manager
[credential "helperselector"]
    selected = manager
[ghq]
    root = "/data/ghq"
    user = "hogehoge"
```

### zsh

`$HOME/.include.zsh` を使用する。このスクリプトは .zshrc から source される。

### mise

`~/.config/mise/config.local.toml` を使用する。このファイルは mise 自体の機能によって読み込まれる。

### wezterm

`~/.wezterm.local.lua` を使用する。以下のように関数の形で実装する。`wezterm`, `wezterm.config_builder()`, `extra` が引数として渡される。`extra` の内容はコードを参照．

例:

```lua
return function(wezterm, config, extra)
    config.window_background_opacity = 0.9
end
```

## ベンチマーク

GitHub Actions で Neovim のベンチマークを行っている。
ベンチマーク結果は <https://dotfiles-benchmark-data.yuma140902-cloudflare.workers.dev/neovim/> で見ることができる。

## 注意事項

### zsh-abbr

zsh-abbr コマンドを使って `~/.config/zsh-abbr/user-abbreviations` を編集すると、シンボリックリンクが切れて新しいファイルが作られてしまう。
