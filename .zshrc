# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git zsh-autosuggestions zsh-syntax-highlighting zsh-vi-mode)

source $ZSH/oh-my-zsh.sh
source ~/.config/zsh/muse-ansi.zsh-theme

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# Aliases
alias dotfiles="/usr/bin/git --git-dir=$HOME/.dotfiles --work-tree=$HOME" 
alias ppcassets="cd $HOME/development/warppcs/client/assets/"
alias ppc="$HOME/development/warppcs/target/release/ppc_console"
alias loc="tokei"

# Add nvim to PATH
export PATH="$PATH:/opt/nvim/bin"

# sccache: kache's fallback for compiles kache passes through (cache.fallback in ~/.config/kache/config.toml)
export SCCACHE_CACHE_SIZE=40G

# Set editor
export EDITOR=nvim
export VISUAL=nvim

# pan do path
export PATH="$HOME/denteo/dental/script:$PATH"

# RTX version manager
eval "$(~/.local/bin/mise activate zsh)"

# mason path
export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"

# scripts path
path=("$HOME/scripts" "$HOME"/scripts/*(/N) $path)

# yazi shell wrapper
function yy() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# Open files with the default app, detached from the terminal
function open() {
	gio open "$@"
}

# Android SDK for the warppcs Android build (~/scripts/warppcs/bootstrap.sh)
if [ -d ~/Android/Sdk ]; then
	export ANDROID_HOME=~/Android/Sdk
	export ANDROID_NDK_HOME=$(ls -d ~/Android/Sdk/ndk/* 2>/dev/null | sort -V | tail -1)
	export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin"
fi

# Machine-local config and secrets, not tracked in dotfiles
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
