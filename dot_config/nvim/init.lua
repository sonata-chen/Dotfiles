-- =======================================
-- Setup vim.pack Plugin Manager
-- =======================================

-- Set <space> as the leader key
-- Must happen before plugins are required (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.api.nvim_create_autocmd('PackChanged', { callback = function(ev)
  local name, kind = ev.data.spec.name, ev.data.kind
  if name == 'nvim-treesitter' and kind == 'update' then
    if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
    vim.cmd('TSUpdate')
  end
end })

vim.pack.add({
  'https://codeberg.org/andyg/leap.nvim.git',

  'https://github.com/tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically
  'https://github.com/nvim-tree/nvim-web-devicons', -- icons

  'https://github.com/folke/which-key.nvim', -- Useful plugin to show you pending keybinds.

  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/esmuellert/codediff.nvim',
  'https://github.com/neogitorg/neogit',

  'https://github.com/nvim-mini/mini.ai',
  'https://github.com/windwp/nvim-autopairs',
  'https://github.com/stevearc/oil.nvim',
  'https://github.com/ibhagwan/fzf-lua',

  'https://github.com/nvim-lualine/lualine.nvim',
  'https://github.com/lukas-reineke/indent-blankline.nvim',
  'https://github.com/Bekaboo/dropbar.nvim',
  'https://github.com/miikanissi/modus-themes.nvim',

  'https://github.com/notjedi/nvim-rooter.lua',

  'https://github.com/neovim/nvim-lspconfig',
  { src =
  'https://github.com/saghen/blink.cmp', version = vim.version.range('1') },
  'https://github.com/rafamadriz/friendly-snippets',
  'https://github.com/j-hui/fidget.nvim',
  'https://github.com/folke/lazydev.nvim',
  'https://github.com/p00f/clangd_extensions.nvim',

  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',

})

-- =======================================
-- UI, Colorscheme
-- =======================================
local enable_modus_theme = function()
  local diff_text_fg = '#f7f788'
  local diff_text_bg = '#5d580b'

  require('modus-themes').setup {
    on_highlights = function(highlight, _)
      highlight.DiffText = { fg = diff_text_fg, bg = diff_text_bg }
    end,
    on_colors = function(_) end,
  }

  vim.cmd.colorscheme('modus_vivendi')
end

vim.opt.termguicolors = true
vim.opt.background = 'dark'
enable_modus_theme()

-- =======================================
-- UI, Pickers, Explorer
-- =======================================
require('oil').setup()
require('fzf-lua').setup {
  "default",
  winopts = {
    fullscreen = true,
    preview = {
      vertical = "up:45%",
      layout = "horizontal",
    },
  },
  fzf_colors = true,
}
require("fzf-lua").register_ui_select()

-- =======================================
-- UI, Accessibility
-- =======================================

-- line numbers
vim.wo.number = true
vim.wo.relativenumber = true

-- characters to show tabs and trailing blanks
vim.opt.list = true
vim.o.fillchars = 'eob: ,fold:╌'
vim.o.foldtext = ''
vim.o.listchars = 'extends:…,nbsp:␣,precedes:…,tab:> ,trail:·'

-- Because a statusline plugin is being used, we don't need this option.
vim.opt.showmode = false
vim.wo.signcolumn = 'yes'

-- vim.opt.colorcolumn = '100'
vim.opt.breakindent = true
vim.opt.cursorline = true


require('which-key').setup()
require('fidget').setup({})
require('ibl').setup {
  indent = { char = '│' }, --  ▏ ┊
}
require('lualine').setup {
  options = {
    icons_enabled = false,
    theme = 'auto',
    component_separators = '|',
    section_separators = '',
    globalstatus = true,
  }
}

-- Highlight on yank
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.highlight.on_yank()
  end,
  group = highlight_group,
  pattern = '*',
})

-- =======================================
-- UI, Folding
-- =======================================

-- Setting the context to a very large number disables folding.
vim.opt.diffopt:append 'followwrap,vertical,context:99'


-- enable treesitter folding module
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('local/TreesitterFold', { clear = true }),
  callback = function()
    if not pcall(vim.treesitter.start) then
      return
    end

    local winid = vim.api.nvim_get_current_win()
    vim.wo[winid][0].foldmethod = 'expr'
    vim.wo[winid][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.wo[winid][0].foldenable = false -- Disable folding at startup.
  end,
})

-- =======================================
-- Editing
-- =======================================

-- tabs
vim.opt.tabstop = 8 -- Number of spaces that a <Tab> in the file counts for.
vim.opt.softtabstop = 4 -- When zero the 'tabstop' value will be used.
vim.opt.shiftwidth = 4 -- When zero the 'tabstop' value will be used.
vim.opt.expandtab = true -- In Insert mode: Use the appropriate number of spaces to insert a <Tab>.

vim.o.formatoptions = 'rqnl1j'-- Improve comment editing

require('mini.ai').setup()
require('nvim-autopairs').setup()

-- Don't auto-wrap comments and don't insert comment leader after hitting 'o'.
-- Do on `FileType` to always override these changes from filetype plugins.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('local/FormatOptions', { clear = true }),
  callback = function()
    vim.cmd('setlocal formatoptions-=c formatoptions-=o')
  end,
  desc = "Proper 'formatoptions'",
})

-- =======================================
-- Editing, Completion
-- =======================================

-- Set completeopt to have a better completion experience.
vim.opt.completeopt = { 'menuone', 'noinsert', 'noselect', 'fuzzy' }

-- Avoid showing extra message when using completion.
vim.opt.shortmess:append('c')

require("blink.cmp").setup {
  -- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
  -- 'super-tab' for mappings similar to vscode (tab to accept)
  -- 'enter' for enter to accept
  -- 'none' for no mappings
  --
  -- All presets have the following mappings:
  -- C-space: Open menu or open docs if already open
  -- C-n/C-p or Up/Down: Select next/previous item
  -- C-e: Hide menu
  -- C-k: Toggle signature help (if signature.enabled = true)
  --
  -- See :h blink-cmp-config-keymap for defining your own keymap
  keymap = { preset = 'default' },

  appearance = {
    -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
    -- Adjusts spacing to ensure icons are aligned
    nerd_font_variant = 'mono',
  },

  -- (Default) Only show the documentation popup when manually triggered
  completion = {
    documentation = { auto_show = false, window = { border = 'single' } },
    menu = { border = 'single' },
  },

  -- Default list of enabled providers defined so that you can extend it
  -- elsewhere in your config, without redefining it, due to `opts_extend`
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },

  -- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
  -- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
  -- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
  --
  -- See the fuzzy documentation for more information
  fuzzy = { implementation = 'prefer_rust_with_warning' },

  signature = { enabled = true, window = { border = 'single' } },
}

-- =======================================
-- LSP
-- =======================================
require('lazydev').setup {
  library = {
    -- See the configuration section for more details
    -- Load luvit types when the `vim.uv` word is found
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
  },
}

local setup_lsp = function()
  vim.lsp.enable('lua_ls')
  vim.lsp.enable('basedpyright')
  vim.lsp.enable('ruff')
  vim.lsp.enable('clangd')
  vim.lsp.enable('rust_analyzer')

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      -- The following two autocommands are used to highlight references of the
      -- word under your cursor when your cursor rests there for a little while.
      --
      -- When you move your cursor, the highlights will be cleared (the second autocommand).
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client.server_capabilities.documentHighlightProvider then
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          callback = vim.lsp.buf.clear_references,
        })
      end


      -- diagnostic for LSP
      local namespace = vim.lsp.diagnostic.get_namespace(event.data.client_id)
      vim.diagnostic.config({
        underline = true,
        virtual_text = false,
        virtual_lines =  {
          current_line = true,
        },
        signs = true,
        update_in_insert = false,
      }, namespace)
    end,
  })
end
setup_lsp()

-- =======================================
-- Treesitter
-- =======================================

-- Disable entire built-in ftplugin mappings to avoid conflicts.
-- See https://github.com/neovim/neovim/tree/master/runtime/ftplugin for built-in ftplugins.
vim.g.no_plugin_maps = true
local setup_treesitter = function()
  require('nvim-treesitter').setup {
    -- Directory to install parsers and queries to (prepended to `runtimepath` to have priority)
    install_dir = vim.fn.stdpath('data') .. '/site'
  }
  require('nvim-treesitter').install { 'c', 'cpp', 'go', 'lua', 'python', 'rust', 'fish', 'bash', 'vimdoc', 'vim' }

  require("nvim-treesitter-textobjects").setup {
    select = {
      -- Automatically jump forward to textobj, similar to targets.vim
      lookahead = true,
      -- You can choose the select mode (default is charwise 'v')
      --
      -- Can also be a function which gets passed a table with the keys
      -- * query_string: eg '@function.inner'
      -- * method: eg 'v' or 'o'
      -- and should return the mode ('v', 'V', or '<c-v>') or a table
      -- mapping query_strings to modes.
      selection_modes = {
        ['@parameter.outer'] = 'v', -- charwise
        ['@function.outer'] = 'V', -- linewise
        ['@class.outer'] = '<c-v>', -- blockwise
      },
    },
    -- If you set this to `true` (default is `false`) then any textobject is
    -- extended to include preceding or succeeding whitespace. Succeeding
    -- whitespace has priority in order to act similarly to eg the built-in
    -- `ap`.
    --
    -- Can also be a function which gets passed a table with the keys
    -- * query_string: eg '@function.inner'
    -- * selection_mode: eg 'v'
    -- and should return true of false
    include_surrounding_whitespace = false,
  }
end
setup_treesitter()

-- =======================================
-- VCS, Git, Diff
-- =======================================
require('gitsigns').setup {
  signs = {
    add = { text = '┃' },
    change = { text = '┃' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
    untracked = { text = '┆' },
  },
  signs_staged = {
    add = { text = '┃' },
    change = { text = '┃' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
    untracked = { text = '┆' },
  },
  signs_staged_enable = true,
  signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
  numhl = false, -- Toggle with `:Gitsigns toggle_numhl`
  linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
  word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
  watch_gitdir = {
    follow_files = true,
  },
  auto_attach = true,
  attach_to_untracked = false,
  current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
  current_line_blame_opts = {
    virt_text = true,
    virt_text_pos = 'eol', -- 'eol' | 'overlay' | 'right_align'
    delay = 1000,
    ignore_whitespace = false,
    virt_text_priority = 100,
  },
  current_line_blame_formatter = '<author>, <author_time:%Y-%m-%d> - <summary>',
  sign_priority = 6,
  update_debounce = 100,
  status_formatter = nil, -- Use default
  max_file_length = 40000, -- Disable if file is longer than this (in lines)
  preview_config = {
    -- Options passed to nvim_open_win
    border = 'single',
    style = 'minimal',
    relative = 'cursor',
    row = 0,
    col = 1,
  },
  on_attach = function(bufnr)
    local gitsigns = require('gitsigns')

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    -- Navigation
    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. ']c', bang = true })
      else
        gitsigns.nav_hunk('next')
        vim.cmd.normal('zz')
      end
    end)

    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. '[c', bang = true })
      else
        gitsigns.nav_hunk('prev')
        vim.cmd.normal('zz')
      end
    end)

    -- Actions
    map('n', '<leader>hs', gitsigns.stage_hunk)
    map('n', '<leader>hr', gitsigns.reset_hunk)

    map('v', '<leader>hs', function()
      gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
    end)

    map('v', '<leader>hr', function()
      gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
    end)

    map('n', '<leader>hS', gitsigns.stage_buffer)
    map('n', '<leader>hR', gitsigns.reset_buffer)
    map('n', '<leader>hp', gitsigns.preview_hunk)
    map('n', '<leader>hi', gitsigns.preview_hunk_inline)

    map('n', '<leader>hb', function()
      gitsigns.blame_line({ full = true })
    end)

    map('n', '<leader>hd', gitsigns.diffthis)

    map('n', '<leader>hD', function()
      gitsigns.diffthis('~')
    end)

    map('n', '<leader>hQ', function() gitsigns.setqflist('all') end)
    map('n', '<leader>hq', gitsigns.setqflist)

    -- Toggles
    map('n', '<leader>tb', gitsigns.toggle_current_line_blame)
    map('n', '<leader>tw', gitsigns.toggle_word_diff)

    -- Text object
    map({'o', 'x'}, 'ih', gitsigns.select_hunk)
  end
}

-- =======================================
-- Behaviour
-- =======================================

-- navigation
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.mouse = 'a'
vim.opt.scrolloff = 8

-- Searching
-- vim.opt.hlsearch = false
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.undofile = true
vim.opt.updatetime = 250
vim.opt.swapfile = false
vim.opt.timeout = true
vim.opt.timeoutlen = 300

vim.opt.exrc = true
vim.opt.wrap = false

require('nvim-rooter').setup {
  rooter_patterns = { '.git', '.hg', '.svn', '.clangd' }
}

local last_position_group = vim.api.nvim_create_augroup('local/LastPositionGroup', { clear = true })
vim.api.nvim_create_autocmd('BufReadPost', {
  callback = function ()
    local exceptions = {"gitcommit", "gitrebase"}
    for _, v in ipairs(exceptions) do
      if v == vim.bo.filetype then return end
    end

    vim.cmd "normal! '\""
  end,
  group = last_position_group,
  pattern = '*',
})

-- vim: ts=2 sts=2 sw=2 et
