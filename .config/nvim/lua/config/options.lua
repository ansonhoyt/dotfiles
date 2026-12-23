-- Neovim options and settings
-- See :help vim.opt

-- Disable built-in directory browsers so neo-tree handles `nvim .`
-- (netrw, plus the dir plugin new in Neovim 0.13)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_nvim_dir_plugin = 1

-- Editor behavior
vim.opt.expandtab = true      -- Use spaces instead of tabs
vim.opt.tabstop = 2           -- Number of spaces tabs count for
vim.opt.shiftwidth = 2        -- Size of an indent

-- Indentation
vim.opt.smartindent = true    -- Auto-indent new lines
vim.opt.shiftround = true     -- Round indent to multiple of shiftwidth

-- Search
vim.opt.ignorecase = true     -- Case insensitive search
vim.opt.smartcase = true      -- But case-sensitive if uppercase in search

-- Display
vim.opt.number = true         -- Show line numbers
vim.opt.list = true           -- Show whitespace characters
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.colorcolumn = "80,120"

-- UI improvements
vim.opt.cursorline = true     -- Highlight current line
vim.opt.signcolumn = "yes"    -- Always show sign column (prevents text shifting)
vim.opt.updatetime = 250      -- Faster LSP/plugin updates (default 4000ms)
vim.opt.cmdheight = 0         -- Hide command line when not in use
-- ui2 (experimental, see :help ui2) shows messages in a corner window instead of
-- a blocking hit-enter prompt, which cmdheight=0 otherwise triggers easily.
-- Unanswered prompts in backgrounded instances used to feed multi-GB heap growth.
-- g< reopens recent messages; :messages has the full history.
vim.opt.messagesopt = "hit-enter,history:500,progress:c,timeout:4000"
require("vim._core.ui2").enable({ msg = { targets = "msg" } })
vim.opt.showmode = false      -- Mode already shown in lualine

-- Folding: use Tree-sitter consistently across languages and windows
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevelstart = 99     -- Start with all folds open

-- Session restore (auto-session)
vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"

-- Files
vim.opt.undofile = true       -- Persistent undo history
vim.opt.backup = false        -- Don't create backup files

-- :grep searches like Telescope's live_grep (Neovim's default rg -uu also
-- searches .gitignored files and .git/)
vim.opt.grepprg = "rg --vimgrep --smart-case --hidden --glob=!.git/ --glob=!tmp/"

-- Mouse and clipboard integration
vim.opt.mouse = "a"           -- Enable mouse support in all modes
vim.opt.clipboard = "unnamedplus" -- Use system clipboard for yank/paste

-- Filetypes: treat JSONC-supporting files as jsonc
vim.filetype.add({
  pattern = {
    [".*%.gemini/settings%.json"] = "jsonc",
  },
})
