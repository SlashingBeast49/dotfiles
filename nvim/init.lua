-- =========================================================
--  Neovim config
--  Location:
--    Linux/macOS: ~/.config/nvim/init.lua
--    Windows:     ~\AppData\Local\nvim\init.lua
--  After saving, open nvim and run: :Lazy sync   (installs plugins)
-- =========================================================

-- ---------------- Basics ----------------
vim.g.mapleader = ' '
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4        -- PEP8-friendly indent
vim.opt.tabstop = 4
vim.opt.smartindent = true
vim.opt.termguicolors = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.clipboard = 'unnamedplus'

-- ---------------- Your custom commands ----------------
-- NOTE: Vim requires user-defined commands to start with an
-- uppercase letter, so we define :C / :Sq and then use
-- cnoreabbrev to let you type the lowercase versions you asked for.

-- :c <filename> -> create/open a file
vim.api.nvim_create_user_command('C', function(opts)
  vim.cmd('edit ' .. opts.args)
end, { nargs = 1 })

-- :sq -> save and quit
vim.api.nvim_create_user_command('Sq', function()
  vim.cmd('wq')
end, {})

vim.cmd([[
  cnoreabbrev c C
  cnoreabbrev sq Sq
]])

-- 'a' is already Insert mode by default in Vim/Neovim - no mapping needed.

-- ---------------- Other useful shortcuts ----------------
local map = vim.keymap.set

map('n', '<leader>w', ':w<CR>', { desc = 'Save file' })
map('n', '<leader>q', ':q<CR>', { desc = 'Quit' })
map('n', '<leader>e', ':Ex<CR>', { desc = 'Open file explorer (netrw)' })
map('n', '<C-h>', '<C-w>h', { desc = 'Move to left split' })
map('n', '<C-l>', '<C-w>l', { desc = 'Move to right split' })
map('n', '<C-j>', '<C-w>j', { desc = 'Move to split below' })
map('n', '<C-k>', '<C-w>k', { desc = 'Move to split above' })

-- Run current Python file in a terminal split
map('n', '<leader>r', function()
  vim.cmd('write')
  vim.cmd('split | terminal python3 ' .. vim.fn.expand('%'))
end, { desc = 'Run current Python file' })

-- ---------------- Plugin manager: lazy.nvim ----------------
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    'git', 'clone', '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({

  -- Colorscheme
  { 'folke/tokyonight.nvim', priority = 1000,
    config = function() vim.cmd('colorscheme tokyonight') end },

  -- File explorer / fuzzy finder
  { 'nvim-telescope/telescope.nvim', dependencies = { 'nvim-lua/plenary.nvim' },
    keys = {
      { '<leader>ff', '<cmd>Telescope find_files<cr>', desc = 'Find files' },
      { '<leader>fg', '<cmd>Telescope live_grep<cr>',  desc = 'Grep in project' },
    } },

  -- Treesitter parser manager
  -- NOTE: nvim-treesitter (the classic plugin) was archived by its maintainer
  -- in April 2026. Neovim 0.12+ has treesitter highlighting built in, but
  -- still needs something to install/manage parsers - this plugin does that.
  -- Requires: Neovim 0.12+, git, a C compiler (gcc/clang), and the
  -- `tree-sitter` CLI available on your PATH.
  { 'romus204/tree-sitter-manager.nvim',
    config = function()
      require('tree-sitter-manager').setup({
        ensure_installed = { 'python', 'lua', 'vim', 'json', 'markdown' },
        auto_install = true, -- install a parser automatically when you open a new filetype
        highlight = true,
      })
    end },

  -- LSP + auto install for Python (pyright)
  { 'neovim/nvim-lspconfig' },
  { 'williamboman/mason.nvim', config = true },
  { 'williamboman/mason-lspconfig.nvim',
    dependencies = { 'neovim/nvim-lspconfig', 'williamboman/mason.nvim' },
    config = function()
      -- Newer mason-lspconfig versions auto-enable installed servers via
      -- vim.lsp.enable() - no more manual setup_handlers() loop needed.
      require('mason-lspconfig').setup({
        ensure_installed = { 'pyright' },
      })
    end },

  -- Autocompletion
  { 'hrsh7th/nvim-cmp',
    dependencies = { 'hrsh7th/cmp-nvim-lsp', 'L3MON4D3/LuaSnip', 'saadparwaiz1/cmp_luasnip' },
    config = function()
      local cmp = require('cmp')
      cmp.setup({
        snippet = {
          expand = function(args) require('luasnip').lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ['<Tab>'] = cmp.mapping.select_next_item(),
          ['<S-Tab>'] = cmp.mapping.select_prev_item(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
        }),
        sources = { { name = 'nvim_lsp' }, { name = 'luasnip' } },
      })
    end },

  -- Auto-pairs for brackets/quotes
  { 'windwp/nvim-autopairs', config = true },

  -- Status line
  { 'nvim-lualine/lualine.nvim', config = true },

}, {})

-- ---------------- LSP keymaps (active once pyright attaches) ----------------
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local opts = { buffer = ev.buf }
    map('n', 'gd', vim.lsp.buf.definition, opts)
    map('n', 'K', vim.lsp.buf.hover, opts)
    map('n', '<leader>rn', vim.lsp.buf.rename, opts)
    map('n', '<leader>ca', vim.lsp.buf.code_action, opts)
    map('n', '<leader>d', vim.diagnostic.open_float, opts)
  end,
})

