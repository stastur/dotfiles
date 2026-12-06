do -- options, remap
  vim.o.scrolloff = 8
  vim.o.hlsearch = true
  vim.o.incsearch = true
  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.clipboard = 'unnamedplus'
  vim.o.breakindent = true
  vim.o.laststatus = 3

  vim.o.list = true
  vim.o.listchars = "tab:··,lead:·,trail:·,space:·"

  -- Save undo history
  vim.o.swapfile = false
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or capital in search
  vim.o.ignorecase = true
  vim.o.smartcase = true

  vim.o.signcolumn = 'yes'

  vim.o.updatetime = 250
  vim.o.timeoutlen = 300

  vim.o.completeopt = 'menuone,noselect'
  vim.g.copilot_enabled = 0

  vim.o.tabstop = 4
  vim.o.softtabstop = 4
  vim.o.shiftwidth = 4
  vim.o.expandtab = true

  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  local set = vim.keymap.set

  set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })
  set('n', '<C-q>', '<C-w>q', { desc = 'Close current window' })
  set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down' })
  set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up' })
  set('n', '<M-j>', '<cmd>cnext<CR>zz', { desc = 'Next quickfix entry' })
  set('n', '<M-k>', '<cmd>cprev<CR>zz', { desc = 'Prev quickfix entry' })
  set("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
  set("n", "<Esc>", "<cmd>nohlsearch<CR>")
  set("t", "<Esc>", "<C-\\><C-n>", { silent = true })
end

local augroup = function(name)
  vim.api.nvim_create_augroup(name, { clear = true })
end
local autocmd = vim.api.nvim_create_autocmd

autocmd('TextYankPost', {
  group = augroup('yank_highlight'),
  pattern = '*',
  callback = function()
    vim.hl.on_yank()
  end,
})

autocmd('BufWritePre', {
  group = augroup('trim_whitespace'),
  pattern = '*',
  callback = function()
    local cursor = vim.api.nvim_win_get_cursor(0)
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.api.nvim_win_set_cursor(0, cursor)
  end
})


require("setup_lazy")
