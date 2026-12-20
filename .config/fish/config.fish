if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# Hermes Agent command
fish_add_path "$HOME/.local/bin"

# Added by LM Studio CLI (lms)
set -gx PATH $PATH /home/pat/.lmstudio/bin
# End of LM Studio CLI section


# Added by Antigravity CLI installer
set -gx PATH "/home/pat/.local/bin" $PATH
# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

if status is-interactive
    starship init fish | source
end
