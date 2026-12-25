if status is-interactive
    alias ls=lsd
    zoxide init fish | source
    fzf --fish | source
end
