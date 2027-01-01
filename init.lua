-- Toodz nvim config

-- ============================================================
-- SECTION 1: Core Neovim settings, leaders, options
-- ============================================================
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = true

  -- Make line numbers default
  vim.o.number = true

  -- Add relative line numbers, to help with jumping.
  vim.o.relativenumber = true

  -- Enable mouse mode
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  -- Schedule the setting after `UiEnter` because it can increase startup-time.
  vim.schedule(function()
    vim.o.clipboard = 'unnamedplus'
  end)

  -- Enable break indent
  vim.o.breakindent = true

  -- Enable undo/redo changes even after closing and reopening a file
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Sets how neovim will display certain whitespace characters in the editor.
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- Raise a dialog asking if you wish to save the current file(s)
  vim.o.confirm = true

  -- Set tabs
  vim.opt.tabstop = 4
  vim.opt.shiftwidth = 4
  vim.opt.expandtab = true
  vim.opt.softtabstop = 4

  -- Open treesitter folds opened
  vim.o.foldlevelstart = 99
end

-- ============================================================
-- SECTION 2: Keymaps and autocmds
-- ============================================================
do
  -- Clear search highlights, update diffs, remove multicursors, and redraw screen
  -- https://github.com/nvim-lua/kickstart.nvim/pull/2191#discussion_r5099543845
  vim.keymap.set('n', '<Esc>', function()
    vim.cmd.nohlsearch()
    vim.cmd.diffupdate()
    vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)
    vim.cmd.normal({ args = { vim.keycode('<C-L>') }, bang = true })
    vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'n', false)
  end, { desc = 'Clear pending command, clear search highlighting, update diffs, remove multicursors, redraw screen' })

  -- Diagnostic config & keymaps
  vim.diagnostic.config({
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Can switch between these as you prefer
    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = false, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float
    jump = {
      on_jump = function(diagnostic, bufnr)
        if not diagnostic then
          return
        end
        vim.diagnostic.open_float({
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        })
      end,
    },
  })

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Exit terminal mode in the builtin terminal
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  --  Use CTRL+<hjkl> to switch between splits
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  --  Use CTRL+SHIFT+<hjkl> to move splits
  vim.keymap.set('n', '<C-S-h>', '<C-w>H', { desc = 'Move window to the left' })
  vim.keymap.set('n', '<C-S-l>', '<C-w>L', { desc = 'Move window to the right' })
  vim.keymap.set('n', '<C-S-j>', '<C-w>J', { desc = 'Move window to the lower' })
  vim.keymap.set('n', '<C-S-k>', '<C-w>K', { desc = 'Move window to the upper' })

  -- Highlight when yanking (copying) text
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
    callback = function()
      vim.hl.hl_op()
    end,
  })

  -- Add built-in spellchecking
  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Enable built-in spell checking for prose files',
    group = vim.api.nvim_create_augroup('prose-spell', { clear = true }),
    pattern = { 'markdown', 'quarto', 'gitcommit', 'text' },
    callback = function()
      vim.opt_local.spell = true
      vim.opt_local.spelllang = 'en_us'
      vim.opt_local.spelloptions = 'camel'
    end,
  })

  -- Add custom keymaps for R Quarto buffers only
  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Set R insert-mode keymaps',
    group = vim.api.nvim_create_augroup('r-insert-keymaps', { clear = true }),
    pattern = { 'r', 'quarto' },
    callback = function(ev)
      local map = function(lhs, rhs, desc)
        vim.keymap.set('i', lhs, rhs, { buffer = ev.buf, desc = desc })
      end

      map('<S-Tab>', ' |>', 'Insert Native R Pipe')
      map('<M-->', ' <- ', 'Insert R Assign Operator')
      map('<M-b>', '```', 'Insert Code Block')
      map('<M-r>', '```{r}', 'Insert R Code Block')
    end,
  })
end

-- ============================================================
-- SECTION 3: Plugin management with vim.pack
-- ============================================================
do
  --  To update plugins, run :lua vim.pack.update()
  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then
          vim.cmd.packadd('nvim-treesitter')
        end
        vim.cmd('TSUpdate')
        return
      end
    end,
  })
end

-- GitHub plugin helper
---@param repo string
---@return string
local function gh(repo)
  return 'https://github.com/' .. repo
end

-- ============================================================
-- SECTION 4: UI/UX plugins
-- ============================================================
do
  -- Colorscheme
  vim.pack.add({ gh('ellisonleao/gruvbox.nvim') })
  require('gruvbox').setup({ transparent_mode = true })

  -- Load colorscheme
  vim.o.background = 'dark'
  vim.cmd.colorscheme('gruvbox')

  -- Adds git related signs to the gutter as well as utilities for managing changes
  vim.pack.add({ gh('lewis6991/gitsigns.nvim') })
  local gitsigns = require('gitsigns')
  gitsigns.setup({
    signs = {
      add = { text = '+' }, ---@diagnostic disable-line: missing-fields
      change = { text = '~' }, ---@diagnostic disable-line: missing-fields
      delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
      topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
      changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
    },
    -- gitsigns.nvim recommended keymaps
    on_attach = function(bufnr)
      -- Navigation
      vim.keymap.set('n', ']c', function()
        if vim.wo.diff then
          vim.cmd.normal({ ']c', bang = true })
        else
          gitsigns.nav_hunk('next')
        end
      end, { desc = 'Jump to next git [c]hange', buf = bufnr })

      vim.keymap.set('n', '[c', function()
        if vim.wo.diff then
          vim.cmd.normal({ '[c', bang = true })
        else
          gitsigns.nav_hunk('prev')
        end
      end, { desc = 'Jump to previous git [c]hange', buf = bufnr })

      -- Visual mode actions
      vim.keymap.set('v', '<leader>hs', function()
        gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
      end, { desc = 'git [s]tage hunk', buf = bufnr })
      vim.keymap.set('v', '<leader>hr', function()
        gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
      end, { desc = 'git [r]eset hunk', buf = bufnr })
      -- Normal mode actions
      vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk', buf = bufnr })
      vim.keymap.set('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk', buf = bufnr })
      vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer', buf = bufnr })
      vim.keymap.set('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer', buf = bufnr })
      vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk', buf = bufnr })
      vim.keymap.set(
        'n',
        '<leader>hi',
        gitsigns.preview_hunk_inline,
        { desc = 'git preview hunk [i]nline', buf = bufnr }
      )
      vim.keymap.set('n', '<leader>hb', function()
        gitsigns.blame_line({ full = true })
      end, { desc = 'git [b]lame line', buf = bufnr })
      vim.keymap.set('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index', buf = bufnr })
      vim.keymap.set('n', '<leader>hD', function()
        gitsigns.diffthis('~')
      end, { desc = 'git [D]iff against last commit', buf = bufnr })
      vim.keymap.set('n', '<leader>hQ', function()
        gitsigns.setqflist('all')
      end, { desc = 'git hunk [Q]uickfix list (all files in repo)', buf = bufnr })
      vim.keymap.set(
        'n',
        '<leader>hq',
        gitsigns.setqflist,
        { desc = 'git hunk [q]uickfix list (all changes in this file)', buf = bufnr }
      )
      -- Toggles
      vim.keymap.set(
        'n',
        '<leader>tb',
        gitsigns.toggle_current_line_blame,
        { desc = '[T]oggle git show [b]lame line', buf = bufnr }
      )
      vim.keymap.set(
        'n',
        '<leader>tw',
        gitsigns.toggle_word_diff,
        { desc = '[T]oggle git intra-line [w]ord diff', buf = bufnr }
      )
      -- Text object
      vim.keymap.set({ 'o', 'x' }, 'ih', gitsigns.select_hunk, { desc = 'text object [i]nside [h]unk', buf = bufnr })
    end,
  })

  -- Show pending keybinds
  vim.pack.add({ gh('folke/which-key.nvim') })
  require('which-key').setup({
    -- Delay between pressing a key and opening which-key (milliseconds)
    delay = 0,
    icons = { mappings = vim.g.have_nerd_font },
    -- Document existing key chains
    spec = {
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- Enable gitsigns recommended keymaps first
      { 'gr', group = 'LSP Actions', mode = { 'n' } },
    },
  })

  -- Highlight todo, notes, etc in comments
  vim.pack.add({ gh('folke/todo-comments.nvim') })
  require('todo-comments').setup({ signs = false })

  -- Get mini.nvim modules collection
  vim.pack.add({ gh('nvim-mini/mini.nvim') })

  -- Load mini.icons module for nerd fonts
  if vim.g.have_nerd_font then
    require('mini.icons').setup()
    -- Used for backwards compatibility with plugins that require `nvim-web-devicons`
    MiniIcons.mock_nvim_web_devicons()
  end

  -- Load mini.pick for fuzzy finding
  local pick = require('mini.pick')
  pick.setup()

  -- Use mini.pick for vim.ui.select (e.g., LSP code actions)
  vim.ui.select = pick.ui_select

  vim.keymap.set('n', '<leader>sf', pick.builtin.files, { desc = '[S]earch [F]iles' })
  vim.keymap.set('n', '<leader>sg', pick.builtin.grep_live, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>sb', pick.builtin.buffers, { desc = '[S]earch [B]uffers' })
  vim.keymap.set('n', '<leader>sh', pick.builtin.help, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sr', pick.builtin.resume, { desc = '[S]earch [R]esume' })
  vim.keymap.set('n', '<leader>sn', function()
    pick.builtin.files(nil, { source = { cwd = vim.fn.stdpath('config') } })
  end, { desc = '[S]earch [N]eovim files' })

  -- Load mini.ai module for better Around/Inside textobjects
  --
  -- Examples:
  --  - va)  - [V]isually select [A]round [)]paren
  --  - yiNq - [Y]ank [I]nside [N]ext [Q]uote
  --  - ci'  - [C]hange [I]nside [']quote
  require('mini.ai').setup({
    -- NOTE: Avoids conflicts with Neovim built-in mappings (see `:help treesitter-incremental-selection`, `:help al` and `:help il`)
    -- For a more ergonomic mini.ai experience, consider remapping the Neovim mappings instead (see
    -- `:help MiniAi-default-an-in` and `:help MiniAi-default-al-il`)
    mappings = {
      around_next = 'aN',
      inside_next = 'iN',
      around_last = 'aL',
      inside_last = 'iL',
    },
    n_lines = 500,
  })

  -- Load mini.surround module for better Add/delete/replace surroundings
  --
  -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
  -- - sd'   - [S]urround [D]elete [']quotes
  -- - sr)'  - [S]urround [R]eplace [)] [']
  require('mini.surround').setup()

  -- Load mini.statusline module for simple statusline
  local statusline = require('mini.statusline')
  -- Set `use_icons` to true if you have a Nerd Font
  statusline.setup({ use_icons = vim.g.have_nerd_font })
  -- Set the section for cursor location to LINE:COLUMN
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function()
    return '%2l:%-2v'
  end

  -- Load mini.starter module for simple starter screen
  require('mini.starter').setup({ header = 'Welcome, Toodz.' })
end

-- ============================================================
-- SECTION 5: LSP config
-- ============================================================
do
  -- Useful status updates for LSP.
  vim.pack.add({ gh('j-hui/fidget.nvim') })
  require('fidget').setup({})

  --  This function runs when an LSP attaches to a buffer
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
    callback = function(event)
      -- Create a function that sets the mode, buffer and description each time
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      -- Rename the variable under your cursor
      map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

      -- Execute a code action
      map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

      -- Goto Declaration.
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      -- Highlight references of word under cursor when cursor rests
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client.name == 'ruff' then
        -- Let ty handle hover; keep Ruff for lint diagnostics and code actions
        client.server_capabilities.hoverProvider = false
      end
      if client and client.name == 'r_language_server' then
        client.server_capabilities.documentFormattingProvider = false
      end
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        -- Highlight clears when cursor moves
        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds({ group = 'lsp-highlight', buffer = event2.buf })
          end,
        })
      end

      -- Keymap to toggle LSP hints
      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>th', function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
        end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  -- Enable the following language servers
  ---@type table<string, vim.lsp.Config>
  local servers = {
    air = {},
    bashls = {},
    docker_language_server = {},
    jsonls = {},
    marksman = { filetypes = { 'markdown', 'markdown.mdx', 'quarto' } },
    ruff = {},
    -- Used to format Lua code
    stylua = {},
    tombi = {},
    ty = {},
    yamlls = {},

    -- Special Lua Config, as recommended by neovim help docs
    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if
            path ~= vim.fn.stdpath('config')
            and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
          then
            return
          end
        end

        local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
        client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.api.nvim_get_runtime_file('', true),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- Disable formatting (formatting is done by stylua)
        },
      },
    },
  }

  -- Only install/enable r_language_server if R is on PATH
  if vim.fn.executable('R') == 1 then
    -- always use cwd for r_language_server
    servers.r_language_server = {
      root_dir = function(_, on_dir)
        on_dir(vim.fn.getcwd())
      end,
    }
  end

  vim.pack.add({
    gh('neovim/nvim-lspconfig'),
    gh('mason-org/mason.nvim'),
    gh('mason-org/mason-lspconfig.nvim'),
    gh('WhoIsSethDaniel/mason-tool-installer.nvim'),
  })

  -- Automatically install LSPs and related tools to stdpath for Neovim
  require('mason').setup({})

  -- Translates between nvim-lspconfig server names and mason.nvim package names (e.g. lua_ls <-> lua-language-server)
  require('mason-lspconfig').setup({
    -- Change this to true if you want to automatically enable servers that are installed manually (e.g. via :Mason / :MasonInstall)
    automatic_enable = false,
  })

  -- Ensure the servers and tools above are installed
  local ensure_installed = vim.tbl_keys(servers or {})
  vim.list_extend(ensure_installed, {
    -- Can add other tools here that you want Mason to install
  })

  require('mason-tool-installer').setup({ ensure_installed = ensure_installed })

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end
end

-- ============================================================
-- SECTION 6: Formatting
-- ============================================================
do
  vim.pack.add({ gh('stevearc/conform.nvim') })
  require('conform').setup({
    notify_on_error = false,
    format_on_save = function(bufnr)
      -- You can specify filetypes to autoformat on save here:
      local enabled_filetypes = {
        lua = true,
        python = true,
        r = true,
      }
      if enabled_filetypes[vim.bo[bufnr].filetype] then
        return { timeout_ms = 1000 }
      else
        return nil
      end
    end,
    default_format_opts = {
      -- Use external formatters if configured below, otherwise use LSP formatting
      -- Set to `false` to disable LSP formatting entirely.
      lsp_format = 'fallback',
    },
    -- You can also specify external formatters in here.
    formatters_by_ft = {
      -- Runs sequentially: fix safe lint issues, sort imports, then format
      -- Remove ruff_fix if it starts deleting unused imports at save
      python = { 'ruff_fix', 'ruff_organize_imports', 'ruff_format' },
      quarto = { 'injected' },
      r = { 'air' },
    },
  })

  vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
    require('conform').format({ async = true })
  end, { desc = '[F]ormat buffer' })

  -- Add indentation guides even on blank lines
  vim.pack.add({ gh('lukas-reineke/indent-blankline.nvim') })
  require('ibl').setup()

  -- autopairs
  vim.pack.add({ gh('windwp/nvim-autopairs') })
  require('nvim-autopairs').setup()
end

-- ============================================================
-- SECTION 7: Autocomplete & Snippets
-- ============================================================
do
  -- Load mini.snippets for snippets
  local gen_loader = require('mini.snippets').gen_loader
  require('mini.snippets').setup({
    snippets = {
      -- Load custom file with global snippets first
      gen_loader.from_file(vim.fn.stdpath('config') .. '/snippets/global.json'),

      -- Load snippets based on current language by reading files from
      -- "snippets/" subdirectories from 'runtimepath' directories.
      gen_loader.from_lang({
        lang_patterns = {
          markdown = { 'markdown.json', 'quarto.json' },
          markdown_inline = { 'markdown.json', 'quarto.json' },
        },
      }),
    },
  })

  -- Load mini.completion for autocompletion
  require('mini.completion').setup()
end

-- ============================================================
-- SECTION 8: Treesitter
-- ============================================================
do
  vim.pack.add({ { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' } })

  -- Treat quarto documents as markdown for treesitter purposes
  vim.treesitter.language.register('markdown', 'quarto')

  -- Ensure basic parsers are installed
  local parsers = {
    'bash',
    'comment',
    'css',
    'csv',
    'diff',
    'dockerfile',
    'gitcommit',
    'gitignore',
    'html',
    'json',
    'latex',
    'lua',
    'luadoc',
    'markdown',
    'markdown_inline',
    'python',
    'query',
    'r',
    'regex',
    'sql',
    'toml',
    'vim',
    'vimdoc',
    'yaml',
  }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if the buffer is valid (might not be after install completes)
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end

    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then
      return
    end

    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Enable treesitter based folds
    vim.wo[0][0].foldmethod = 'expr'
    vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'

    -- Check if treesitter indentation is available for this language, and if so enable it
    -- If there is no indent query, the indentexpr will fallback to the vim's built in one
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then
      vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then
        return
      end

      local installed_parsers = require('nvim-treesitter').get_installed('parsers')

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function()
          treesitter_try_attach(buf, language)
        end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- ============================================================
-- SECTION 9: Additional plugins
-- ============================================================
do
  require('plugins.neo-tree')
  require('plugins.image')
  require('plugins.render-markdown')
  require('plugins.send-to-repl')
end

-- vim: ts=2 sts=2 sw=2 et
