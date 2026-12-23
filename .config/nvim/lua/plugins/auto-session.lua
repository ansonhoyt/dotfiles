return {
  "rmagatti/auto-session",
  lazy = false,
  ---@module "auto-session"
  ---@type AutoSession.Config
  opts = {
    suppressed_dirs = require("config.resume").suppressed_dirs,
    -- An explicit -S checkpoint has already restored this pane before VimEnter.
    auto_restore = not require("config.resume").restoring,
    -- Close neo-tree before saving the session. Deliberately NOT
    -- pre_save_cmds = { "Neotree close" }: that runs the Neotree user command
    -- inside vim.wait() and hangs :qa.
    close_filetypes_on_save = { "checkhealth", "neo-tree" },
    post_restore_cmds = { "Neotree show" },
  },
}
