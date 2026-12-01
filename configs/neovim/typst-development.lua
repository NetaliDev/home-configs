local M = {}

function M.setup(capabilities)
  vim.lsp.config('tinymist', {
    capabilities = capabilities,
    settings = {
      formatterMode = 'typstyle',
      exportPdf = 'onSave',
    },
  })
  vim.lsp.enable('tinymist')

  require('typst-preview').setup({
    dependencies_bin = {
      tinymist = 'tinymist',
      websocat = 'websocat',
    },
  })

  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('TypstDevelopment', { clear = true }),
    pattern = 'typst',
    callback = function(ev)
      vim.treesitter.start(ev.buf)
      -- Spellchecking is intentionally disabled for Typst windows.
      vim.opt_local.spell = false
      local opts = { buffer = ev.buf, silent = true }
      vim.keymap.set('n', '<localleader>tp', '<cmd>TypstPreviewToggle<cr>',
        vim.tbl_extend('force', opts, { desc = 'Typst: toggle preview' }))
      vim.keymap.set('n', '<localleader>ts', '<cmd>TypstPreviewStop<cr>',
        vim.tbl_extend('force', opts, { desc = 'Typst: stop preview' }))
    end,
  })
end

return M
