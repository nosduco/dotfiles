-- LSP keymaps
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, desc = desc })
    end
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
    map("n", "<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
    map("n", "<leader>ra", vim.lsp.buf.rename, "Rename symbol")
    map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "gr", vim.lsp.buf.references, "Show references")
    map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, "Add workspace folder")
    map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")
    map("n", "<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, "List workspace folders")
  end,
})

-- Configure diagnostic display
vim.diagnostic.config {
  virtual_text = { prefix = "" },
  float = { border = "single" },
}

-- Servers with default config
vim.lsp.enable { "html", "cssls", "graphql", "dockerls", "tailwindcss", "eslint" }

-- Lua LSP
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        library = {
          vim.fn.expand "$VIMRUNTIME/lua",
          vim.fn.stdpath "data" .. "/lazy/lazy.nvim/lua/lazy",
          "${3rd}/luv/library",
        },
      },
    },
  },
})
vim.lsp.enable "lua_ls"

-- TypeScript (uses typescript-tools plugin)
require("typescript-tools").setup {}

-- OpenTofu
vim.lsp.enable "tofu_ls"

-- Nix
vim.lsp.config("nixd", {
  settings = {
    nixd = {
      options = {
        nixos = { expr = '(builtins.getFlake "/home/tony/.dotfiles").nixosConfigurations.nighthawk.options' },
        home_manager = {
          expr = '(builtins.getFlake "/home/tony/.dotfiles").nixosConfigurations.nighthawk.options.home-manager.users.type.getSubOptions []',
        },
      },
    },
  },
})
vim.lsp.enable "nixd"

-- Rust (rustaceanvim handles LSP automatically, no setup needed here)

-- JSON
vim.lsp.config("jsonls", {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})
vim.lsp.enable "jsonls"

-- YAML
vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemaStore = {
        enable = false,
        url = "",
      },
      schemas = require("schemastore").yaml.schemas(),
    },
  },
})
vim.lsp.enable "yamlls"

-- Python
vim.lsp.enable "pyright"
