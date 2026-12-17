local M = {}

function M.setup()
  -- LuaSnip handles completion snippets. Keep UltiSnips' default keys from
  -- taking over Tab or the explicit LuaSnip navigation keys at plugin startup.
  vim.g.UltiSnipsExpandTrigger = '<Plug>(ultisnips-expand)'
  vim.g.UltiSnipsJumpForwardTrigger = '<Plug>(ultisnips-jump-forward)'
  vim.g.UltiSnipsJumpBackwardTrigger = '<Plug>(ultisnips-jump-backward)'

  -- Also override Neovim versions that bind Tab to vim.snippet.jump by default.
  vim.keymap.set({ 'i', 's' }, '<Tab>', '<Tab>', {
    noremap = true,
    silent = true,
    desc = 'Insert tab without snippet navigation',
  })

  local capabilities = require("cmp_nvim_lsp").default_capabilities()
  local luasnip = require 'luasnip'
  require('luasnip.loaders.from_vscode').lazy_load()
  local cmp = require 'cmp'
  cmp.setup {
    snippet = {
      expand = function(args)
        luasnip.lsp_expand(args.body)
      end,
    },
    mapping = cmp.mapping.preset.insert({
      ['<C-d>'] = cmp.mapping.scroll_docs(-4),
      ['<C-f>'] = cmp.mapping.scroll_docs(4),
      ['<C-Space>'] = cmp.mapping.complete(),
      ['<CR>'] = cmp.mapping.confirm {
        behavior = cmp.ConfirmBehavior.Replace,
        select = true,
      },
      -- Tab retains its native indentation behavior, even after leaving a snippet.
      ['<C-n>'] = cmp.mapping.select_next_item(),
      ['<C-p>'] = cmp.mapping.select_prev_item(),
      ['<C-j>'] = cmp.mapping(function(fallback)
        if luasnip.expand_or_locally_jumpable() then
          luasnip.expand_or_jump()
        else
          fallback()
        end
      end, { 'i', 's' }),
      ['<C-k>'] = cmp.mapping(function(fallback)
        if luasnip.locally_jumpable(-1) then
          luasnip.jump(-1)
        else
          fallback()
        end
      end, { 'i', 's' }),
    }),
    sources = {
      { name = 'nvim_lsp' },
      { name = 'luasnip' },
    },
  }

  return capabilities
end

return M
