# CLI ツールを PATH の先頭へ (入手元 nix / brew は .zshenv で決めている)。
# .zshenv の後に /etc/zprofile (path_helper) や /etc/zshrc が PATH を並べ替えるため、
# 以降の starship / zoxide / mise などが正しい入手元から起動するよう、最初にやり直す。
_pkg_path_front

# 入手元ごとのファイルの置き場所
case "$DOTFILES_PKG" in
  nix)
    _pkg_share="$HOME/.nix-profile/share"
    _fzf_keys="$_pkg_share/fzf/key-bindings.zsh"
    _zeno_dir="$_pkg_share/zeno"
    ;;
  brew)
    _pkg_share="/opt/homebrew/share"
    _fzf_keys="/opt/homebrew/opt/fzf/shell/key-bindings.zsh"
    # zeno.zsh は Homebrew に無いので git clone したものを使う (Brewfile 参照)
    _zeno_dir="$HOME/.local/share/zeno"
    ;;
  *)
    _pkg_share=""
    _fzf_keys=""
    _zeno_dir=""
    ;;
esac

# Zsh plugins
if [ -f "$_pkg_share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source "$_pkg_share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
if [ -f "$_pkg_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
  source "$_pkg_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# fzf
if [ -f "$_fzf_keys" ]; then
  source "$_fzf_keys"
fi

# Zeno
# nixpkgs の deno が libsqlite3 を動的リンクするようになり、@db/sqlite が
# dlopen する prebuilt sqlite とシンボル衝突して zeno-server が SIGSEGV する。
# deno がリンクしている sqlite を指定して衝突を回避する。
if command -v deno >/dev/null 2>&1; then
  _deno_sqlite=$(ldd "$(readlink -f "$(command -v deno)")" 2>/dev/null | awk '/libsqlite3/{print $3}')
  [ -n "$_deno_sqlite" ] && export DENO_SQLITE_PATH="$_deno_sqlite"
  unset _deno_sqlite
fi
if [ -f "$_zeno_dir/zeno.zsh" ]; then
  # 親シェルから古い store path の ZENO_ROOT を継承すると home-manager switch 後も
  # 旧版の zeno が使われ続けるため、常に現在の置き場所を指すように上書きする。
  export ZENO_ROOT="$(readlink -f "$_zeno_dir")"
  source "$_zeno_dir/zeno.zsh"
  if [[ -n $ZENO_LOADED ]]; then
    bindkey ' '  zeno-auto-snippet
    bindkey '^m' zeno-auto-snippet-and-accept-line
    bindkey '^i' zeno-completion
    bindkey '^r' zeno-history-selection
    bindkey '^x ' zeno-insert-space
    bindkey '^x^m' accept-line
    bindkey '^x^z' zeno-toggle-auto-snippet
  fi
fi

unset _pkg_share _fzf_keys _zeno_dir

# Starship prompt
eval "$(starship init zsh)"

# Editor
export EDITOR="nvim"

# Zoxide
eval "$(zoxide init zsh)"

# mise
eval "$(mise activate zsh)"
export PATH="$HOME/.local/bin:$PATH"

# ここまでに足された ~/.local/bin などより、入手元 (nix / brew) の bin を優先させる
_pkg_path_front
typeset -U path

# npm global (prefix is set in ~/.npmrc)
export PATH="$HOME/.npm-global/bin:$PATH"

# >>> Codex installer >>>
export PATH="/home/komori/.local/bin:$PATH"
# <<< Codex installer <<<

# claude code
export CLAUDE_CODE_DISABLE_AGENT_VIEW=1

eval "$(direnv hook zsh)"


# Added by Antigravity CLI installer
export PATH="/Users/norikikomori/.local/bin:$PATH"
