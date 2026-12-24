local node = { "prettier" }

require("conform").setup {
  formatters_by_ft = {
    typescript = node,
    javascript = node,
    javascriptreact = node,
    typescriptreact = node,
    rust = { "rustfmt" },
    terraform = { "tofu_fmt" },
    lua = { "stylua" },
    python = { "ruff_fix", "ruff_format" },
    markdown = { "markdownlint" },
    nix = { "nixfmt" },
  },
  default_format_opts = { lsp_format = "fallback" },
  format_after_save = {},
}
