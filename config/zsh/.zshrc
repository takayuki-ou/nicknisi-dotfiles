clear

########################################################
# Configuration
########################################################

# initialize autocomplete (the only compinit call; .zsh_functions uses compdef)
autoload -U compinit add-zsh-hook
# Rebuild the dump (with its security check) at most once a day; otherwise
# load it as-is with -C, which skips the slow scan of $fpath.
_zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"
_zcompdump_stale=( "$_zcompdump"(N.mh+24) )
if [[ ! -f "$_zcompdump" || -n "$_zcompdump_stale" ]]; then
  compinit
else
  compinit -C
fi
unset _zcompdump _zcompdump_stale

# helper functions + ZSH_RICH_UI flag (single terminal detection)
source "$ZDOTDIR/.zsh_functions"

prepend_path /usr/local/opt/grep/libexec/gnubin
prepend_path /usr/local/sbin
prepend_path $DOTFILES/bin
prepend_path $HOME/bin
prepend_path /opt/homebrew/opt/openjdk/bin

# display how long all tasks over 10 seconds take
export REPORTTIME=10
export KEYTIMEOUT=1              # 10ms delay for key sequences

setopt NO_BG_NICE
setopt NO_HUP                    # don't kill background jobs when the shell exits
setopt NO_LIST_BEEP
setopt LOCAL_OPTIONS
setopt LOCAL_TRAPS
setopt PROMPT_SUBST
setopt AUTO_CD                   # treat $dirpath as 'cd $dirpath'
setopt AUTO_PUSHD                # auto pushd after cd
setopt PUSHD_IGNORE_DUPS         # do not add the duplicate dirs to stack

# history
setopt EXTENDED_HISTORY          # write the history file in the ":start:elapsed;command" format.
setopt HIST_REDUCE_BLANKS        # remove superfluous blanks before recording entry.
setopt SHARE_HISTORY             # share history between all sessions.
setopt HIST_IGNORE_ALL_DUPS      # delete old recorded entry if new entry is a duplicate.

setopt COMPLETE_ALIASES

# make terminal command navigation sane again
# bindkey "^[[1;5C" forward-word                      # [Ctrl-right] - forward one word
# bindkey "^[[1;5D" backward-word                     # [Ctrl-left] - backward one word
# bindkey '^[^[[C' forward-word                       # [Ctrl-right] - forward one word
# bindkey '^[^[[D' backward-word                      # [Ctrl-left] - backward one word
# bindkey '^[[1;3D' beginning-of-line                 # [Alt-left] - beginning of line
# bindkey '^[[1;3C' end-of-line                       # [Alt-right] - end of line
# bindkey '^[[5D' beginning-of-line                   # [Alt-left] - beginning of line
# bindkey '^[[5C' end-of-line                         # [Alt-right] - end of line
bindkey '^?' backward-delete-char                   # [Backspace] - delete backward
if [[ "${terminfo[kdch1]}" != "" ]]; then
    bindkey "${terminfo[kdch1]}" delete-char        # [Delete] - delete forward
else
    bindkey "^[[3~" delete-char                     # [Delete] - delete forward
    bindkey "^[3;5~" delete-char
    bindkey "\e[3~" delete-char
fi
bindkey "^Y" vi-beginning-of-line
bindkey -M viins "^F" vi-forward-word               # [Ctrl-f] - move to next word
bindkey -M viins "^E" vi-add-eol                    # [Ctrl-e] - move to end of line
bindkey "^J" history-beginning-search-forward
bindkey "^K" history-beginning-search-backward

# matches case insensitive for lowercase
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# pasting with tabs doesn't perform completion
zstyle ':completion:*' insert-tab pending

# default to file completion
zstyle ':completion:*' completer _expand _complete _files _correct _approximate

zstyle ':completion:*' verbose yes
zstyle ':completion:*:descriptions' format '%B%d%b'
zstyle ':completion:*:messages' format '%d'
zstyle ':completion:*:warnings' format 'No matches for: %d'
zstyle ':completion:*' group-name ''


########################################################
# Plugin setup
########################################################

export ZPLUGDIR="$CACHEDIR/zsh/plugins"
[[ -d "$ZPLUGDIR" ]] || mkdir -p "$ZPLUGDIR"
# array containing plugin information (managed by zfetch)
typeset -A plugins

zfetch grigorii-zander/zsh-npm-scripts-autocomplete

if (( ZSH_RICH_UI )); then
    zfetch mafredri/zsh-async async.plugin.zsh
    zfetch zsh-users/zsh-autosuggestions
    zfetch Aloxaf/fzf-tab
fi

if [[ -x "$(command -v fnm)" ]]; then
    eval "$(fnm env --use-on-cd)"
fi

[[ -e ~/.terminfo ]] && export TERMINFO_DIRS=~/.terminfo:/usr/share/terminfo

########################################################
# Setup
########################################################
export FZF_TMUX_OPTS="-p 80%"
export FZF_DEFAULT_COMMAND='fd --type f'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--tmux 80% \
  --preview 'bat -n --color=always {}' \
  --preview-window right"
export FZF_ALT_C_COMMAND="fd --type d"
export FZF_ALT_C_OPTS="--tmux 80% \
  --preview 'tree -C {}' \
  --preview-window right"
export FZF_DEFAULT_OPTS="--color bg:-1,bg+:-1,fg:-1,fg+:#feffff,hl:#993f84,hl+:#d256b5,info:#676767,prompt:#676767,pointer:#676767"

if [ -f $HOME/.fzf.zsh ]; then
  source $HOME/.fzf.zsh
else
  source <(fzf --zsh)
fi

# add color to man pages
export MANROFFOPT='-c'
if (( ZSH_RICH_UI )); then
  export LESS_TERMCAP_mb=$(tput bold; tput setaf 2)
  export LESS_TERMCAP_md=$(tput bold; tput setaf 6)
  export LESS_TERMCAP_so=$(tput bold; tput setaf 3; tput setab 4)
  export LESS_TERMCAP_us=$(tput smul; tput bold; tput setaf 7)
else
  export LESS_TERMCAP_mb=$(tput setaf 2)
  export LESS_TERMCAP_md=$(tput setaf 6)
  export LESS_TERMCAP_so=$(tput setaf 3; tput setab 4)
  export LESS_TERMCAP_us=$(tput smul; tput setaf 7)
  if [[ -f "$XDG_CONFIG_HOME/git/nobold.gitconfig" ]]; then
    export GIT_CONFIG_COUNT=1
    export GIT_CONFIG_KEY_0=include.path
    export GIT_CONFIG_VALUE_0="$XDG_CONFIG_HOME/git/nobold.gitconfig"
  fi
  export EZA_COLORS="reset:di=34:ln=36:ex=32:fi=0:ur=33:uw=31:ux=32:ue=32:gr=33:gw=31:gx=32:tr=33:tw=31:tx=32:su=35:sf=35:xa=36:da=34:nb=32:nk=32:nm=33:ng=31:nt=31:ub=32:uk=32:um=33:ug=31:ut=31:sn=32:sb=32:uu=33:un=33:gu=33:gn=33:ga=32:gm=34:gd=31:gv=33:gt=35:gi=90:gc=31:hd=4:xx=90"
fi
export LESS_TERMCAP_me=$(tput sgr0)
export LESS_TERMCAP_se=$(tput rmso; tput sgr0)
export LESS_TERMCAP_ue=$(tput rmul; tput sgr0)
export LESS_TERMCAP_mr=$(tput rev)
export LESS_TERMCAP_mh=$(tput dim)

# prefer zoxide over z.sh
if [[ -x "$(command -v zoxide)" ]]; then
    eval "$(zoxide init zsh --hook pwd)"
else
  # source z.sh if it exists
  zpath="$(brew --prefix)/etc/profile.d/z.sh"
  if [ -f "$zpath" ]; then
      source "$zpath"
  fi
fi

# If a ~/.zshrc.local exists, source it
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
# If a ~/.localrc zshrc exists, source it
[[ -a ~/.localrc ]] && source ~/.localrc

# look for all .zsh files and source them
for file in "$ZDOTDIR/.zsh_prompt" "$ZDOTDIR/.zsh_aliases"; do
    if [ -f $file ]; then
        source $file
    fi
done

# zsh-syntax-highlighting must be sourced after all widgets/plugins
if (( ZSH_RICH_UI )); then
    zfetch zsh-users/zsh-syntax-highlighting
fi

# show directory info when cd
chpwd() {
  if [[ $(pwd) == $HOME ]]; then
    clear
  else
    ll
  fi
}

autoload chpwd
