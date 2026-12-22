local M = {}

M.opts = {
  user_default_options = {
    RGB = true,
    RRGGBB = true,
    names = true,
    RRGGBBAA = true,
    AARRGGBB = true,
    rgb_fn = true,
    hsl_fn = true,
    css = true,
    css_fn = true,
    mode = "background",
    tailwind = false,
    sass = { enable = false, parsers = { "css" } },
    virtualtext = "■",
    always_update = false,
  },
}

return M
