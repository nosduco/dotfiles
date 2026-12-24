return {
  defaults = { lazy = true },
  dev = { path = "~/projects", fallback = true },
  install = { colorscheme = { "catppuccin-mocha" } },

  ui = {
    icons = {
      ft = "",
      lazy = "󰂠 ",
      loaded = "",
      not_loaded = "",
    },
  },

  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "matchit",
        "netrwPlugin",
        "rplugin",
        "tarPlugin",
        "tutor",
        "zip",
      },
    },
  },
}
