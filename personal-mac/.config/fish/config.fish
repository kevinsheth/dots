fish_add_path /opt/homebrew/bin /opt/homebrew/sbin
fish_add_path ~/go/bin
fish_add_path ~/.local/bin
fish_add_path ~/bin

if status is-interactive
    if command -q atuin
        atuin init fish | source
    end
    if command -q try
        try init fish ~/Projects/tries | source
    end
end
