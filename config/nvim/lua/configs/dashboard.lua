local M = {}

M.pick_dir = function(name)
  Snacks.picker.pick("files", {
    cmd = "fd",
    args = { "--type", "d", "--max-depth", "1" },
    dirs = { vim.fn.expand "$HOME" .. "/" .. name },
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.cmd("cd " .. item.file)
        Snacks.picker.files()
      end
    end,
  })
end

M.opts = {
  shortcut_type = "number",
  config = {
    -- dashboard-nvim string.dumps the actions, so they cannot use upvalues
    shortcut = {
      {
        desc = "󰱼 Find Files",
        group = "@function",
        action = function() Snacks.picker.files() end,
        key = "f",
      },
      {
        desc = " Daily Note",
        group = "@type",
        action = function()
          vim.api.nvim_command ":Obsidian today"
        end,
        key = "N",
      },
      {
        desc = " Note",
        group = "@type",
        action = function()
          local datetime = os.date "%Y-%m-%d-%I-%M%p"
          vim.api.nvim_command(":Obsidian new " .. datetime)
        end,
        key = "n",
      },
      {
        desc = " Projects",
        group = "@string",
        action = function()
          require("configs.dashboard").pick_dir "projects"
        end,
        key = "p",
      },
      {
        desc = " Work",
        group = "@file",
        action = function()
          require("configs.dashboard").pick_dir "work"
        end,
        key = "w",
      },
      {
        desc = " dotfiles",
        group = "Number",
        action = function()
          Snacks.picker.files { dirs = { vim.fn.expand "$HOME" .. "/.dotfiles" } }
        end,
        key = "d",
      },
      {
        desc = "󰇚 Update",
        group = "@annotation",
        action = function()
          vim.api.nvim_command ":Lazy update"
        end,
        key = "u",
      },
      {
        desc = "󰩈 Quit",
        group = "@diagnostic",
        action = function()
          vim.cmd "q!"
        end,
        key = "q",
      },
    },
    packages = { enable = false },
    footer = {},
  },
}

M.generate_header = function()
  local header = {
    "",
    " ████████╗ ██████╗ ███╗   ██╗██╗   ██╗██████╗ ██╗   ██╗    ██████╗ ██████╗ ",
    " ╚══██╔══╝██╔═══██╗████╗  ██║╚██╗ ██╔╝██╔══██╗██║   ██║   ██╔════╝██╔═══██╗ ",
    "    ██║   ██║   ██║██╔██╗ ██║ ╚████╔╝ ██║  ██║██║   ██║   ██║     ██║   ██║ ",
    "    ██║   ██║   ██║██║╚██╗██║  ╚██╔╝  ██║  ██║██║   ██║   ██║     ██║   ██║ ",
    "    ██║   ╚██████╔╝██║ ╚████║   ██║   ██████╔╝╚██████╔╝██╗╚██████╗╚██████╔╝ ",
    "    ╚═╝    ╚═════╝ ╚═╝  ╚═══╝   ╚═╝   ╚═════╝  ╚═════╝ ╚═╝ ╚═════╝ ╚═════╝  ",
    "",
  }

  table.insert(header, os.date "%A, %B %e, %Y")
  table.insert(header, "")
  return header
end

return M
