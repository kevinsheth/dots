return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = 'luvit-meta/library', words = { 'vim%.uv' } },
      },
    },
  },
  { 'Bilal2453/luvit-meta', lazy = true },
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'williamboman/mason.nvim', config = true },
      'williamboman/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
      'hrsh7th/cmp-nvim-lsp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
          map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
          map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
          map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())

      local function create_lsp_command(name, command, opts)
        if vim.fn.exists(':' .. name) == 0 then
          vim.api.nvim_create_user_command(name, command, opts)
        end
      end

      local function lsp_command(subcommand)
        return function(opts)
          vim.cmd(('lsp %s %s'):format(subcommand, opts.args))
        end
      end

      local function lsp_complete(subcommand)
        return function(arg)
          return vim.fn.getcompletion(('lsp %s %s'):format(subcommand, arg), 'cmdline')
        end
      end

      create_lsp_command('LspInfo', 'checkhealth vim.lsp', { desc = 'Show LSP status' })
      create_lsp_command('LspList', 'checkhealth vim.lsp', { desc = 'Show LSP status' })
      create_lsp_command('LspStart', lsp_command 'enable', {
        desc = 'Enable and launch a language server',
        nargs = '*',
        complete = lsp_complete 'enable',
      })
      create_lsp_command('LspStop', lsp_command 'stop', {
        desc = 'Stop a language server',
        nargs = '*',
        complete = lsp_complete 'stop',
      })
      create_lsp_command('LspRestart', lsp_command 'restart', {
        desc = 'Restart a language server',
        nargs = '*',
        complete = lsp_complete 'restart',
      })

      local util = require 'lspconfig.util'
      -- JetBrains Kotlin LSP (kotlin-lsp); not in Mason — install via brew or standalone zip.
      -- See https://github.com/Kotlin/kotlin-lsp#install-kotlin-lsp-cli
      if not require('lspconfig.configs').kotlin_lsp then
        require('lspconfig.configs').kotlin_lsp = {
          default_config = {
            cmd = { 'kotlin-lsp', '--stdio' },
            filetypes = { 'kotlin' },
            root_dir = util.root_pattern('settings.gradle.kts', 'settings.gradle', 'build.gradle.kts', 'build.gradle'),
          },
          docs = { description = 'JetBrains Kotlin LSP (official)' },
        }
      end
      local servers = {
        kotlin_lsp = {
          root_dir = util.root_pattern('settings.gradle.kts', 'settings.gradle', 'build.gradle.kts', 'build.gradle'),
        },
        lua_ls = {
          settings = {
            Lua = {
              completion = { callSnippet = 'Replace' },
            },
          },
        },
        gopls = {
          root_dir = util.root_pattern('go.work', 'go.mod', '.git'),
          settings = {
            gopls = {
              gofumpt = true,
              completeUnimported = true,
              usePlaceholders = true,
              staticcheck = false,
              analyses = {
                unusedparams = true,
                shadow = true,
                nilness = true,
                unusedwrite = true,
                useany = true,
              },
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
            },
          },
        },
        golangci_lint_ls = {
          root_dir = util.root_pattern('go.work', 'go.mod', '.git'),
        },
        ruff = {},
        ty = {},
      }

      require('mason').setup()

      -- Mason has fwcd's kotlin-language-server, not JetBrains kotlin-lsp — exclude from install.
      local lsp_servers = vim.tbl_filter(function(name)
        return name ~= 'kotlin_lsp'
      end, vim.tbl_keys(servers or {}))
      for _, server_name in ipairs(lsp_servers) do
        local server = servers[server_name] or {}
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(server_name, server)
      end

      local ensure_installed = vim.deepcopy(lsp_servers)
      vim.list_extend(ensure_installed, {
        'stylua',
        'gopls',
        'golangci-lint',
        'golangci-lint-langserver',
        'goimports',
        'gofumpt',
        'delve',
        'ruff',
        'ty',
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      require('mason-lspconfig').setup {
        ensure_installed = lsp_servers,
      }
      -- JetBrains kotlin-lsp is not in Mason; set up explicitly so it attaches to Kotlin buffers.
      -- Requires `kotlin-lsp` on PATH (brew install kotlin-lsp, or standalone zip from GitHub).
      do
        local kotlin = servers.kotlin_lsp
        if kotlin and vim.fn.executable('kotlin-lsp') == 1 then
          kotlin.capabilities = vim.tbl_deep_extend('force', {}, capabilities, kotlin.capabilities or {})
          require('lspconfig').kotlin_lsp.setup(kotlin)
        elseif kotlin then
          vim.notify(
            "JetBrains kotlin-lsp not found (not on PATH). Install: brew tap JetBrains/utils && brew install kotlin-lsp",
            vim.log.levels.WARN,
            { title = 'LSP' }
          )
        end
      end
    end,
  },
  {
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
      },
      'saadparwaiz1/cmp_luasnip',
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-path',
    },
    config = function()
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'
      luasnip.config.setup {}

      cmp.setup {
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        completion = { completeopt = 'menu,menuone,noinsert' },
        mapping = cmp.mapping.preset.insert {
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-y>'] = cmp.mapping.confirm { select = true },
          ['<C-Space>'] = cmp.mapping.complete {},
          ['<C-l>'] = cmp.mapping(function()
            if luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            end
          end, { 'i', 's' }),
          ['<C-h>'] = cmp.mapping(function()
            if luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            end
          end, { 'i', 's' }),
        },
        sources = {
          { name = 'lazydev', group_index = 0 },
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
          { name = 'path' },
        },
      }
    end,
  },
}
