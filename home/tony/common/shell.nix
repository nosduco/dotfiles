{
  inputs,
  pkgs,
  lib,
  colors,
  ...
}:
let
  tmux-power = pkgs.tmuxPlugins.power-theme.overrideAttrs (_: {
    version = "unstable-2026-03-31";
    src = inputs.tmux-power;
  });
  image-buffer-to-path = pkgs.writeShellApplication {
    name = "image-buffer-to-path";
    runtimeInputs = [ pkgs.wl-clipboard ];
    text = ''
      types=$(wl-paste --list-types)
      if grep -q '^image/' <<<"$types"; then
        ext=$(grep -m1 '^image/' <<<"$types" | cut -d/ -f2 | cut -d';' -f1)
        file=$(mktemp --suffix=".''${ext}" /tmp/clip_XXXXXX)
        wl-paste > "$file"
        if [ -n "''${1:-}" ]; then scp -q "$file" "$1:$file"; fi
        printf '%q' "$file"
      else
        wl-paste --no-newline
      fi
    '';
  };
in
{
  # fish
  programs.fish = {
    enable = true;

    shellAliases = {
      bell = ''echo -e "\a"'';
    };

    interactiveShellInit = ''
      set fish_greeting
      fish_vi_key_bindings
    '';

    plugins = [
      {
        name = "tide";
        src = pkgs.fishPlugins.tide.src;
      }
      {
        name = "bang-bang";
        src = pkgs.fishPlugins.bang-bang.src;
      }
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
    ];
  };

  # eza
  programs.eza = {
    enable = true;
    icons = "auto";
    extraOptions = [ "--time-style=+%a %b %d %I:%M:%S %p %Y" ];
  };

  # fish functions
  xdg.configFile."fish/functions" = {
    source = ../../../config/fish/functions;
    recursive = true;
  };

  # zoxide
  programs.zoxide = {
    enable = true;
    options = [
      "--cmd"
      "cd"
    ];
  };

  # fzf
  programs.fzf = {
    enable = true;
    enableFishIntegration = false;
  };
  home.packages = with pkgs; [
    fd
    wl-clipboard
  ];

  # tmux
  catppuccin.tmux.enable = false;
  programs.tmux = {
    enable = true;
    shell = "${pkgs.fish}/bin/fish";
    shortcut = "a";
    keyMode = "vi";
    escapeTime = 0;
    baseIndex = 1;
    mouse = true;
    focusEvents = true;
    terminal = "tmux-256color";

    plugins = with pkgs.tmuxPlugins; [
      {
        plugin = tmux-power;
        extraConfig = ''
          set -g @tmux_power_theme '${colors.accent}'
          set -g @tmux_power_g0 '${colors.base}'
          set -g @tmux_power_g2 '${colors.mantle}'
          set -g @tmux_power_g3 '${colors.surface0}'
          set -g @tmux_power_g4 '${colors.text}'
          set -g window-status-current-style default
          set -g @tmux_power_left_a ' #h'
          set -g @tmux_power_left_b '''
          set -g @tmux_power_right_y ' %I:%M%p'
          set -g @tmux_power_right_z ' %m/%d/%y'
        '';
      }
      yank
      extrakto
      {
        plugin = fingers;
        extraConfig = "set -g @fingers-key f";
      }
    ];

    extraConfig = ''
      set -g extended-keys on
      set -g extended-keys-format csi-u

      bind r source-file ~/.config/tmux/tmux.conf \; display-message "tmux.conf reloaded"

      bind s split-window -v -c "#{pane_current_path}"
      bind i split-window -h -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"
      unbind '"'
      unbind %
      bind j choose-tree
      bind v copy-mode
      bind p paste-buffer
      bind -T copy-mode-vi Escape send-keys -X cancel
      bind -T copy-mode-vi s run-shell -b "${pkgs.tmuxPlugins.jump}/share/tmux-plugins/jump/scripts/tmux-jump.sh"

      is_fzf="ps -o state= -o comm= -t '#{pane_tty}' | grep -qE '^[^TXZ ]+ +\\.?fzf(-wrapped)?$'"
      is_herdr="ps -o state= -o comm= -t '#{pane_tty}' | grep -qE '^[^TXZ ]+ +\\.?herdr(-wrapped)?$'"
      bind -n C-h if -F "#{@pane-is-vim}" 'send-keys C-h' 'select-pane -L'
      bind -n C-j if -F "#{@pane-is-vim}" 'send-keys C-j' { if "$is_fzf" 'send-keys C-j' 'select-pane -D' }
      bind -n C-k if -F "#{@pane-is-vim}" 'send-keys C-k' { if "$is_fzf" 'send-keys C-k' 'select-pane -U' }
      bind -n C-l if -F "#{@pane-is-vim}" 'send-keys C-l' 'select-pane -R'
      bind -n 'C-\' if -F "#{@pane-is-vim}" "send-keys 'C-\\'" 'select-pane -l'
      bind -T copy-mode-vi C-h select-pane -L
      bind -T copy-mode-vi C-j select-pane -D
      bind -T copy-mode-vi C-k select-pane -U
      bind -T copy-mode-vi C-l select-pane -R
      bind -T copy-mode-vi 'C-\' select-pane -l
      bind C-l send-keys C-l
      bind -n M-h if -F "#{@pane-is-vim}" 'send-keys M-h' 'resize-pane -L 3'
      bind -n M-j if -F "#{@pane-is-vim}" 'send-keys M-j' 'resize-pane -D 3'
      bind -n M-k if -F "#{@pane-is-vim}" 'send-keys M-k' 'resize-pane -U 3'
      bind -n M-l if -F "#{@pane-is-vim}" 'send-keys M-l' 'resize-pane -R 3'
      bind -n C-v if -F "#{@pane-is-vim}" 'send-keys C-v' { if "$is_herdr" 'send-keys C-v' 'run-shell -b "${lib.getExe image-buffer-to-path} #{@ag_target} | tmux load-buffer -; tmux paste-buffer"' }
    '';
  };
}
