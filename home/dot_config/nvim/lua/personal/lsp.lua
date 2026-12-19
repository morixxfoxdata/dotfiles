require("mason").setup()
require("mason-tool-installer").setup({
  ensure_installed = {
    "tree-sitter-cli",
    "lua-language-server",
    "stylua",
    "selene",
    "bash-language-server",
    "shellcheck",
    "shfmt",
    "css-lsp",
    "eslint-lsp",
    "oxlint",
    "oxfmt",
    "prettier",
    "prettierd",
    "vtsls",
    "tailwindcss-language-server",
    "glsl_analyzer",
    "rust-analyzer",
    "json-lsp",
    "pyright",
    "ruff",
    "texlab",
  },
  auto_update = false,
  run_on_start = true,
})

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities({
    workspace = { fileOperations = { didRename = true, willRename = true } },
  }),
})
vim.lsp.config("jsonls", {
  settings = {
    json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } },
  },
})
vim.lsp.enable({
  "lua_ls",
  "bashls",
  "cssls",
  "eslint",
  "oxlint",
  "vtsls",
  "tailwindcss",
  "glsl_analyzer",
  "rust_analyzer",
  "jsonls",
  "pyright",
  "texlab",
})
