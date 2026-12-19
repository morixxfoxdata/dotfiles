# Brewfile: この Mac に入れるツールの一覧
#
# このディレクトリで実行する
#   brew bundle --no-upgrade   未導入のものだけ入れる
#   brew bundle                未導入のものを入れ、導入済みのものは更新する
#   brew bundle check          すべて入っているか確認する
#   brew bundle cleanup        ここに無いのに入っているものを一覧する

# ---------------------------------------------------------------
# 公式以外の配布元
# ---------------------------------------------------------------
tap "anthropics/tap"
tap "morixxfoxdata/tap"
tap "nikitabobko/tap"

# ---------------------------------------------------------------
# CLI と開発ツール
# ---------------------------------------------------------------

# Git
brew "git"
brew "gh"
brew "lazygit"
brew "hunk"

# シェル・ターミナル
brew "bash"
brew "fish"
brew "starship"
brew "zoxide"
brew "fzf"
brew "direnv"
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "zellij"

# エディタ・ファイル管理
brew "chezmoi"
brew "fresh-editor"
brew "neovim"
brew "vim"
brew "yazi"

# 検索・表示
brew "fd"
brew "ripgrep"
brew "eza"
brew "tree"
brew "btop"
brew "nvtop"
brew "poppler" # pdftotext など

# 言語・ランタイム
brew "deno"
brew "mise"
brew "uv"
# 開発用の Node.js は mise で管理。下記の依存として Homebrew 版も入る
brew "typescript-language-server"
# rustup は keg-only。PATH に "$(brew --prefix rustup)/bin" を足す必要がある
brew "rustup"

# ビルド・開発支援
brew "cocoapods"
brew "gcc"
brew "libomp"
brew "watchman"
brew "xcodegen"

# クラウド・データベース
brew "awscli" # プロジェクトに mise の指定がある場合はそちらを優先
cask "gcloud-cli"
brew "postgresql@14"

# 画像・動画
brew "dcraw"
brew "exiftool"
brew "ffmpeg"
brew "ffmpeg@6"
brew "handbrake"

# ディスク管理
brew "ddrescue"
brew "morixxfoxdata/tap/disk-analyzer"

# ---------------------------------------------------------------
# GUI アプリ・フォント
# ---------------------------------------------------------------
cask "anthropics/tap/ant"
cask "aquaskk"
cask "font-ipaexfont"
cask "font-plemol-jp-nf"
cask "ghostty"
cask "logi-options+"
cask "nikitabobko/tap/aerospace"
cask "skim"
