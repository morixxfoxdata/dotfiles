-- Check the deployed files without installing or running third-party plugins.
local root = assert(arg[1])
assert(vim.fn.has("nvim-0.12") == 1, "Neovim 0.12+ required")
for _, file in ipairs(vim.fn.globpath(root, "**/*.lua", false, true)) do
  assert(loadfile(file))
end
assert(vim.fn.filereadable(root .. "/KEYS.md") == 1, "Missing :NvimKeys guide")

local lock = vim.json.decode(table.concat(vim.fn.readfile(root .. "/nvim-pack-lock.json"), "\n")).plugins
local specs = dofile(root .. "/lua/personal/plugins.lua")
for _, spec in ipairs(specs) do
  local name = spec.name or vim.fs.basename(spec.src)
  local entry = assert(lock[name], "Missing or duplicate plugin: " .. name)
  assert(entry.src == spec.src and #entry.rev == 40, "Invalid lock entry: " .. name)
  if name == "craftzdog-dotfiles" then
    assert(spec.version == entry.rev, "Upstream revision mismatch")
  end
  lock[name] = nil
end
assert(not next(lock), "Unexpected plugin in nvim-pack-lock.json")
