-- Neo-tree file explorer
-- https://github.com/nvim-neo-tree/neo-tree.nvim?tab=readme-ov-file#minimal-example-for-lazy
return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  cmd = "Neotree",
  -- Load after auto-session's VimEnter restore. Loading at startup lets neo-tree's
  -- directory takeover replace the restored buffer with an empty one.
  event = "VeryLazy",
  keys = {
    { "<C-n>", "<cmd>Neotree filesystem reveal left<cr>", desc = "File Explorer" },
  },
  opts = {
    filesystem = {
      filtered_items = {
        visible = true,          -- show filtered items dimmed
        hide_dotfiles = true,    -- filter dotfiles (shown dimmed via visible)
        hide_gitignored = true,
      },
    },
  },
  config = function(_, opts)
    require("neo-tree").setup(opts)
    -- Take over the directory from `nvim .` if no session replaced it
    if vim.fn.isdirectory(vim.api.nvim_buf_get_name(0)) == 1 then
      require("neo-tree.setup.netrw").hijack()
    end
  end,
}
