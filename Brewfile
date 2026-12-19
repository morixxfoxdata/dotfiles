# Brewfile: この Mac に入れるツールの一覧
#
# 使い方 (このディレクトリで実行):
#   brew bundle --no-upgrade   未導入のものだけ入れる
#   brew bundle                未導入のものを入れ、導入済みのものは更新する
#   brew bundle check          すべて入っているか確認する
#   brew bundle cleanup        ここに無いのに入っているものを一覧する

# ---------------------------------------------------------------
# 公式以外の配布元
# ---------------------------------------------------------------
tap "anthropics/tap"
tap "arto-app/tap"
tap "hashicorp/tap"
tap "morixxfoxdata/tap"
tap "nikitabobko/tap"

# ---------------------------------------------------------------
# Nix (home-manager/home.nix) から移す CLI
# ---------------------------------------------------------------

# Git
brew "git"
brew "gh"
brew "lazygit"
brew "hunk"

# シェル
brew "starship"
brew "zoxide"
brew "fzf"
brew "direnv"
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
# zeno.zsh は Homebrew に無い。.zshrc が読む場所へ git clone で入れる:
#   git clone https://github.com/yuki-yano/zeno.zsh.git ~/.local/share/zeno
brew "deno" # zeno.zsh の実行に必要

# エディタ・ターミナル
brew "neovim"
brew "herdr"
brew "yazi"

# 検索・表示
brew "ripgrep"
brew "eza"
brew "tree"
brew "btop"
brew "nvtop"
brew "poppler" # pdftotext など (Nix では poppler-utils)

# 言語・ランタイム
brew "mise"
brew "uv"
brew "node" # Nix は 24 系、Homebrew は最新系が入る
brew "typescript-language-server"
# rustup は keg-only。PATH に "$(brew --prefix rustup)/bin" を足す必要がある
brew "rustup"

# クラウド
cask "gcloud-cli" # Nix では google-cloud-sdk

# Markdown ビューア
cask "arto-app/tap/arto"

# ---------------------------------------------------------------
# すでに Homebrew で入れているもの
# ---------------------------------------------------------------

# CLI
brew "awscli"
brew "bash"
brew "chezmoi"
brew "cocoapods"
brew "dcraw"
brew "ddrescue"
brew "exiftool"
brew "ffmpeg"
brew "ffmpeg@6"
brew "fish"
brew "fresh-editor"
brew "gcc"
brew "handbrake"
brew "hashicorp/tap/terraform"
brew "libomp"
brew "morixxfoxdata/tap/disk-analyzer"
brew "openjdk"
brew "postgresql@14"
brew "vim"
brew "watchman"
brew "xcodegen"
brew "zellij"

# GUI アプリ・フォント
cask "anthropics/tap/ant"
cask "aquaskk"
cask "font-ipaexfont"
cask "font-plemol-jp-nf"
cask "ghostty"
cask "logi-options+"
cask "nikitabobko/tap/aerospace"
cask "skim"
