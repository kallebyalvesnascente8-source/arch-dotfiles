#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# shiori-shell: starship prompt (config: ~/.config/starship.toml)
command -v starship >/dev/null && eval "$(starship init bash)"

# shiori-shell: system info at the top of new terminals (config: ~/.config/fastfetch)
if [[ $- == *i* ]] && command -v fastfetch >/dev/null && [ -z "$TMUX" ] && [ "$TERM" != linux ]; then
    fastfetch
fi

export PATH=$PATH:/home/lebinho/.spicetify
