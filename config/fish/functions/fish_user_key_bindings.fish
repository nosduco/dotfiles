function fish_user_key_bindings
    # Ctrl-E - Vim
    bind \ce --mode default open_vim
    bind \ce --mode insert open_vim

    # Ctrl-F - Files
    bind \cf --mode default fs repaint
    bind \cf --mode insert fs repaint

    # p in normal mode pastes from system clipboard
    bind --mode default p 'commandline -i (wl-paste --no-newline)'
end
