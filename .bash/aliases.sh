# grep colors
# 'auto' shows colors unless output is piped or redirected
alias grep='grep --color=auto'

# Launch VLC, or open files in it
alias vlc='open -a VLC'

# Run Ladybird in the current terminal pane
alias ladybird='/Applications/Ladybird.app/Contents/MacOS/Ladybird --headless=terminal --device-pixel-ratio 2'
alias lb='ladybird'

# Lock screen (macOS)
test "$(uname)" == 'Darwin' && alias lock='pmset displaysleepnow'

# List RSpec tests
alias rlist="rspec --format documentation --color --dry-run"

# Alternative since Ruby 3.1+ syntax_tree also provides stree
alias sourcetree="$HOMEBREW_PREFIX/bin/stree"

# https://twitter.com/bsilva96/status/1802771491534033302
alias rspec-diff='_with_status rspec bundle exec rspec $(git diff --name-only --diff-filter=d | grep "_spec.rb")'

# Homebrew's Bash completion defines _brew_upgrade.
_bug_upgrade() { brew upgrade --greedy --fetch-HEAD --yes "$@" && refresh-completions; }
bug() { _with_status brew _bug_upgrade "$@"; }

# File system
alias ls='eza -lh --group-directories-first --icons=auto'
alias lsa='ls -a'
alias lt='eza --tree --level=2 --long --icons --git'
alias lta='lt -a'
alias ff='fzf --preview "bat --style=numbers --color=always {}"'
alias nf='nvim $(fzf -m --preview="bat --color=always {}")'

# Directories
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Tools
alias c='printf "\033[2J\033[3J\033[H" && claude'
alias cx='printf "\033[2J\033[3J\033[H" && claude --permission-mode bypassPermissions'
alias co='codex'
alias coy='codex --profile yolo'
alias d='docker'
alias lg='lazygit'
alias lzd='lazydocker'
alias o='opencode'
alias r='rails'
alias rnt='rails new --template https://bitbucket.org/tiu/rails-application-template/raw/master/template.rb'
alias t='tmux attach || tmux new -s Work'
n() { if [ "$#" -eq 0 ]; then nvim .; else nvim "$@"; fi; }

# Git
alias g='git'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'
