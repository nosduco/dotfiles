local o = vim.opt
local g = vim.g
local autocmd = vim.api.nvim_create_autocmd

-- Core options
o.laststatus = 3
o.showmode = false
o.splitkeep = "screen"
o.clipboard = "unnamedplus"
o.cursorline = true
o.cursorlineopt = "number"
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true
o.fillchars = { eob = " " }
o.mouse = "a"
o.number = true
o.relativenumber = true
o.numberwidth = 2
o.ruler = false
o.shortmess:append "sI"
o.signcolumn = "yes"
o.splitbelow = true
o.splitright = true
o.timeoutlen = 400
o.undofile = true
o.updatetime = 250
o.whichwrap:append "<>[]hl"

-- Auto resize panes when resizing nvim window
autocmd("VimResized", {
  pattern = "*",
  command = "tabdo wincmd =",
})

-- Neovim Terminal settings
autocmd("TermOpen", {
  pattern = "*",
  command = "startinsert",
})

autocmd({ "BufWinEnter", "WinEnter" }, {
  pattern = "term://*",
  command = "startinsert",
})

autocmd("TermClose", {
  pattern = "*",
  callback = function(event)
    if vim.v.event.status == 0 and vim.api.nvim_buf_is_valid(event.buf) then
      vim.api.nvim_buf_delete(event.buf, { force = true })
    end
  end,
})

-- Hide the command line
vim.o.cmdheight = 0

-- Set underscores as keyword for horizontal movement
vim.cmd "set iskeyword-=_"

-- Fix Terraform filetyping
g.filetype_tf = "terraform"
vim.filetype.add {
  extension = { tfstate = "json" },
  filename = { [".terraformrc"] = "hcl", ["terraform.rc"] = "hcl" },
  pattern = { [".*%.tfstate%.backup"] = "json" },
}

-- Conceal setting for Obsidian
vim.opt.conceallevel = 1

-- Keep cursor centered
vim.opt.scrolloff = 999

-- Snacks Picker highlights
autocmd("ColorScheme", {
  callback = function()
    local C = require("catppuccin.palettes").get_palette "mocha"
    local accent = C[vim.g.catppuccin_accent]
    vim.api.nvim_set_hl(0, "SnacksPickerMatch", { fg = accent, bold = true })
    vim.api.nvim_set_hl(0, "SnacksPickerPrompt", { fg = accent })
    vim.api.nvim_set_hl(0, "SnacksPickerDir", { fg = C.overlay1 })
    vim.api.nvim_set_hl(0, "SnacksPickerFile", { fg = C.text })
  end,
})

-- Search Options
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = "split"
