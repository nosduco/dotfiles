{
  config,
  osConfig,
  pkgs,
  ...
}:
{
  # neovim
  catppuccin.nvim.enable = false;
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    sideloadInitLua = true;
    initLua = ''vim.g.catppuccin_accent = "${config.catppuccin.accent}"'';
    extraPackages = with pkgs; [
      # lsp
      tofu-ls
      nixd
      vscode-langservers-extracted
      yaml-language-server
      tailwindcss-language-server
      graphql-language-service-cli
      dockerfile-language-server
      typescript_5
      # format
      markdownlint-cli
      nixfmt
      prettier
      ruff
      rustfmt
      stylua
      # lint
      actionlint
      codespell
      deadnix
      hadolint
      sqlfluff
      statix
      tfsec
      yamllint
      # treesitter
      gcc
      tree-sitter
      # dap
      vscode-js-debug
    ];
  };

  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${osConfig.programs.nh.flake}/config/nvim";

  programs.fish.shellAliases.svim = "sudo -E nvim";
}
