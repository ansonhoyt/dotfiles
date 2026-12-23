-- Consistent LDUR navigation across both tmux and nvim.
return {
  "christoomey/vim-tmux-navigator",
  init = function()
    -- <C-l> below shadows Neovim's default, which clears search highlights and
    -- multicursors. Do that on <Esc> instead.
    vim.keymap.set("n", "<Esc>", function()
      vim.cmd.nohlsearch()
      vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
    end, { desc = "Clear search highlight and multicursors" })
  end,
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
    "TmuxNavigatorProcessList",
  },
  keys = {
    { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
    { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
    { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
    { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
    { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
  },
}
