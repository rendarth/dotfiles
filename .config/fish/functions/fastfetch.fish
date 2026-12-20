function fastfetch --wraps=fastfetch --description 'Two-column pretzel fastfetch layout'
    if test (count $argv) -eq 0
        python3 ~/.config/fastfetch/render.py
    else
        command fastfetch $argv
    end
end
