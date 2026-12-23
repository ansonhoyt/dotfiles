# Anson's dotfiles

Informed by <https://dotfiles.github.io/>

Having a Git repo in your home folder doesn't work very well, so we clone this into `~/dotfiles` and symlink into home with [GNU Stow](https://www.gnu.org/software/stow/).

# Setup

Clone and bootstrap:

```sh
xcode-select --install # for git
git clone https://github.com/ansonhoyt/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

Bootstrap handles:

- Homebrew + packages (`brew bundle --global`)
- GNU Stow installation and stowing (symlinking dotfiles to home)
- mise runtimes and CLIs (`mise install` — postinstall hooks add git hooks, agent skills, and bash completions)
- Claude Code plugin sync

When done it prints the remaining manual steps.

## [Stow](https://www.gnu.org/software/stow/)

See `man stow`. For ignored files see `.stow-local-ignore`.

Useful commands:

```sh
stow --no --verbose=2 .          # Preview changes
stow --verbose --restow .        # Reapply (clears stale symlinks)
```

# Rex

`with-status <command> [args...]` reports work, completion, failure, or
cancellation via OSC 7501. `bug`, `rspec-diff`, `dependabot`, and `bootstrap.sh`
report automatically. OpenCode also reports unread results. Use these directly
in a Rex pane; the shell and Neovim integrations skip tmux and screen.

`nvim` and `nvim .` checkpoint each pane on startup, focus loss, session
changes, and once a minute. OSC 7577 tells Rex which checkpoint to restore.
These files contain layout and file paths, not unsaved text. Embedded terminal
commands are excluded. Only trusted session files belong in
`~/.local/share/nvim/sessions/rex/`: `nvim -S` executes them as Vimscript.

Check rules with `rex config check`. To inspect a running editor from another
pane, use `rex block call -b <editor-block-id> program_resume_records`.
Look for `chosen: true`, `trusted: true`, and `rule: nvim-checkpoint`.

# tmux

See <https://tmuxcheatsheet.com/>

    tmux new -n <session-name>  # create a new session with a name
    Ctrl + b d                  # detach from the current session
    tmux ls                     # list all sessions
    tmux a -t <session-name>    # attach the named session

# TODO

- Consider <https://github.com/Bash-it/bash-it>
- Check out <https://news.ycombinator.com/item?id=18896422>
- Consider [Dotfile madness](https://0x46.net/thoughts/2019/02/01/dotfile-madness/) discussed on [HN](https://news.ycombinator.com/item?id=19063727)
