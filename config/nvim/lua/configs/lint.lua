local lint = require "lint"

lint.linters.markdownlint.args = {
  "--stdin",
  "--disable",
  "MD013",
}

lint.linters_by_ft = {
  yaml = { "yamllint" },
  dockerfile = { "hadolint" },
  terraform = { "tfsec" },
  python = { "ruff" },
  sql = { "sqlfluff" },
  markdown = { "markdownlint" },
  nix = { "statix", "deadnix" },
}

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("lint", { clear = true }),
  callback = function(args)
    lint.try_lint()
    lint.try_lint "codespell"
    if vim.api.nvim_buf_get_name(args.buf):match "/%.github/workflows/[^/]+%.ya?ml$" then
      lint.try_lint "actionlint"
    end
  end,
})
