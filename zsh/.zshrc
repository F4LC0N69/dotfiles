if [[ -f "/opt/homebrew/bin/brew" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

#set zinit and plugins directory
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

if [ ! -d $ZINIT_HOME ]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

#Source/load zinit
source "$ZINIT_HOME/zinit.zsh"

#load starship
eval "$(starship init zsh)"

#zinit plugins
zinit wait lucid for \
 atinit"ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay" \
    zdharma-continuum/fast-syntax-highlighting \
 blockf \
    zsh-users/zsh-completions \
 atload"!_zsh_autosuggest_start" \
    zsh-users/zsh-autosuggestions

zinit load zsh-users/zsh-history-substring-search
zinit light Aloxaf/fzf-tab
zinit ice lucid nocompile
zinit load MenkeTechnologies/zsh-cargo-completion

#oh-my-zsh-plugins
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::command-not-found


fpath+="$HOME/dotfiles/completions"

autoload -Uz compinit && compinit -C
zinit cdreplay -q

#HISTORY
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups
setopt autocd
setopt interactivecomments

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# set -o vi

#Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:*' use-fzf-default-opts yes #If something breaks this is probably why.

#shell integrations
eval "$(fzf --zsh)"
eval "$(zoxide init zsh)"
eval "$(fnm env --use-on-cd)"

#Aliases
alias l='eza -lh --icons=auto'
alias ld='eza -lhD --icons=auto'
alias ll='eza -lha --icons=auto --sort=name --group-directories-first'
alias ls='eza -1 --icons=auto'
alias lt='eza --icons=auto --tree'
alias cls='pyroclear'
 
alias upd='brew update'
alias upg='brew upgrade'
alias upgg='update-all'
alias i='brew install'
alias c='pyroclear'
alias clean='brew cleanup --prune=all'
alias q='exit'
alias cd='z' 
alias cat='bat'
alias v='nvim'
alias vv='NVIM_APPNAME=mynvim nvim'
alias rr='cargo run'
alias ff='nvim $(fzf --preview="bat --theme=Catppuccin\ Mocha --color=always {}")'
alias icat='kitty +kitten icat'
alias dots='cd $HOME/dotfiles'
alias cn='cargo new'
alias dx='$HOME/.cargo/bin/dx'
alias m='musicdl'
alias love='/Applications/love.app/Contents/MacOS/love'
alias bs='brewselect'
#copyfile refuses to work for some reason
function copyfile {
  emulate -L zsh

  if [[ -z "$1" ]]; then
    echo "Usage: copyfile <file>"
    return 1
  fi

  if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Error: '$1' is not a valid or readable file."
    return 1
  fi

  # Uses raw file redirection to bypass aliases and copy clean data
  pbcopy < "$1"
  
  # Outputs confirmation with the filename bolded
  echo ${(%):-"%B$1%b copied to clipboard."}
}
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

function codesnap() {
    if [ -z "$1" ]; then
        echo "Error: No file specified. Usage: codesnap <path/to/file>"
        return 1
    fi

    local home="${HOME}"
    local timestamp=$(date "+%Y-%m-%d_%H-%M-%S")
    local output="${home}/Pictures/Codesnaps/snap_${timestamp}.png"
    local title=$(basename "$1")

    mkdir -p "${home}/Pictures/Codesnaps"

    # Run silicon writing strictly to the file output (-o) without -c
    silicon "$1" \
        --font "CaskaydiaCove Nerd Font" \
        --theme "${home}/.config/bat/themes/catppuccin-mocha.tmtheme" \
        --background "#1e1e2e" \
        --window-title "$title" \
        --shadow-blur-radius 30 \
        --shadow-color "#00000070" \
        --shadow-offset-y 10 \
        -o "$output"

    # Manually pipe the saved image file into the macOS clipboard using AppleScript
    osascript -e "set the clipboard to (read (POSIX file \"$output\") as JPEG picture)"
    
    echo "Saved to $output and copied to clipboard!"
}
function linuxplease() {
  local name="${1:-debian}"
  limactl shell "$name"
  limactl stop "$name"
}
#path setup
path=(
  $path #Keep existing path entry
  $HOME/dotfiles/scripts
  $HOME/.local/bin
  $HOME/.cargo/bin
  /opt/homebrew/opt/openjdk/bin
  /opt/homebrew/Caskroom/flutter/3.29.3/flutter/bin
  /opt/homebrew/opt/imagemagick-full/bin
  $HOME/cmdline-tools/bin
  /opt/homebrew/opt/rustup/bin
  $HOME/.spicetify
  $HOME/.config/emacs/bin
  /usr/local/bin

  )

# Remove non-existent and duplicate entries
typeset -U path
path=($^path(N-/))

#Export basically everything
export path
export BAT_THEME="Catppuccin Mocha"
export FZF_DEFAULT_OPTS=" \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a \
--multi"
export MANPAGER="sh -c 'sed -u -e \"s/\\x1B\[[0-9;]*m//g; s/.\\x08//g\" | bat -p -lman'"
export CPPFLAGS="-I/opt/homebrew/opt/openjdk/include"
export ANDROID_NDK_HOME="/opt/homebrew/share/android-ndk"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

##export NVM_DIR="$HOME/.nvm"
export EZA_CONFIG_DIR="$HOME/.config/eza"
export EDITOR="nvim"
export XDG_CONFIG_HOME="$HOME/.config"

##[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
##[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion

chpwd() ls
##pokemon-go-colorscripts on terminal startup
if [[ -o interactive ]] && [[ -z "$NVIM$TMUX" ]] && [[ $TERM_PROGRAM != "ghostty" ]] && [[ $TERM_PROGRAM != "vscode" ]]; then
pokemon-go-colorscripts -r --no-title
fi

