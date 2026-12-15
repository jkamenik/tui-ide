-- Parsers, and the filetypes that start tree-sitter highlighting. Ansible has no
-- parser of its own: playbooks are YAML, so the yaml parser covers them.
local parsers = {
  "markdown", "markdown_inline", "html", "latex", "yaml",
  "go", "gomod", "gosum", "gowork",
  "python",
  "bash",
  "terraform", "hcl",
}

local filetypes = {
  "markdown", "yaml", "yaml.ansible", "go", "gomod", "gosum", "gowork",
  "python", "sh", "bash", "terraform", "hcl", "terraform-vars",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = function()
      require("nvim-treesitter").install(parsers)
    end,
    config = function()
      require("nvim-treesitter").setup()
      require("nvim-treesitter").install(parsers)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = filetypes,
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
}
