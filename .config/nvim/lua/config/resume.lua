-- Keep the terminal's token out of plugins' child processes.
local token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil
local M = { suppressed_dirs = { "~/", "~/Downloads", "/tmp" } }
local dir = vim.fn.stdpath("data") .. "/sessions/rex"
local args = vim.v.argv
local first = args[2] == "--embed" and 3 or 2
M.restoring = args[first] == "-S" and vim.fs.dirname(args[first + 1] or "") == dir

-- Only regular interactive project sessions. Don't turn git editors, stdin,
-- headless jobs, or nested tmux clients into restartable programs.
if not token or #token < 22 or #token > 64 or token:find("[^%w_-]")
  or vim.env.TMUX or vim.env.STY or vim.uv.guess_handle(2) ~= "tty"
  or not (M.restoring or not args[first] or (#args == first and args[first] == "."))
then
  return M
end

local pid = first == 3 and vim.uv.os_getppid() or vim.fn.getpid()
local pane = vim.env.REX_BLOCK and vim.fn.sha256(vim.env.REX_BLOCK) or tostring(pid)
local path = dir .. "/" .. pane .. ".vim"
local encode = vim.base64.encode
local last_cwd

local function report(fields)
  local body = ("pid=%d:time=%d:%s"):format(pid, os.time(), fields)
  local mac = vim.fn.sha256(body .. ":" .. token)
  -- Queue the complete report alongside redraws in the TUI process.
  vim.api.nvim_ui_send("\27]7577;" .. body .. ":mac=" .. mac .. "\27\\")
end

local function checkpoint()
  if vim.v.vim_did_enter == 0 or vim.g.SessionLoad or vim.v.exiting ~= vim.NIL then return end
  local cwd = vim.fn.getcwd(-1, -1)
  local real_cwd = vim.uv.fs_realpath(cwd)
  for _, excluded in ipairs(M.suppressed_dirs) do
    if not real_cwd or cwd:find("%c") or real_cwd == vim.uv.fs_realpath(vim.fn.expand(excluded)) then
      if last_cwd then report("clear=1") end
      last_cwd = nil
      return
    end
  end
  if not vim.fn.mode():match("^[ni]") then return end

  -- Use a separate atomic snapshot. auto-session's exit hooks close windows
  -- and delete the argument list. Never restart embedded terminal commands.
  vim.fn.mkdir(dir, "p", 448) -- 0700
  local tmp = path .. "." .. pid
  local previous, options = vim.v.this_session, vim.o.sessionoptions
  vim.o.sessionoptions = "buffers,curdir,folds,help,tabpages,winsize"
  local ok, err = pcall(vim.cmd.mksession, { args = { tmp }, bang = true, mods = { noautocmd = true } })
  vim.o.sessionoptions, vim.v.this_session = options, previous
  if not ok then error(err) end

  -- Keep a named auto-session associated with its original file after restart.
  local lines = { ("lua vim.v.this_session = vim.base64.decode('%s')"):format(encode(previous)) }
  local session = package.loaded["auto-session"]
  if session and session.manually_named_session then
    table.insert(lines, "lua require('auto-session').manually_named_session = true")
  end
  assert(vim.fn.writefile(lines, tmp, "a") == 0)
  assert(vim.uv.fs_rename(tmp, path))
  if cwd ~= last_cwd then
    report("argv=" .. table.concat({ encode("nvim"), encode("-S"), encode(path) }, ",") .. ":cwd=" .. encode(cwd))
    last_cwd = cwd
  end
end

local function save()
  local ok, err = pcall(checkpoint)
  if not ok then vim.notify_once("Resume checkpoint: " .. tostring(err), vim.log.levels.WARN) end
end

local group = vim.api.nvim_create_augroup("ProgramResume", { clear = true })
vim.api.nvim_create_autocmd({ "VimEnter", "FocusLost", "SessionWritePost", "SessionLoadPost", "DirChanged" }, {
  group = group,
  callback = function() vim.schedule(save) end,
})
vim.fn.timer_start(60000, save, { ["repeat"] = -1 })
return M
