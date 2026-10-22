-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- run "go run cmd/<folder>/main.go" in a tmux split
vim.keymap.set("n", "<leader>gr", function()
  local filepath = vim.fn.expand("%:p")
  local folder = vim.fn.fnamemodify(filepath, ":h:t")
  vim.notify(filepath)
  local cmd = string.format("tmux split-window -v -l 10 'go run cmd/%s/main.go; read'", folder)
  os.execute(cmd)
end, { desc = "Run Go in tmux split" })

-- New empty buffer with a filetype from a picker (Esc gives a plain buffer)
vim.keymap.set("n", "<leader>fn", function()
  vim.ui.select(vim.fn.getcompletion("", "filetype"), { prompt = "Filetype" }, function(ft)
    vim.cmd("enew")
    if ft then
      vim.bo.filetype = ft
    end
  end)
end, { desc = "New File (pick filetype)" })

-- Deletion doesn't go to clipboard
-- vim.keymap.set({ "n", "x" }, "d", '"_d')
-- vim.keymap.set({ "n", "x" }, "x", '"_x')
-- vim.keymap.set({ "n", "x" }, "c", "c")

-- Paste without overwriting clipboard
vim.keymap.set("x", "p", '"_dP', { desc = "Paste without overwriting clipboard" })
