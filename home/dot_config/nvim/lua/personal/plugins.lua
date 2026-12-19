-- 公開設定のうち、使うプラグインだけを登録する。Copilot は導入しない。
local function github(name, version)
  return { src = "https://github.com/" .. name, version = version }
end

return {
  {
    src = "https://github.com/craftzdog/dotfiles",
    name = "craftzdog-dotfiles",
    version = "0b1dd406ac45abe255adc0624133387b2a608880",
  },

  github("craftzdog/solarized-osaka.nvim"),
  github("nvim-mini/mini.icons"),
  github("folke/snacks.nvim"),
  github("folke/trouble.nvim"),
  github("nvim-lualine/lualine.nvim"),
  github("b0o/incline.nvim"),
  github("esmuellert/codediff.nvim"),
  github("rachartier/tiny-cmdline.nvim"),

  github("stevearc/conform.nvim"),
  github("nvim-treesitter/nvim-treesitter"),
  github("mks-h/treesitter-autoinstall.nvim"),
  github("nvim-mini/mini.pairs"),
  github("craftzdog/mini.diff", "feat/grouping"),
  github("saghen/blink.cmp", vim.version.range("^1")),
  github("nvim-lua/plenary.nvim"),
  github("folke/todo-comments.nvim"),
  github("lewis6991/gitsigns.nvim"),
  github("linrongbin16/gitlinker.nvim"),
  github("brenoprata10/nvim-highlight-colors"),

  github("neovim/nvim-lspconfig"),
  github("mason-org/mason.nvim"),
  github("WhoIsSethDaniel/mason-tool-installer.nvim"),

  github("stevearc/oil.nvim"),
  github("lervag/vimtex"),
  github("b0o/SchemaStore.nvim"),
}
