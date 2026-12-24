vim.g.mapleader = " "

-- Options
vim.o.number = true
vim.o.expandtab = true
vim.o.cursorline = true
vim.o.list = true
vim.o.smartindent = true
vim.o.clipboard = "unnamedplus"
vim.o.background = "light"
vim.o.termguicolors = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.undofile = true
vim.o.signcolumn = "yes:1"
vim.o.scrolloff = 8
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.cmdheight = 0
vim.o.showmode = false
vim.o.mouse = ""
vim.o.confirm = true
vim.o.winborder = "double"
vim.o.inccommand = "split"

-- White background, dark text
vim.api.nvim_set_hl(0, "Normal", { fg = "#333333", bg = "#ffffff" })

-- Plugins
vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/hrsh7th/nvim-cmp",
  "https://github.com/hrsh7th/cmp-nvim-lsp",
  "https://github.com/hrsh7th/cmp-buffer",
  "https://github.com/hrsh7th/cmp-path",
  "https://github.com/goolord/alpha-nvim",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

require("telescope").setup()
require("gitsigns").setup()
require("which-key").setup()
require("lualine").setup({
  options = { icons_enabled = false, component_separators = "|", section_separators = "" },
})

-- Completion
local cmp = require("cmp")
cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = false }),
  }),
  sources = cmp.config.sources(
    { { name = "nvim_lsp" }, { name = "path" } },
    { { name = "buffer" } }
  ),
})
vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })

-- Keymaps
local keymap = vim.keymap.set
keymap({ "n", "v" }, "<Space>", "<Nop>")
keymap({ "n", "i", "v" }, "<C-s>", "<cmd>write<cr>", { desc = "Save file" })
keymap("n", "<leader>f", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
keymap("n", "<leader>h", "<cmd>nohlsearch<cr>", { desc = "Clear highlight" })
keymap("v", "p", '"_dP')
keymap("v", "<", "<gv")
keymap("v", ">", ">gv")
keymap("n", "<leader>/", "gcc", { remap = true, desc = "Toggle comment" })
keymap("x", "<leader>/", "gc", { remap = true, desc = "Toggle comment" })

-- Autocommands
local grp = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = grp,
  callback = function()
    vim.hl.on_yank({ higroup = "Visual", timeout = 200 })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = grp,
  pattern = { "qf", "help", "man" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    keymap("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = grp,
  pattern = { "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = grp,
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = grp,
  callback = function()
    if vim.fn.mode() ~= "c" and vim.bo.buftype == "" then
      vim.cmd("silent! checktime")
    end
  end,
})

-- Start screen
local dashboard = require("alpha.themes.dashboard")

dashboard.section.header.val = { "By the will of the city" }
dashboard.section.header.opts.hl = "Normal"

local function button(key, label, command)
  local b = dashboard.button(key, ">" .. label, command)
  b.opts.width = 42
  return b
end

dashboard.section.buttons.val = {
  button("f", "find file", "<cmd>Telescope find_files<cr>"),
  button("p", "find project", "<cmd>Telescope find_files cwd=~/projects<cr>"),
  button("s", "scratchpad", "<cmd>enew | setlocal buftype=nofile<cr>"),
  button("d", "todo", "<cmd>edit ~/todo.md<cr>"),
  button("r", "recent files", "<cmd>Telescope oldfiles<cr>"),
  button("c", "config", "<cmd>edit $MYVIMRC<cr>"),
  button("t", "live grep", "<cmd>Telescope live_grep<cr>"),
  button("q", "quit", "<cmd>qa<cr>"),
}
dashboard.section.buttons.opts.spacing = 0
dashboard.section.footer.val = ""

vim.api.nvim_create_autocmd("User", {
  group = grp,
  pattern = "AlphaReady",
  callback = function()
    vim.o.laststatus = 0
    vim.api.nvim_create_autocmd("BufUnload", {
      buffer = 0,
      once = true,
      callback = function() vim.o.laststatus = 2 end,
    })
  end,
})

require("alpha").setup(dashboard.config)

-- Indent guides
vim.pack.add({ "https://github.com/lukas-reineke/indent-blankline.nvim" })
require("ibl").setup({ scope = { enabled = false } })

-- Detailed status line
require("lualine").setup({
  options = {
    icons_enabled = false,
    component_separators = "|",
    section_separators = "",
    globalstatus = true,
    disabled_filetypes = { statusline = { "alpha" } },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = { "buffers" },
    lualine_x = {},
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

-- C++ language support
vim.lsp.enable("clangd")

-- Make the cursor easy to find
vim.o.cursorline = true
vim.o.cursorcolumn = true

vim.api.nvim_set_hl(0, "CursorLine", { bg = "#fff1a8" })
vim.api.nvim_set_hl(0, "CursorColumn", { bg = "#fff1a8" })
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#d00000", bold = true })
vim.api.nvim_set_hl(0, "Cursor", { fg = "#ffffff", bg = "#d00000" })

vim.o.guicursor = "n-v-c:block-Cursor,i-ci:ver30-Cursor,r-cr:hor20-Cursor"
  .. ",a:blinkwait500-blinkon500-blinkoff500"

-- Switch splits with h j k l
vim.keymap.set("n", "h", "<C-w>h", { desc = "Go to left split" })
vim.keymap.set("n", "j", "<C-w>j", { desc = "Go to lower split" })
vim.keymap.set("n", "k", "<C-w>k", { desc = "Go to upper split" })
vim.keymap.set("n", "l", "<C-w>l", { desc = "Go to right split" })
