local toggle_key = "<C-,>"

return {
  "coder/claudecode.nvim",
  dependencies = { "folke/snacks.nvim" },
  config = true,
  keys = {
    { toggle_key, "<cmd>ClaudeCodeFocus<cr>", desc = "Claude Code", mode = { "n", "x" } },
    { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
    { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
  },
  opts = {
    focus_after_send = true,
    terminal = {
      snacks_win_opts = {
        position = "float",
        width = 0.99,
        height = 0.99,
        border = "rounded",
        keys = {
          claude_hide = {
            toggle_key,
            function(self)
              self:hide()
              if vim.api.nvim_get_current_win() ~= self.win then
                return
              end
              local fallback
              for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                if vim.api.nvim_win_get_config(win).relative == "" then
                  if vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "" then
                    vim.api.nvim_set_current_win(win)
                    return
                  end
                  fallback = fallback or win
                end
              end
              if fallback then
                vim.api.nvim_set_current_win(fallback)
              end
            end,
            mode = "t",
            desc = "Hide",
          },
          nav_j = {
            "<C-j>",
            function(self)
              vim.api.nvim_chan_send(vim.bo[self.buf].channel, "\27[<65;1;1M")
            end,
            mode = "t",
            expr = false,
            desc = "Scroll down",
          },
        },
      },
    },
    diff_opts = {
      keep_terminal_focus = true,
    },
  },
}
