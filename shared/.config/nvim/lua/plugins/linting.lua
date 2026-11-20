return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPost', 'BufNewFile' },
  config = function()
    local lint = require 'lint'
    lint.linters_by_ft = { sql = { 'sqlfluff' } }

    vim.api.nvim_create_autocmd('BufWritePost', {
      group = vim.api.nvim_create_augroup('lint', { clear = true }),
      callback = function(event)
        if vim.bo[event.buf].filetype ~= 'sql' then
          return
        end

        local config = vim.fs.find({ '.sqlfluff', 'pyproject.toml', 'setup.cfg', 'tox.ini', 'pep8.ini' }, {
          path = vim.api.nvim_buf_get_name(event.buf),
          upward = true,
        })[1]
        if config then
          lint.try_lint(nil, { cwd = vim.fs.dirname(config) })
        end
      end,
    })
  end,
}
