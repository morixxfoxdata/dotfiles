# Rustup/Cargo (rustup が入れた toolchain と cargo install したものはここに置かれる)
export PATH="$HOME/.cargo/bin:$PATH"

# CLI ツールの入手元 (nix か brew) を決める
#   - Nix プロファイルがあれば nix (大学のマシン、移行前の Mac)
#   - 無ければ Homebrew
#   - Nix を残したまま Homebrew を試すとき: touch ~/.prefer-homebrew (戻すときは rm)
if [ -d "$HOME/.nix-profile/bin" ] && [ ! -e "$HOME/.prefer-homebrew" ]; then
  DOTFILES_PKG=nix
elif [ -x /opt/homebrew/bin/brew ]; then
  DOTFILES_PKG=brew
else
  DOTFILES_PKG=
fi

# 入手元の bin を PATH の先頭に置く。
# 非対話シェル (`ssh host cmd` など) でも使えるよう .zshenv で行い、.zshrc からも再度呼ぶ。
_pkg_path_front() {
  case "$DOTFILES_PKG" in
    nix)
      export PATH="$HOME/.nix-profile/bin:$PATH"
      ;;
    brew)
      export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
      ;;
  esac
  # Nix から rustup だけ移行した場合も Homebrew の cargo・rustc を使う
  if [[ -d /opt/homebrew/opt/rustup/bin && ( $DOTFILES_PKG == brew || ! -x $HOME/.nix-profile/bin/rustup ) ]]; then
    export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
  fi
}
_pkg_path_front

# TeX Live (user-scope install at ~/texlive, packages via tlmgr; gansan only —
# the linux bin dir does not exist on the darwin hosts, so this is a no-op there)
if [ -d "$HOME/texlive/2026/bin/x86_64-linux" ]; then
  export PATH="$HOME/texlive/2026/bin/x86_64-linux:$PATH"
fi

# Nix と Homebrew を併用する Mac: Homebrew は casks と常駐サービス (ollama, postgresql) のみ。
# CLI は Nix を優先させるため PATH の末尾に置く
if [ "$DOTFILES_PKG" = nix ] && [ -x /opt/homebrew/bin/brew ]; then
  export PATH="$PATH:/opt/homebrew/bin:/opt/homebrew/sbin"
fi

# zsh -c でも mise を使う。ログイン時は path_helper 実行後の .zlogin で設定する
if [[ ! -o interactive && ! -o login && -x /opt/homebrew/bin/mise && -d $HOME/.local/share/mise/shims ]]; then
  export PATH="$HOME/.local/share/mise/shims:$PATH"
fi
