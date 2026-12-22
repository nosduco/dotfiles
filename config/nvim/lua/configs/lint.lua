local present, lint = pcall(require, "lint")

if not present then
  return
end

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

local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter", "InsertLeave" }, {
  group = lint_augroup,
  callback = function(args)
    lint.try_lint()
    lint.try_lint "codespell"
    if vim.api.nvim_buf_get_name(args.buf):match "/%.github/workflows/[^/]+%.ya?ml$" then
      lint.try_lint "actionlint"
    end
  end,
})
