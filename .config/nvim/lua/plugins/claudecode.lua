local toggle_key = "<C-,>"

local function tmux_pane(flag)
  return function()
    if vim.env.TMUX then
      vim.system({ "tmux", "select-pane", flag })
    end
  end
end

return {
  "coder/claudecode.nvim",
  dependencies = { "folke/snacks.nvim" },
  init = function()
    local group = vim.api.nvim_create_augroup("claudecode_mouse", { clear = true })
    local saved_mouse
    vim.api.nvim_create_autocmd("TermEnter", {
      group = group,
      callback = function(ev)
        if vim.bo[ev.buf].filetype ~= "claudecode" then
          return
        end
        saved_mouse = saved_mouse or vim.o.mouse
        vim.o.mouse = "a"
      end,
    })
    vim.api.nvim_create_autocmd("TermLeave", {
      group = group,
      callback = function()
        if saved_mouse then
          vim.o.mouse = saved_mouse
          saved_mouse = nil
        end
      end,
    })
  end,
  config = true,
  keys = {
    { toggle_key, "<cmd>ClaudeCodeFocus<cr>", desc = "Claude Code", mode = { "n", "x" } },
    { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
    { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
  },
  opts = {
    focus_after_send = true,
    env = {
      TMUX = "",
      TMUX_PANE = "",
    },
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
          pane_left = { "<C-h>", tmux_pane("-L"), mode = { "n", "t" }, desc = "Pane left" },
          pane_down = { "<C-j>", tmux_pane("-D"), mode = "n", desc = "Pane down" },
          pane_up = { "<C-k>", tmux_pane("-U"), mode = { "n", "t" }, desc = "Pane up" },
          pane_right = { "<C-l>", tmux_pane("-R"), mode = { "n", "t" }, desc = "Pane right" },
        },
      },
    },
    diff_opts = {
      keep_terminal_focus = true,
    },
  },
}
