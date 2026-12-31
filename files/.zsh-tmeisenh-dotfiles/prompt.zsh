#!/bin/zsh
# Z shell configuration file
#
# Author: Travis Meisenheimer <travis@indexoutofbounds.com>
#
# prompt.zsh setup - git-aware prompt, registered as the "tmeisenh" promptinit theme
#********************************************************************

function prompt_tmeisenh_precmd() {
  vcs_info
  print -Pn "\033]0;%n@%m%#  %~  %W :: %T\a"
}

function prompt_tmeisenh_preexec() {
  # Never prompt-expand $1: with prompt_subst that would run any $(...) in the typed command
  print -rn -- $'\033]0;'"${(%):-%n@%m%#}  <$1>  ${(%):-%W :: %T}"$'\a'
}

# Fill in the git markers from a single "git status", which is faster than vcs_info's own checks:
#   !N changed  +N staged  ?N untracked  ↑N to push  ↓N to pull (as of the last fetch)
function +vi-git-status() {
  local line ahead behind arrows
  local -i changed staged untracked

  # --no-optional-locks: never make a git command running elsewhere fail on index.lock
  for line in "${(@f)$(git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null)}"; do
    case $line in
      '# branch.ab '*) ahead=${${line#*+}% *} behind=${line##*-} ;;
      [12u]' '*) # "1 XY ...": X is staged, Y is changed, and a dot means neither
        [[ $line[3] != . ]] && (( ++staged ))
        [[ $line[4] != . ]] && (( ++changed )) ;;
      '? '*) (( ++untracked )) ;;
    esac
  done

  (( changed )) && hook_com[unstaged]="!$changed"
  (( staged )) && hook_com[staged]="+$staged"
  (( untracked )) && hook_com[staged]+="?$untracked"
  (( ahead )) && arrows+="↑$ahead"
  (( behind )) && arrows+="↓$behind"
  # Space before the arrows only when there are file markers too
  [[ -n $arrows && -n ${hook_com[unstaged]}${hook_com[staged]} ]] && arrows=" $arrows"
  hook_com[misc]+=$arrows
}

function prompt_char() {
  if [ $UID -eq 0 ]; then echo "#"; else echo "%%"; fi
}

function prompt_tmeisenh_setup() {
  setopt LOCAL_OPTIONS
  unsetopt XTRACE KSH_ARRAYS
  prompt_opts=(cr percent sp subst) # promptinit turns OFF any prompt option not listed

  # Load required functions.
  autoload -Uz add-zsh-hook
  autoload -Uz vcs_info

  _tmeisenh_colors=(
    "%B%F{1}" #red
    "%B%F{2}" #green
    "%B%F{7}" #white
    "%B%F{3}" #yellow
    "%B%F{4}" #blue
    "%b%f"    #clear
  )

  # Add hook for calling git-info before each command.
  add-zsh-hook precmd prompt_tmeisenh_precmd
  add-zsh-hook preexec prompt_tmeisenh_preexec
  # Set vcs_info parameters.
  # check-for-changes stays off (the default): +vi-git-status does that job.
  # For actionformats/formats: http://zsh.sourceforge.net/Doc/Release/User-Contributions.html#Version-Control-Information
  zstyle ':vcs_info:*' enable git svn
  zstyle ':vcs_info:*' actionformats "(%b %u%c (%a)) "
  zstyle ':vcs_info:*' formats "(%b %u%c%m) "
  zstyle ':vcs_info:*' nvcsformats ""
  zstyle ':vcs_info:git*+set-message:*' hooks git-status

  # trailing space to separate vcs_info from cwd is in the vcs_info zstyles....
  PROMPT='%(!.${_tmeisenh_colors[1]}.${_tmeisenh_colors[2]}%n@)%m ${_tmeisenh_colors[3]}%@ ${_tmeisenh_colors[4]}${vcs_info_msg_0_}${_tmeisenh_colors[5]}%1d $(prompt_char)${_tmeisenh_colors[6]} '

  # Reset the other prompts to zsh defaults so nothing lingers after switching themes
  RPROMPT=''
  RPROMPT2=''
  PS2='%_> '
  PS3='?# '
  PS4='+%N:%i> '
}

# Set prompt_subst if not already enabled
[[ -o prompt_subst ]] || setopt prompt_subst

# My zsh theme is not auto-discoverable so manually register it
autoload -Uz promptinit && promptinit
prompt_themes+=(tmeisenh)
prompt tmeisenh
