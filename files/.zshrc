# Z shell configuration file
#
# Author: Travis Meisenheimer <travis@indexoutofbounds.com>
#
# Works on zsh versions > 4.0.9.
#********************************************************************

# Source utils file first to get utility functions like source_if_exists
source "$HOME/.zsh-tmeisenh-dotfiles/utils.zsh"

# Source /etc/profile
source_if_exists /etc/profile

# Some environment variables and settings
export LANG=en_US.UTF-8 # LANG not LC_ALL: ssh forwards LC_* and LC_ALL can't be overridden remotely
export EDITOR='vi' # For shell things I prefer vi/vim.
export PAGER='less'
export GIT_PAGER='less'
export GIT_EDITOR='vim'
export ZSHCACHEDIR=$HOME/.zsh-cache
export ZSHCONF=$HOME/.zsh-tmeisenh-dotfiles

# Set Logs and History
watch=(notme root)

# Create $user history files
# Not exported: these are zsh settings, and a child bash would otherwise
# inherit HISTFILE and append its history to ~/.zsh_history
HISTSIZE=1000000
SAVEHIST=1000000
DIRSTACKSIZE=16
HISTFILE=$HOME/.zsh_history

# Load some cool zsh features
typeset -U path cdpath manpath fpath
# autoload -U zed
# autoload zmv
# autoload zcalc
# autoload zargs
autoload history-search-end
# autoload zkbd
zmodload -i zsh/complist

# set common paths
path=(
  /usr/local/{bin,sbin}
  /usr/{bin,sbin}
  /{bin,sbin}
  ~/.local/bin
  $path
)

# set common man paths
manpath=(
  /usr/local/share/man
  /usr/share/man
  $manpath
)

_os=$(uname | tr "[:upper:]" "[:lower:]")
[[ -d $HOME/bin ]] && path=($HOME/bin $path)
[[ -d $HOME/bin-${_os} ]] && path=($HOME/bin-${_os} $path)

# Load custom LS_COLORS
[[ -e $ZSHCONF/ls_colors.sh ]] && source "$ZSHCONF"/ls_colors.sh
export ZLS_COLORS=$LS_COLORS

# Use hard limits, except for a smaller stack and no core dumps
limit stack 8192
limit core 0
limit -s

# Load shell options
source_if_exists "$ZSHCONF"/options.zsh

# Configure keys working (never works by default)
# Note: must be loaded after options due to zle vi keybinding enablement
source_if_exists "$ZSHCONF"/keys.zsh

# Configure prompt
source_if_exists "$ZSHCONF"/prompt.zsh

# Load system wide aliases
source_if_exists "$ZSHCONF"/aliases.zsh

# Load common shellfunctions
source_if_exists "$ZSHCONF"/shellfunctions.zsh

## Now, allow for system, host, etc customizations

# Load distro specific settings (darwin, freebsd, linux, etc)
distro_zsh="${ZSHCONF}/${_os}.zsh"
source_if_exists "${distro_zsh}"

# Load plugins (distro file sets ANTIDOTE_HOME)
source_if_exists "$ZSHCONF/plugins.zsh"

# Load command completions
# Note: must be loaded after plugins so compinit sees zsh-completions in fpath
source_if_exists "$ZSHCONF"/completions.zsh

# Load system specific settings (box1, box2, etc)
host_zsh="${ZSHCONF}/host-$(hostname | tr "[:upper:]" "[:lower:]").zsh"
source_if_exists "${host_zsh}"

# Load private (not stored in git) settings
source_if_exists "$ZSHCONF"/private.zsh

# Load anything specific to a work project
for f in "$ZSHCONF"/projects/*.zsh(N-.); do
  source_if_exists "$f"
done

# Umask settings
# -rw-r--r--
umask 022

# -rw-rw-r--
# umask 2

# -rw-------
#umask 007

# If root set unmask to 077 to allow new files to remain private
if [ "$(id -u)" = "0" ]; then
  umask 077
fi

# End
