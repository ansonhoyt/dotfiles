-- Run two real TUIs in disposable XDG directories; no plugins or Rex required.
local tmp = arg[1]
local token = string.rep("x", 32)
local config = tmp .. "/config/nvim"
vim.fn.mkdir(config, "p")
vim.fn.writefile({}, tmp .. "/first.txt")
vim.fn.writefile({}, tmp .. "/second.txt")
vim.fn.writefile({
  ("vim.opt.rtp:prepend(%q)"):format(vim.fn.getcwd() .. "/.config/nvim"),
  "vim.env.TMUX, vim.env.STY = nil, nil",
  "assert(vim.env.OSC7577_TOKEN and vim.uv.guess_handle(2) == 'tty')",
  "local resume = require('config.resume')",
  "assert(not vim.env.OSC7577_TOKEN)",
  "vim.api.nvim_create_autocmd('VimEnter', { callback = function()",
  "  if resume.restoring then",
  "    assert(vim.fn.bufloaded('first.txt') == 1 and vim.fn.bufloaded('second.txt') == 1)",
  "    assert(#vim.api.nvim_list_wins() == 2)",
  "  else",
  "    vim.cmd.edit('first.txt')",
  "    vim.cmd.vsplit('second.txt')",
  "  end",
  "  vim.defer_fn(function() vim.cmd('qa!') end, 100)",
  "end })",
}, config .. "/init.lua")

local function run(argv)
  local output = ""
  local job = vim.fn.jobstart(argv, {
    cwd = tmp,
    pty = true,
    env = {
      XDG_CONFIG_HOME = tmp .. "/config", XDG_DATA_HOME = tmp .. "/data",
      XDG_STATE_HOME = tmp .. "/state", XDG_CACHE_HOME = tmp .. "/cache",
      NVIM_APPNAME = "nvim", TERM = "xterm-256color",
      REX_BLOCK = "test-pane", OSC7577_TOKEN = token,
    },
    on_stdout = function(_, data) output = output .. table.concat(data, "\n") end,
  })
  local pid = vim.fn.jobpid(job)
  assert(vim.fn.jobwait({ job }, 8000)[1] == 0, output)
  local body, mac = output:match("\27%]7577;([^\27]+):mac=(%x+)\27\\")
  assert(body and body:match("^pid=" .. pid .. ":"), output)
  assert(mac == vim.fn.sha256(body .. ":" .. token))
  return vim.tbl_map(vim.base64.decode, vim.split(body:match("argv=([^:]+)"), ","))
end

local command = run({ "nvim" })
assert(command[1] == "nvim" and command[2] == "-S")
assert(vim.fs.dirname(command[3]) == tmp .. "/data/nvim/sessions/rex")
assert(vim.deep_equal(run(command), command))
