# dotfiles

MacBook Pro では Homebrew でアプリと CLI を導入し、mise で開発ツールのバージョンを選び、chezmoi で設定を配布する。Ghostty で新しいタブを開くと fish と Tide が起動する。ログインシェルは zsh のまま。

| ホスト名 | 環境 | セットアップ |
|---|---|---|
| `NorikinoMacBook-Pro` | Apple Silicon Mac | [Homebrew・mise・chezmoi](#macbook-pro) |
| `Mac-mini` | Apple Silicon Mac | [Nix Flakes・Home Manager](#nix) |
| `gansan` | x86_64 Linux GPU サーバー | [Nix Flakes・Home Manager](#nix) |

[bootstrap.sh](bootstrap.sh) はホスト名で処理を切り替える。**MacBook Pro で別のホスト名を渡すと Nix のインストールに進む**ため、最初に `hostname -s` で対象を確認する。

## MacBook Pro

### 初回セットアップ

Git と `/opt/homebrew/bin/brew` を用意する。すでに `~/dotfiles` がある場合はクローンを省き、`git branch --show-current` で `chezmoi` ブランチにいることを確認する。

```sh
git clone --branch chezmoi https://github.com/morixxfoxdata/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

スクリプトは [Brewfile](Brewfile) の不足分を `brew bundle --no-upgrade` で導入し、`chezmoi --source ~/dotfiles apply` を実行する。[.chezmoiroot](.chezmoiroot) により [home/](home/) が配布元になる。既存の設定がある場合は先に退避し、chezmoi が導入済みなら `chezmoi --source ~/dotfiles diff` で差分を確認する。

```sh
bash bootstrap.sh NorikinoMacBook-Pro
cd ~
/opt/homebrew/bin/mise install
```

普段の `chezmoi` コマンドでも同じリポジトリを使うには、`~/.config/chezmoi/chezmoi.toml` のトップレベルに以下を設定する。既存の設定が別にある場合は、各コマンドに `--source ~/dotfiles` を付けてもよい。

```toml
sourceDir = "~/dotfiles"
```

新しいターミナルを開き、`chezmoi source-path` が `~/dotfiles/home` を指すことを確認する。Rust を使う場合は `rustup show` を確認し、既定のツールチェーンが未設定なら `rustup default stable` を実行する。

### Git の署名と認証

[home/dot_gitconfig](home/dot_gitconfig) は GitHub の HTTPS URL を SSH に書き換え、コミットとタグに SSH 署名を付ける。初回コミット前に `~/.config/git/local.inc` を作成し、自分の名前、メールアドレス、署名用の公開鍵のパスを設定する。GitHub には認証用と署名用の公開鍵を登録する。

```gitconfig
[user]
    name = Your Name
    email = you@example.com
    signingKey = ~/.ssh/id_ed25519.pub
```

仕事用のリポジトリでは、必要に応じて次の指定を同じ `local.inc` に追記する。`work.inc` には仕事用の `[user]` を記述し、`~/work/` は実際の配置先に合わせる。

```gitconfig
[includeIf "gitdir:~/work/"]
    path = ~/.config/git/work.inc
```

`local.inc`、`work.inc`、`~/.config/gh/hosts.yml` は [chezmoi の管理対象外](home/.chezmoiignore)。個人用と仕事用の各リポジトリで `git config --show-origin --get user.email` を実行すると、どのファイルが使われたか確認できる。GitHub CLI の認証には `gh auth login` を使う。

### 設定の変更と確認

```sh
cd ~/dotfiles
chezmoi source-path ~/.config/fish/config.fish
# 表示された配布元のファイルを編集する
chezmoi diff
chezmoi apply
chezmoi verify
brew bundle check --no-upgrade
mise current
```

| 変更したいもの | 編集先 | 反映方法 |
|---|---|---|
| アプリ、CLI、フォント | [Brewfile](Brewfile) | `brew bundle --no-upgrade` |
| Node.js 24、Temurin 25、Terraform 1.15.8 | [mise/config.toml](home/dot_config/mise/config.toml) | `chezmoi apply` 後に `mise install` |
| fish の略語とキー操作 | [config.fish](home/dot_config/fish/config.fish) | `chezmoi apply` 後に `exec fish` |
| Tide の色と右プロンプト | [tide.fish](home/dot_config/fish/conf.d/tide.fish) | `chezmoi apply` 後に新しい fish を開く |
| Fisher のプラグイン | [fish_plugins](home/dot_config/fish/fish_plugins) | 変更後の `chezmoi apply` で [Fisher を更新](home/run_onchange_after_install-fisher-plugins.sh.tmpl) |
| zsh の PATH とプラグイン | [.zshenv](home/dot_zshenv)・[.zprofile](home/dot_zprofile)・[.zshrc](home/dot_zshrc)・[.zlogin](home/dot_zlogin) | `chezmoi apply` 後に新しい zsh を開く |

開発ツールはプロジェクトごとの mise 設定を優先する。AWS CLI は通常 Homebrew 版を使う。Homebrew の依存関係として入る Node.js と、開発に使う mise 版は共存する。バージョンの確認には各プロジェクトで `mise current` と `node --version` を使う。

### ターミナルとエディタ

- [Ghostty](home/dot_config/ghostty/config) は Solarized Dark - Vivid と PlemolJP Console NF を使用。fish の右プロンプトには Google Cloud のプロジェクト ID を表示しない。Tide の形は `tide configure` で選ぶ。
- fish では Space または Enter で略語を展開する。`gs` は `git status --short --branch`、`gcm` はコミットメッセージ入力、`v` は Neovim、`r` は fish の再起動。全件は `abbr --show` で確認できる。
- zsh のプロンプトは [Starship](home/dot_config/starship.toml)。fish と zsh のどちらでも Ctrl+R で fzf の履歴検索を開ける。対話シェルでは mise を有効化し、非対話シェルでは mise の shims を使う。
- [Neovim](home/dot_config/nvim/) は LazyVim を使用。プラグイン設定は [lua/plugins/](home/dot_config/nvim/lua/plugins/) に置く。LaTeX のプレビューには VimTeX と Skim を使う。
- [AeroSpace](home/dot_config/aerospace/aerospace.toml) は Option + H/J/K/L でフォーカス移動、Shift を加えるとウィンドウ移動。[Karabiner-Elements](home/dot_config/private_karabiner/private_karabiner.json) は左右の ⌘ の単押しで英数・かなを切り替える。
- [GitHub CLI](home/dot_config/private_gh/config.yml) の `gh co` は `gh pr checkout` の別名。[Rex](home/dot_config/rex/init.lua) と Karabiner-Elements のアプリ本体は別途導入する。
- [Claude Code の設定](home/dot_claude/) は、chezmoi が [home-manager/claude/](home-manager/claude/) へのリンクを作成する。この共有ディレクトリは MacBook Pro でも使用する。リンク先の変更はリポジトリに直接反映される。

## Nix

`Mac-mini` と `gansan` は引き続き Nix Flakes と Home Manager で管理する。[home-manager/dotfiles.nix](home-manager/dotfiles.nix) は対象のファイルやディレクトリを削除してリポジトリへのリンクに置き換える。**初回適用前に既存の設定を退避すること。**

初回は対象ホスト上で次を実行する。

```sh
git clone --branch chezmoi https://github.com/morixxfoxdata/dotfiles.git ~/dotfiles
cd ~/dotfiles
hostname -s
bash bootstrap.sh "$(hostname -s)"
```

リンク先の編集はそのまま Git の差分になる。パッケージやリンクの追加後は `switch` を使い、依存も更新するときだけ `update` を使う。

```sh
cd ~/dotfiles
nix run .#switch   # 現在の flake.lock で適用
nix run .#update   # 依存を更新して適用
```

- パッケージは [home.nix](home-manager/home.nix) の `home.packages`、設定のリンクは [dotfiles.nix](home-manager/dotfiles.nix) で管理する。macOS 固有のリンクは `isDarwin` の分岐に置く。
- ホストの追加時は [hosts/](hosts/) に定義を作り、[flake.nix](flake.nix) の `hosts` に `hostname -s` と一致するキーを登録する。
- [GitHub Actions](.github/workflows/check.yml) は `main` への push と `main` 宛てのプルリクエストで flake をチェックし、`gansan` の Home Manager 設定を評価する。
