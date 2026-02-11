local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true
opt.numberwidth = 2

-- Indentation
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Appearance
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.showmode = false
opt.laststatus = 3
opt.fillchars = { eob = " " }

-- Split behavior
opt.splitbelow = true
opt.splitright = true

-- Clipboard (system clipboard)
opt.clipboard = "unnamedplus"

-- Undo persistence
opt.undofile = true
opt.undolevels = 10000

-- File handling
opt.backup = false
opt.writebackup = false
opt.swapfile = false

-- Timing
opt.updatetime = 250
opt.timeoutlen = 400

-- Mouse
opt.mouse = "a"

-- Completion
opt.completeopt = "menuone,noselect"

-- Disable unused providers
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0
