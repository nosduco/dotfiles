local map = vim.keymap.set

-- Insert mode navigation
map("i", "<C-b>", "<ESC>^i", { desc = "Move to beginning of line" })
map("i", "<C-e>", "<End>", { desc = "Move to end of line" })
map("i", "<C-h>", "<Left>", { desc = "Move left" })
map("i", "<C-l>", "<Right>", { desc = "Move right" })
map("i", "<C-j>", "<Down>", { desc = "Move down" })
map("i", "<C-k>", "<Up>", { desc = "Move up" })

-- General
map("n", ";", ":", { desc = "Enter command mode" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear highlights" })
map("n", "<C-c>", "<cmd>%y+<CR>", { desc = "Copy whole file" })
map("n", "<C-q>", "<cmd> confirm q <CR>", { desc = "Quit with confirmation" })
map("n", "<C-s>", "<cmd> vsplit <CR>", { desc = "Create vertical split" })

-- Scrolling
map("n", "<C-u>", "<C-u>zz", { desc = "Page up (center screen)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Page down (center screen)" })

-- Toggle options
map("n", "<leader>n", "<cmd>set nu!<CR>", { desc = "Toggle line numbers" })
map("n", "<leader>rn", "<cmd>set rnu!<CR>", { desc = "Toggle relative numbers" })

-- Format
map({ "n", "x" }, "<leader>fm", function()
  require("conform").format()
end, { desc = "Format file" })

-- Diagnostics
map("n", "<leader>ds", vim.diagnostic.setloclist, { desc = "Diagnostic loclist" })
map("n", "<leader>lf", vim.diagnostic.open_float, { noremap = true, silent = true })

-- Window navigation (smart-splits)
map({ "n", "t" }, "<C-h>", function()
  require("smart-splits").move_cursor_left()
end, { desc = "Move focus to left pane" })
map({ "n", "t" }, "<C-j>", function()
  require("smart-splits").move_cursor_down()
end, { desc = "Move focus to below pane" })
map({ "n", "t" }, "<C-k>", function()
  require("smart-splits").move_cursor_up()
end, { desc = "Move focus to above pane" })
map({ "n", "t" }, "<C-l>", function()
  require("smart-splits").move_cursor_right()
end, { desc = "Move focus to right pane" })
map({ "n", "t" }, "<A-h>", function()
  require("smart-splits").resize_left()
end, { desc = "Resize pane to the left" })
map({ "n", "t" }, "<A-j>", function()
  require("smart-splits").resize_down()
end, { desc = "Resize pane downward" })
map({ "n", "t" }, "<A-k>", function()
  require("smart-splits").resize_up()
end, { desc = "Resize pane upward" })
map({ "n", "t" }, "<A-l>", function()
  require("smart-splits").resize_right()
end, { desc = "Resize pane to the right" })

-- Git
map("n", "<leader>df", "<cmd> DiffviewOpen <CR>", { desc = "View git diff interactively" })

-- Terminal
map("t", "<C-x>", "<C-\\><C-N>", { desc = "Exit terminal mode" })
map("t", "<Esc>", "<C-\\><C-N>", { desc = "Escape terminal mode" })

-- Line Manipulation
map("v", "J", ":m '>+1<CR>gv=gv", { remap = true, desc = "Move selected lines down" })
map("v", "K", ":m '<-2<CR>gv=gv", { remap = true, desc = "Move selected lines up" })

-- File System
map("n", "<C-n>", "<cmd> Oil <CR>", { desc = "Toggle file browser" })

-- Buffers
map("n", "<leader>b", "<cmd>enew<CR>", { desc = "New buffer" })
map("n", "<tab>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })
map("n", "<S-tab>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Previous buffer" })
map("n", "<leader>x", "<cmd>bdelete<CR>", { desc = "Close buffer" })

-- Tabs
map("n", "<leader>tn", "<cmd> tabnew <CR>", { desc = "Open new tab" })
for i = 1, 6 do
  local desc = "Go to tab #" .. i
  map("n", "<leader>t" .. i, i .. "gt", { desc = desc })
  map("n", "<C-a>" .. i, i .. "gt", { desc = desc })
  map("t", "<C-a>" .. i, "<C-\\><C-N>" .. i .. "gt", { desc = desc })
end

-- Multiplexer Navigation (Terminal splits)
map("n", "<C-a>i", "<cmd> vsplit | terminal <CR>", { desc = "Create terminal vertical split" })
map("n", "<C-a>s", "<cmd> split | terminal <CR>", { desc = "Create terminal horizontal split" })
map("n", "<C-a>c", "<cmd> tabnew | terminal <CR>", { desc = "Create new terminal tab" })
map("t", "<C-a>i", "<C-\\><C-N><cmd> vsplit | terminal<CR>", { desc = "Create terminal vertical split" })
map("t", "<C-a>s", "<C-\\><C-N><cmd> split | terminal<CR>", { desc = "Create terminal horizontal split" })
map("t", "<C-a>c", "<C-\\><C-N><cmd> tabnew | terminal<CR>", { desc = "Create new terminal tab" })

-- Comments (native gcc/gc, remapped to C-/)
map("n", "<C-_>", "gcc", { remap = true, desc = "Toggle comment under current line" })
map("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment under current line" })
map("v", "<C-_>", "gc", { remap = true, desc = "Toggle comments for selected lines" })
map("v", "<C-/>", "gc", { remap = true, desc = "Toggle comments for selected lines" })

-- WhichKey
map("n", "<leader>wK", "<cmd>WhichKey <CR>", { desc = "Show all keymaps" })
map("n", "<leader>wk", function()
  vim.cmd("WhichKey " .. vim.fn.input "WhichKey: ")
end, { desc = "Query keymaps" })

-- Debugging
map("n", "<leader>db", function()
  require("dapui").toggle()
end, { desc = "Toggle debugging UI" })
map("n", "<leader>dbp", function()
  require("dap").toggle_breakpoint()
end, { desc = "Toggle debugging breakpoint" })
map("n", "<leader>dbc", function()
  require("dap").continue()
end, { desc = "Debugger continue" })
map("n", "<leader>dbs", function()
  require("dap").step_into()
end, { desc = "Debugger step into" })
map("n", "<leader>dbr", function()
  require("dap").repl.open()
end, { desc = "Open debugger REPL" })

-- Testing
map("n", "<leader>tr", function()
  require("neotest").run.run()
end, { desc = "Run test under cursor" })
map("n", "<leader>ts", function()
  require("neotest").run.stop()
end, { desc = "Stop test under cursor" })
map("n", "<leader>td", function()
  require("neotest").run.run { strategy = "dap" }
end, { desc = "Debug test under cursor" })
map("n", "<leader>tt", function()
  require("neotest").summary.toggle()
end, { desc = "Toggle tests pane" })
map("n", "<leader>tc", function()
  require("neotest").output_panel.toggle()
end, { desc = "Toggle test output pane" })

-- Remote Development
map("n", "<leader>rc", "<cmd> RemoteSSHFSConnect <CR>", { desc = "Open remote SSHFS connection dialog" })

-- Find and Replace
map("n", "<leader>fr", "<cmd> GrugFar <CR>", { desc = "Find and replace" })

-- GitHub (Octo)
map("n", "<leader>gp", "<cmd> Octo pr list <CR>", { desc = "List pull requests" })
map("n", "<leader>gi", "<cmd> Octo issue list <CR>", { desc = "List issues" })
map("n", "<leader>gn", "<cmd> Octo notification list <CR>", { desc = "List notifications" })
map("n", "<leader>ga", function()
  if vim.bo.filetype == "octo" then
    vim.cmd "Octo pr checks"
  else
    vim.cmd "Octo run list"
  end
end, { desc = "View actions/CI checks" })
map("n", "<leader>gc", "<cmd> Octo pr create <CR>", { desc = "Create pull request" })
map("n", "<leader>gr", "<cmd> Octo review start <CR>", { desc = "Start/resume PR review" })
