-- Conjur policy files: YAML whose nodes carry Conjur statement tags (`- !policy`, `!variable`, ...).
-- The `yaml.conjur` filetype keeps the yaml ftplugin and indent settings, while treesitter uses the
-- conjur parser. Without the `register` call `get_lang('yaml.conjur')` would fall back to `yaml`.

local statements = {}
for _, tag in ipairs({
  'policy', 'user', 'host', 'group', 'layer', 'variable', 'webservice',
  'host-factory', 'grant', 'revoke', 'permit', 'deny', 'delete', 'update',
}) do
  statements[tag] = true
end

-- Conjur policies have no extension of their own: recognise them by content. Returning nil falls
-- through to the regular `yaml` detection.
vim.filetype.add({
  pattern = {
    ['.*%.ya?ml'] = function(_, bufnr)
      for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 100, false)) do
        local tag = line:match('^%s*%-%s+!([%w-]+)') or line:match('^!([%w-]+)')
        if tag and statements[tag] then
          return 'yaml.conjur'
        end
      end
    end,
  },
})

vim.treesitter.language.register('conjur', 'yaml.conjur')

-- Parser and queries come from the local checkout; queries are symlinked, so edits apply on reload.
vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  group = vim.api.nvim_create_augroup('cmdrrobin-conjur', { clear = true }),
  callback = function()
    require('nvim-treesitter.parsers').conjur = {
      install_info = {
        url = 'https://github.com/cmdrrobin/tree-sitter-conjur',
        queries = 'queries',
      },
    }
  end,
})
