# fish の設定 (chezmoi 管理: ~/dotfiles/home/dot_config/fish/config.fish)
#
# PATH は -gP で直接 $PATH に足す。fish_add_path の既定 (universal 変数) だと
# fish_variables に書き込まれ、dotfiles の外に設定が残るため使わない。

# ---------------------------------------------------------------
# PATH・環境変数 (非対話シェルでも必要なもの)
# ---------------------------------------------------------------
/opt/homebrew/bin/brew shellenv fish | source
fish_add_path -gP ~/.cargo/bin                   # cargo install したもの
fish_add_path -gmP /opt/homebrew/opt/rustup/bin  # 親シェルから継承した場合も Homebrew 版を優先
fish_add_path -gP ~/.npm-global/bin              # npm -g (prefix は ~/.npmrc)
fish_add_path -gP ~/.local/bin                   # uv tool, Claude Code, Codex など

set -gx EDITOR nvim
set -gx CLAUDE_CODE_DISABLE_AGENT_VIEW 1

if not status is-interactive
    # 対話シェルの mise activate を通らないスクリプト用
    fish_add_path -gmP ~/.local/share/mise/shims
    return
end

# ---------------------------------------------------------------
# 対話シェルだけ
# ---------------------------------------------------------------
set -g fish_greeting  # 起動時のあいさつを出さない

zoxide init fish | source
mise activate fish | source
direnv hook fish | source
fzf --fish | source   # Ctrl+R 履歴検索 / Ctrl+T ファイル / Alt+C ディレクトリ

# ---------------------------------------------------------------
# 略語 (旧 zeno.zsh のスニペット)。スペースか Enter で展開される
# ---------------------------------------------------------------
# Git
abbr -a gs  git status --short --branch
abbr -a ga  git add
abbr -a gaa git add --all
abbr -a gc  git commit
abbr -a gcm --set-cursor "git commit -m '%'"
abbr -a gp  git push
abbr -a gl  git pull
abbr -a gd  git diff
abbr -a glo git log --oneline
abbr -a gsw git switch
abbr -a gco git checkout
abbr -a gb  git branch
abbr -a gst git stash
abbr -a gcl git clone

# エージェント
abbr -a c   claude
abbr -a cu  claude update
abbr -a cc  claude -c
abbr -a co  codex
abbr -a cou codex update

# 開発ツール
abbr -a lg  lazygit
abbr -a v   nvim
abbr -a y   yazi
abbr -a r   exec fish   # 設定の読み直し ($SHELL はログインシェルの zsh なので使わない)

# `git push` の後ろの -f だけ --force-with-lease にする (git clean -f などは展開しない)
function _abbr_git_push_force
    string match -qr '^git push\s' -- (commandline -b); or return 1
    echo -- --force-with-lease
end
abbr -a git_push_force --position anywhere --regex '^-f$' --function _abbr_git_push_force

# 行の途中で使う略語
abbr -a --position anywhere null '>/dev/null 2>&1'
abbr -a --position anywhere L    '| less'
abbr -a --position anywhere G    '| rg'
abbr -a --position anywhere H    '| head'
abbr -a --position anywhere T    '| tail'
