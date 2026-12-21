# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
ZSH_THEME="robbyrussell"

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion. Case
# sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.

# curl -fLo ~/.oh-my-zsh/plugins/docker/_docker https://raw.github.com/felixr/docker-zsh-completion/master/_docker
plugins=(git gh docker docker-compose brew composer npm symfony httpie)

# User configuration
export EDITOR=vim
source $HOME/.bash_aliases
if [ -f $HOME/.bash_aliases.local ]; then
    source $HOME/.bash_aliases.local
fi
if [ -f $HOME/.pathes ]; then
    source $HOME/.pathes
fi
fpath=(~/.zsh/completion $fpath)
# Github's hub command: https://github.com/github/hub: brew install hub
#eval "$(hub alias -s)"
if [ -f ~/dotfiles/functions.sh ]; then
    . ~/dotfiles/functions.sh
fi
# Brew install archey
if command -v archey >/dev/null; then
    archey
fi

# export MANPATH="/usr/local/man:$MANPATH"
source $ZSH/oh-my-zsh.sh

# Extra plugins from Homebrew (brew install zsh-history-substring-search zsh-syntax-highlighting;
# the omz brew plugin sets $HOMEBREW_PREFIX). Syntax highlighting must load last.
for p in zsh-history-substring-search zsh-syntax-highlighting; do
    [ -f "$HOMEBREW_PREFIX/share/$p/$p.zsh" ] && source "$HOMEBREW_PREFIX/share/$p/$p.zsh"
done; unset p
# ↑/↓: substring search (both the normal and application-mode key codes)
(( $+functions[history-substring-search-up] )) && {
    bindkey '^[[A' history-substring-search-up; [[ -n ${terminfo[kcuu1]} ]] && bindkey "${terminfo[kcuu1]}" history-substring-search-up
    bindkey '^[[B' history-substring-search-down; [[ -n ${terminfo[kcud1]} ]] && bindkey "${terminfo[kcud1]}" history-substring-search-down
}

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
# export SSH_KEY_PATH="~/.ssh/dsa_id"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# fortune resolves names against $PWD first: a ~/work folder would shadow the "work" database
if command -v fortune >/dev/null && command -v ponysay >/dev/null; then
    (cd / && fortune literature science work) | python3 -W "ignore::SyntaxWarning" "$(command -v ponysay)"
fi

# Upgrades: at most once a day, one terminal at a time, in the background
() {
  local dir=$HOME/.cache/brew-autoupgrade today=${(%):-%D{%F}}
  # Brewfile drift found by the last run (hidden once ~/.Brewfile is edited)
  [[ -s $dir/brewfile-drift && ! ~/.Brewfile -nt $dir/brewfile-drift ]] && print -r -- "$(<$dir/brewfile-drift)"
  [[ -r $dir/last-run && "$(<$dir/last-run)" == $today ]] && return
  mkdir -p $dir
  /usr/bin/lockf -s -t 0 $dir/lock zsh -c '
    [[ -r $2 && "$(<$2)" == $1 ]] && exit   # another tab just did it
    print -r -- $1 > $2
    print -r -- "== $(date)"
    brew upgrade -q
    brew autoremove -q
    [[ -x ~/.local/bin/uv ]] && ~/.local/bin/uv tool upgrade --all -q
    command -v npm >/dev/null && npm update -g --silent
    [[ -f ~/.Brewfile ]] || exit
    extras=$(brew bundle cleanup --global 2>/dev/null | awk "/^Would uninstall/{f=1;next} /^(Would|Run)/{f=0} f" | xargs)
    { [[ -n $extras ]] && print -r -- "brew: not in ~/.Brewfile: $extras (brew bundle add --global …, or uninstall)"
      brew bundle check --global --no-upgrade >/dev/null 2>&1 || print -r -- "brew: ~/.Brewfile not satisfied → brew bundle --global"
    } > $3
  ' _ $today $dir/last-run $dir/brewfile-drift </dev/null >>$HOME/Library/Logs/brew-autoupgrade.log 2>&1 &!
}

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion


# gcloud shell completion (after oh-my-zsh's compinit; PATH is set in .pathes)
if [ -f "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc"; fi
if [ -f "$HOME/tmp/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/tmp/google-cloud-sdk/completion.zsh.inc"; fi

