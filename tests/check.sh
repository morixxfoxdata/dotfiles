#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/user"
src="$tmp/source"
mkdir "$HOME" "$src"
cp -R .chezmoiroot home "$src/"

# 除外ルールが消えたときも検出できるよう、コピーにだけダミーを置く。
for file in dot_config/git/{local,work}.inc dot_config/private_gh/hosts.yml \
    dot_claude/{dot_credentials.json,settings.local.json} dot_config/fish/fish_variables; do
    if [[ -e "$src/home/$file" || -L "$src/home/$file" ]]; then
        echo "配布元にローカル専用ファイルがあります: home/$file" >&2
        exit 1
    fi
    echo dummy > "$src/home/$file"
done

for host in macbook renamed-macbook; do
    echo "Checking chezmoi on $host"
    dest="$tmp/$host"
    mkdir "$dest"
    cm=(env -i HOME="$HOME" PATH="$PATH" chezmoi --no-tty
        --source "$src" --destination "$dest" --persistent-state "$tmp/$host.db"
        --override-data "{\"chezmoi\":{\"hostname\":\"$host\",\"fqdn\":\"$host.local\"}}")
    "${cm[@]}" apply --exclude=scripts
    "${cm[@]}" verify --exclude=scripts

    for file in .config/git/{local,work}.inc .config/gh/hosts.yml \
        .claude/{.credentials.json,settings.local.json} .config/fish/fish_variables; do
        if [[ -e "$dest/$file" || -L "$dest/$file" ]]; then
            echo "ローカル専用ファイルが配布されました: $file" >&2
            exit 1
        fi
    done

    # 両方のホストで同じ設定が欠落する場合も検出する。
    for file in .gitconfig .config/nvim/init.lua .claude/settings.json .config/fish/fish_plugins; do
        if [[ ! -s "$dest/$file" ]]; then
            echo "設定が見つかりません: $file" >&2
            exit 1
        fi
    done

    # Fisher のインストールは実行せず、展開後のスクリプトを構文検査する。
    "${cm[@]}" execute-template < "$src/home/run_onchange_after_install-fisher-plugins.sh.tmpl" | sh -n
done

diff -qr "$tmp/macbook" "$tmp/renamed-macbook"
echo "Checking Neovim configuration"
nvim --headless -u NONE -i NONE -n -l tests/nvim.lua "$tmp/macbook/.config/nvim"

echo "Checking shell syntax"
for file in "$tmp/macbook"/.z{shenv,profile,shrc,login}; do
    zsh -fn "$file"
done
for file in "$tmp/macbook"/.config/fish/{config.fish,conf.d/tide.fish}; do
    fish --no-config --no-execute "$file"
done
bash -n "$tmp/macbook/.claude/hooks/enforce-uv.sh"
