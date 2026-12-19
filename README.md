# dotfiles

Apple Silicon の **MacBook Pro 1台**を対象にした開発環境。Ghostty では fish と Tide を使い、ログインシェルは zsh のままにする。

| 管理するもの | ツール | 設定の置き場所 |
|---|---|---|
| アプリ、CLI、フォント | Homebrew | [Brewfile](Brewfile) |
| Node.js、Java、Terraform の既定バージョン | mise | [home/dot_config/mise/config.toml](home/dot_config/mise/config.toml) |
| シェル、エディタ、アプリの設定 | chezmoi | [.chezmoiroot](.chezmoiroot) が指定する [home/](home/) |
| Git の個人・仕事用設定、認証情報 | Mac 内で管理 | [Git の署名と認証](#git-の署名と認証) |

## 初回セットアップ

Apple Silicon Mac で Git と Homebrew（`/opt/homebrew`）を用意する。`git --version` と `brew --version` が実行できることを確認し、既存の設定を退避する。Mac の名前は自由に設定できる。

初回は次のコマンドで既定の `main` ブランチを取得する。すでに `~/dotfiles` がある場合はクローンを省き、そのディレクトリで `git branch --show-current` が `main` を返すことを確認する。

```sh
git clone https://github.com/morixxfoxdata/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

`~/dotfiles` で次の3コマンドを順に実行する。Homebrew が chezmoi と mise を含む不足分を導入する。設定の上書きが気になる場合は、1行目の後に `chezmoi --source ~/dotfiles diff` で差分を確認する。

```sh
brew bundle --no-upgrade
chezmoi --source ~/dotfiles apply
mise install
```

普段の `chezmoi` コマンドでも同じリポジトリを使うには、`~/.config/chezmoi/chezmoi.toml` のトップレベルに以下を設定する。既存の設定が別にある場合は、各コマンドに `--source ~/dotfiles` を付けてもよい。

```toml
sourceDir = "~/dotfiles"
```

新しいターミナルを開き、`chezmoi source-path` が `~/dotfiles/home` を指すことを確認する。Rust を使う場合は `rustup show` を確認し、既定のツールチェーンが未設定なら `rustup default stable` を実行する。

## Git の署名と認証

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

`local.inc`、`work.inc`、`~/.config/gh/hosts.yml` は [chezmoi の配布対象](home/.chezmoiignore) から除外する。対応する配布元のパスも [.gitignore](.gitignore) で除外している。個人用と仕事用の各リポジトリで `git config --show-origin --get user.email` を実行すると、どのファイルが使われたか確認できる。GitHub CLI の認証には `gh auth login` を使う。

## 設定の変更と確認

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
| Neovim | [init.lua](home/dot_config/nvim/init.lua)・[プラグイン](home/dot_config/nvim/lua/personal/plugins.lua)・[言語設定](home/dot_config/nvim/lua/personal/lsp.lua) | `chezmoi apply ~/.config/nvim` 後に Neovim を起動し直す |

開発ツールはプロジェクトごとの mise 設定を優先する。AWS CLI は通常 Homebrew 版を使う。Homebrew の依存関係として入る Node.js と、開発に使う mise 版は共存する。バージョンの確認には各プロジェクトで `mise current` と `node --version` を使う。

### CI と同じチェックを手元で実行する

[GitHub Actions](.github/workflows/check.yml) は `chezmoi`・`main` への push と `main` 向けのプルリクエストで macOS 上の検証を行う。

- `bash tests/check.sh` は、2つのホスト名で設定をそれぞれ一時ディレクトリに適用し、`chezmoi verify` と配布内容の比較を行う。ダミーファイルで Git・GitHub CLI・Claude Code のローカル設定や認証情報が除外されることも確認する。シェルと Lua の構文、Neovim のプラグイン一覧とロックファイルの対応も検査する。外部プラグインはインストールしない。
- `gitleaks dir --redact home` で配布元に秘密情報が含まれていないか検査する。手元でこの検査を行う場合は `brew install gitleaks` で導入できる。

## ターミナルとエディタ

- [Ghostty](home/dot_config/ghostty/config) は Solarized Dark - Vivid と PlemolJP Console NF を使用。fish の右プロンプトには Google Cloud のプロジェクト ID を表示しない。Tide の形は `tide configure` で選ぶ。
- fish では Space または Enter で略語を展開する。`gs` は `git status --short --branch`、`gcm` はコミットメッセージ入力、`v` は Neovim、`r` は fish の再起動。全件は `abbr --show` で確認できる。
- zsh のプロンプトは [Starship](home/dot_config/starship.toml)。fish と zsh のどちらでも Ctrl+R で fzf の履歴検索を開ける。対話シェルでは mise を有効化し、非対話シェルでは mise の shims を使う。
- [AeroSpace](home/dot_config/aerospace/aerospace.toml) は Option + H/J/K/L でフォーカス移動、Shift を加えるとウィンドウ移動。[Karabiner-Elements](home/dot_config/private_karabiner/private_karabiner.json) は左右の ⌘ の単押しで英数・かなを切り替える。
- [GitHub CLI](home/dot_config/private_gh/config.yml) の `gh co` は `gh pr checkout` の別名。[Rex](home/dot_config/rex/init.lua) と Karabiner-Elements のアプリ本体は別途導入する。

## Neovim

プロジェクトのディレクトリで `nvim`（fish では `v`）を起動する。`;f` でファイルを探し、`;r` で全文検索、`sf` で Oil を開く。`:NvimKeys` で [日本語のキー早見表](home/dot_config/nvim/KEYS.md) を別タブに開ける。`:q` で元の画面に戻る。

**Git のファイル履歴は `Space dh`。** `Space gh` と `Space gs` はステージ内容を変更する。

[takuya さんの公開設定](https://github.com/craftzdog/dotfiles/tree/0b1dd406ac45abe255adc0624133387b2a608880/dot_config/nvim) から、配色（Solarized Osaka Vivid）、キー操作、検索、Git 表示などを読み込む。Neovim 0.12 以降の `vim.pack` で管理し、[プラグインのリビジョン](home/dot_config/nvim/nvim-pack-lock.json) を固定している。Copilot は導入しない。

- **初回起動**　GitHub からプラグインを取得する。必要に応じてインストールを承認し、Mason と Tree-sitter の処理が終わるまで待つ。事前に `mise install` で Node.js を用意する。言語ツールの状況は `:Mason` で確認できる。
- **Python・JSON**　Pyright で型を検査する。JSON には jsonls と SchemaStore を使う。
- **LaTeX**　VimTeX、texlab、Skim を使う。TeX 環境と `latexmk` は別途用意する。`Space ll` でコンパイルを開始・停止し、`Space lv` で PDF を表示する。
- **更新**　`:lua vim.pack.update()` で差分を確認し、更新する場合は `:w` で確定する。動作確認後、`chezmoi re-add ~/.config/nvim/nvim-pack-lock.json` で配布元にも反映し、Git の差分を確認する。上流の設定自体を更新する際は [plugins.lua](home/dot_config/nvim/lua/personal/plugins.lua) の固定コミットも見直す。

## Claude Code

[home/dot_claude/](home/dot_claude/) から `~/.claude/` に設定を直接配布する。`settings.json`、ステータスライン、フック、ルールと、4つのスキル（`control-cli`、`control-ui`、`deslop`、`research-slide-ja`）が対象。スクリプトの配布元には実行権限を指定する `executable_` が付く。

設定を変更するときは配布元を編集し、差分を確認してから反映する。Claude Code が書き換えた設定を残す場合は、必要な変更を配布元にも反映しておく。

```sh
chezmoi source-path ~/.claude/settings.json
chezmoi diff ~/.claude
chezmoi apply ~/.claude
chezmoi verify ~/.claude
```

認証情報、`settings.local.json`、`skills/` 内の `synced/`、`codebase-memory/`、`rex/`、`.trash/` はローカルで管理する。旧構成から移行する場合、`~/.claude/skills` がシンボリックリンクなら、切り替える前にリンク先のローカルスキルを退避し、移行後に実ディレクトリへ戻す。

## 移行記録

MacBook Pro 1台向けの整理は全5ステップ完了。Mac mini と Linux サーバーを含む Nix・Home Manager 時代の設定は [`nix-final` タグ](https://github.com/morixxfoxdata/dotfiles/tree/nix-final) で参照できる。

1. 旧構成をタグに保存し、未コミットの変更とローカル設定をリポジトリ外に退避して復元を確認した。
2. [Claude Code](#claude-code) の設定を chezmoi の直接配布に移行した。
3. [初回セットアップ](#初回セットアップ) をホスト名に依存しない3コマンドにまとめた。
4. [macOS の CI](.github/workflows/check.yml) に [シェル構文と chezmoi の配布テスト](tests/check.sh)、秘密情報の検査を追加した。
5. 旧ホスト定義、Nix flake、Home Manager の設定を取り除き、[Brewfile](Brewfile) を用途別に整理した。
