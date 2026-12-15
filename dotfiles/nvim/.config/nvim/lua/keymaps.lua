local map = vim.keymap.set

-- Closed: open and focus. Open but unfocused: focus. Focused: close.
map("n", "<leader>e", function()
  if vim.bo.filetype == "neo-tree" then
    vim.cmd("Neotree close")
  else
    vim.cmd("Neotree focus")
  end
end, { desc = "Focus or toggle file tree" })
map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
map("n", "<leader>p", "<cmd>Telescope commands<cr>", { desc = "Command palette" })
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Find buffers" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", { desc = "Live grep" })
map("n", "<leader>hh", "<cmd>Telescope help_tags<cr>", { desc = "Search help" })
map("n", "<leader>hk", "<cmd>Telescope keymaps<cr>", { desc = "Search keymaps" })
map("n", "<leader>ho", "<cmd>Telescope vim_options<cr>", { desc = "Search options" })
map("n", "<leader>hm", "<cmd>Telescope man_pages<cr>", { desc = "Search man pages" })
map("n", "<leader>hc", "<cmd>checkhealth<cr>", { desc = "Check health" })
map("n", "<leader>hu", "<cmd>help user-manual<cr>", { desc = "User manual" })
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit" })
map("n", "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle markdown render" })

if #require("vault").workspaces() > 0 then
  map("n", "<leader>oo", "<cmd>ObsidianQuickSwitch<cr>", { desc = "Obsidian switch note" })
  map("n", "<leader>on", "<cmd>ObsidianNew<cr>", { desc = "Obsidian new note" })
end