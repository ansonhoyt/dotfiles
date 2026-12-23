-- Relaunch these commands in their saved working directories after a server restart.
-- Prefer OSC 7577 checkpoints. -S executes Vimscript; trust only our private directory.
rex.set("resume.trust.nvim-checkpoint", {
  command = { "nvim", "-S", rex.match.under("~/.local/share/nvim/sessions/rex") },
})

-- Fallback: auto-session restores the project's last saved session.
rex.set("resume.trust.nvim", {
  command = { "nvim" },
  detect = true,
})

-- The Bash `n` shortcut runs `nvim .` when called without arguments.
rex.set("resume.trust.nvim-current-dir", {
  command = { "nvim", "." },
  detect = true,
})

-- macOS's setuid /usr/bin/top can't be detected; this covers unprivileged builds.
for _, program in ipairs({ "lazygit", "lazydocker", "htop", "top", "btop", "yazi", "lnav" }) do
  rex.set("resume.trust." .. program, {
    command = { program },
    detect = true,
  })
end

-- Until OpenCode reports its session ID, reopen the latest session in the saved directory.
rex.set("resume.trust.opencode-latest", {
  command = { { "opencode", "opencode.exe" } },
  flags = { ["--continue"] = "drop", ["-c"] = "drop" },
  run = { "opencode", "--continue" },
  detect = true,
})

-- Rex sees the mise/npm Hunk process as hunk.cjs; ~/bin/hunk.cjs delegates to hunk.
local hunk = { "hunk", "hunk.cjs" }
local hunk_commands = {
  ["hunk-diff"] = { hunk, "diff" },
  ["hunk-diff-target"] = { hunk, "diff", rex.match.any },
  ["hunk-diff-range"] = { hunk, "diff", rex.match.any, rex.match.any },
  ["hunk-show"] = { hunk, "show" },
  ["hunk-show-target"] = { hunk, "show", rex.match.any },
}
for name, command in pairs(hunk_commands) do
  rex.set("resume.trust." .. name, {
    command = command,
    flags = {
      ["--watch"] = "keep",
      ["--staged"] = "keep",
      ["--cached"] = "keep",
    },
    detect = true,
  })
end
