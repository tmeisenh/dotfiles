#!/bin/zsh
# Z shell configuration file
#
# Author: Travis Meisenheimer <travis@indexoutofbounds.com>
#
# Works on zsh versions > 4.0.9.
#
# Apple Mac OS X related zsh aliases, functions, and settings.
#********************************************************************

## setup homebrew
export HOMEBREW_HOME="/opt/homebrew"

# GPG terminal pinentry support
export GPG_TTY=$(tty)

path=(
  "$HOMEBREW_HOME/bin"
  "$HOMEBREW_HOME/sbin"
  "$HOME/.codeium/windsurf/bin"
  "$path[@]"
)
# GNU coreutils (installed via Brewfile.basic): GNU man pages and ls
# GNU ls is needed for the 256-color, per-extension LS_COLORS in ls_colors.sh
if [[ -d "$HOMEBREW_HOME/opt/coreutils" ]]; then
  manpath=(
    "$HOMEBREW_HOME/opt/coreutils/libexec/gnuman"
    "$manpath[@]"
  )
  alias ls="gls --color=auto -F -T 0 -b -h -X -H"
else
  alias ls="ls -F -T -b -h -C -G" # BSD ls
fi

# Disables homebrew from doing a 'brew update' when you just want to 'brew install' something
export HOMEBREW_NO_AUTO_UPDATE=1

# System  specific environment variables and settings
bindkey "^[[H" beginning-of-line ## home
bindkey "^[[F" end-of-line       ## end

# use vim for less and man
VIM_LESS=$(command ls -d $HOMEBREW_HOME/opt/vim/share/vim/vim*/macros/less.sh 2>/dev/null | tail -1)
if [[ -n "$VIM_LESS" ]]; then
  alias less="$VIM_LESS"
  export MANPAGER="col -b | ${VIM_LESS} -c 'set ft=man nomod nolist nofoldenable' -"
fi

alias ctags-objc="ctags --languages=objectivec --langmap=objectivec:.h.m"


# opens any workspace in the current working directory
function openws() {
  find . -type d -name "*.xcworkspace" -exec open {} \;
}

function clean_derived_data() {
  rm -rf ~/Library/Developer/Xcode/DerivedData
}

# Hash common directories
hash -d log=/var/log

# Usage: diskeject drive_number
# Description: kills a process
function diskeject() {
  echo -n "unmounting drive $1..."
  drutil tray eject -drive $1
}

function prevent_sleep() {
  sudo pmset -a disablesleep 1
}

function launchd_mylist() {
  launchctl list | grep indexoutofbounds
}

## adds java
export JAVA_HOME="$HOMEBREW_HOME/opt/openjdk@21"
path=(
  "$JAVA_HOME/bin"
  "$path[@]"
)

# Lazy-load rbenv - only initialize when ruby commands are first used
rbenv() {
  unfunction rbenv ruby gem bundle irb
  eval "$(command rbenv init -)"
  rbenv "$@"
}
ruby() { rbenv; command ruby "$@" }
gem() { rbenv; command gem "$@" }
bundle() { rbenv; command bundle "$@" }
irb() { rbenv; command irb "$@" }
export NVM_DIR="$HOME/.nvm"
[[ -d "$NVM_DIR" ]] || mkdir -p "$NVM_DIR"

# nvm keeps ~/.nvm/current pointed at the active node; on PATH so non-shell callers (e.g. Claude hooks) find node
export NVM_SYMLINK_CURRENT=true
path=("$NVM_DIR/current/bin" $path)

# Lazy-load nvm - only initialize when node commands are first used
_init_nvm() {
  unfunction nvm node npm npx _init_nvm 2>/dev/null
  # nvm skips the default alias if it finds a node of its own already on PATH
  path=(${path:#$NVM_DIR/current/bin})
  source_if_exists "$HOMEBREW_HOME/opt/nvm/nvm.sh"
}
nvm() { _init_nvm; nvm "$@" }
node() { _init_nvm; node "$@" }
npm() { _init_nvm; npm "$@" }
npx() { _init_nvm; npx "$@" }


# direnv - auto-load .envrc files per directory
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

export ANTIDOTE_ZSH="$HOMEBREW_HOME/opt/antidote/share/antidote/antidote.zsh"
export ANTIDOTE_HOME="$HOME/.antidote"

# end
