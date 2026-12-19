if vim.fn.has("nvim-0.12") == 0 then
  error("This configuration requires Neovim 0.12 or later")
end

vim.loader.enable()
vim.pack.add(require("personal.plugins"))

-- Use the pinned Neovim modules only. The upstream init also enables Copilot.
local source = vim.pack.get({ "craftzdog-dotfiles" }, { info = false })[1].path .. "/dot_config/nvim"
vim.opt.runtimepath:prepend(source)
vim.opt.runtimepath:append(source .. "/after")
_G.Craftzdog = require("craftzdog.utils")

local undodir = vim.o.undodir
require("craftzdog.config.options")
vim.opt.undodir = undodir
vim.opt.spelllang = { "en", "cjk" }
vim.opt.conceallevel = 0
vim.g.no_markdown_maps = 1 -- Keep the upstream [[ and ]] mappings in Markdown.
require("craftzdog.config.keymaps")
require("craftzdog.config.autocmds")
require("craftzdog.config.commands")
require("craftzdog.config.workarounds")

vim.api.nvim_create_user_command("NvimKeys", function()
  vim.cmd("tab sview " .. vim.fn.fnameescape(vim.fn.stdpath("config") .. "/KEYS.md"))
end, { desc = "Neovim のキーバインドを開く" })

vim.g.vimtex_view_method = "skim"
vim.g.vimtex_view_skim_sync = 1
vim.g.vimtex_view_skim_reading_bar = 1

require("craftzdog.plugins.ui")
require("personal.lsp")
require("craftzdog.plugins.treesitter")
-- VimTeX relies on its own syntax groups.
require("treesitter-autoinstall").setup({ ignore = { "latex", "bibtex" } })
require("craftzdog.plugins.editor")
require("oil").setup({
  columns = { "icon", "permissions", "size", "mtime" },
  view_options = { show_hidden = true },
  keymaps = { h = { "actions.parent", mode = "n" }, q = { "actions.close", mode = "n" } },
  float = { border = "rounded", max_width = 200, win_options = { winblend = 0 } },
  preview_win = { update_on_cursor_moved = true },
  lsp_file_methods = { enabled = true, timeout_ms = 1000, autosave_changes = true },
})
require("craftzdog.plugins.keymaps")
