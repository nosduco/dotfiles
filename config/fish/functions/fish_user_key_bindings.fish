function fish_user_key_bindings
    # Ctrl-E - Vim
    bind \ce --mode default 'command vim' repaint
    bind \ce --mode insert 'command vim' repaint

    # Ctrl-F - Files
    bind \cf --mode default fs repaint
    bind \cf --mode insert fs repaint

    # p in normal mode pastes from system clipboard
    if set -q WAYLAND_DISPLAY
        bind --mode default p 'commandline -i (wl-paste --no-newline)'
    end
end
