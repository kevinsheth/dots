typeset -U path
path=($HOME/.local/bin $HOME/go/bin /opt/homebrew/opt/openjdk@17/bin $path)
export JAVA_HOME=/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home

autoload -Uz compinit && compinit
eval "$(atuin init zsh)"
eval "$(starship init zsh)"

# This repo is public. Keep machine-only settings and secrets in ~/.zshrc.local.
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
