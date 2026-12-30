HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt EXTENDED_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY

# Reset terminal window title
autoload -Uz add-zsh-hook
set_title() {
  printf '\e]2;foot\a'
  }
precmd_functions+=(set_title)
#add-zsh-hook precmd set_title

# Completion engine (Tab completion, colored lists)
autoload -Uz compinit && compinit
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Autosuggestions: history-based
ZSH_AUTOSUGGEST_STRATEGY=(history)
source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh

# Delete the current grey suggestion from history (M-k)
typeset -ga _forgotten_cmds
ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(forget-suggestion)   # keep POSTDISPLAY intact
forget-suggestion() {
  [[ -z $POSTDISPLAY ]] && return                      # nothing suggested, do nothing
  local target="$BUFFER$POSTDISPLAY"
  # stop suggesting it immediately, in this session
  _forgotten_cmds+=("${(b)target}")
  ZSH_AUTOSUGGEST_HISTORY_IGNORE="(${(j:|:)_forgotten_cmds})"
  # remove it from the history file, so new shells start clean
  T=$target awk '{ l=$0; sub(/^: [0-9]+:[0-9]+;/, "", l); if (l != ENVIRON["T"]) print }' \
    "$HISTFILE" > "$HISTFILE.tmp" && mv "$HISTFILE.tmp" "$HISTFILE"
  BUFFER=""
  zle autosuggest-clear
}
zle -N forget-suggestion
bindkey '^[k' forget-suggestion

# Prefix history search
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
bindkey '^P' up-line-or-beginning-search
bindkey '^N' down-line-or-beginning-search

alias ls='ls --color=auto'
alias g++='g++ -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wformat=2 -Werror -g'
alias gcc='gcc -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wformat=2 -Werror -g'
alias cc='gcc -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wformat=2 -Werror -g'
alias cd-school='cd ~/Documents/Course_Repo/Level_200/Semester_1'
alias open='xdg-open'
alias pn='playerctl next'
alias pp='playerctl previous'
alias ppa='playerctl pause'
alias ppl='playerctl play'
alias plt='playerctl loop track'
alias plp='playerctl loop playlist'

PROMPT='[%F{green}%n%f@%m %~]%# '
#PROMPT='%n%f@%F{red}%m%f %~%# '

export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.npm-global/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# Must be last
source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Use # as comment marker in interactive sessions
setopt INTERACTIVE_COMMENTS

export GSK_RENDERER=gl
