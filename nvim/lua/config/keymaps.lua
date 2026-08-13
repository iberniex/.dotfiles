-- Escape configuration to change from '<ESC>' to "<jj>"
vim.keymap.set("n", "<leader>ww", ":w<CR>", { noremap = true, silent = true })

-- save all buffers configuration
vim.keymap.set(
  "n",
  "<leader>wa",
  ":wa<CR>",
  { noremap = true, silent = true, desc = "save all files in buffer" }
)

-- quit configuration
vim.keymap.set("n", "<leader>qq", ":q<CR>", { noremap = true, silent = true, desc = "quit" })
vim.keymap.set("n", "<leader>qqq", ":quitall<CR>", { noremap = true, silent = true, desc = "quit" })

vim.keymap.set("n", "<leader>c", function()
  require("mini.bufremove").delete(0, false)
end)
