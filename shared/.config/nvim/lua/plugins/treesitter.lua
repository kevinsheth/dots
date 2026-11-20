return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    local languages = {
      'bash',
      'c',
      'diff',
      'go',
      'gomod',
      'gosum',
      'gowork',
      'hcl',
      'html',
      'json',
      'kotlin',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'python',
      'query',
      'rust',
      'sql',
      'terraform',
      'toml',
      'vim',
      'vimdoc',
    }

    require('nvim-treesitter').install(languages)
    vim.api.nvim_create_autocmd('FileType', {
      pattern = languages,
      callback = function()
        if pcall(vim.treesitter.start) then
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
