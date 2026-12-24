local M = {}

M.opts = {
  keymaps = {
    ["<C-s>"] = "actions.select_vsplit",
    ["<C-i>"] = "actions.select_split",
    ["<C-l>"] = false,
    ["<C-h>"] = false,
    ["r"] = "actions.refresh",
    ["p"] = "actions.preview",
    ["x"] = "actions.open_external",
    ["<C-q>"] = "actions.close",
  },
  view_options = {
    show_hidden = true,
  },
  float = {
    padding = 9,
  },
  delete_to_trash = true,
}

return M
