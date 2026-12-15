local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("options")
require("keymaps")

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  install = { colorscheme = { "warm-burnout-dark" } },
  checker = { enabled = false },
  -- No plugin here needs luarocks; skip hererocks and its checkhealth errors.
  rocks = { enabled = false },
})