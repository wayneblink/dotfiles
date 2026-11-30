bindkey -v

export VISUAL=nvim
export EDITOR="$VISUAL"

source <(fzf --zsh)
eval "$(starship init zsh)"
eval "$(direnv hook zsh)"
