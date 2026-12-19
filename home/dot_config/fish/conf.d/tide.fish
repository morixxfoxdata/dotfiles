# Tide の色の上書き (出典: https://github.com/craftzdog/dotfiles の conf.d/tide.fish)
# tide configure で選んだ形はそのままに、git とディレクトリ部分の色だけ変える

set -g tide_git_bg_color 268bd2
set -g tide_git_bg_color_unstable C4A000
set -g tide_git_bg_color_urgent CC0000
set -g tide_git_branch_color 000000
set -g tide_git_color_branch 000000
set -g tide_git_color_conflicted 000000
set -g tide_git_color_dirty 000000
set -g tide_git_color_operation 000000
set -g tide_git_color_staged 000000
set -g tide_git_color_stash 000000
set -g tide_git_color_untracked 000000
set -g tide_git_color_upstream 000000
set -g tide_git_conflicted_color 000000
set -g tide_git_dirty_color 000000
set -g tide_git_icon 
set -g tide_git_operation_color 000000
set -g tide_git_staged_color 000000
set -g tide_git_stash_color 000000
set -g tide_git_untracked_color 000000
set -g tide_git_upstream_color 000000
set -g tide_pwd_bg_color 444444
set -g tide_left_prompt_suffix 
set -g tide_right_prompt_prefix 

# 作業ディレクトリに関係なく表示される Google Cloud のプロジェクト ID を隠す
if status is-interactive; and contains gcloud $tide_right_prompt_items
    set -g tide_right_prompt_items (string match -v gcloud -- $tide_right_prompt_items)
end
