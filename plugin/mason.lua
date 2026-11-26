-- List of formatters and/or linters that need to be installed
---@type table<string>
local ensure_installed = {
  'ansible-language-server',
  'ansible-lint',
  'bash-language-server',
  'docker-compose-language-service',
  'dockerfile-language-server',
  'gofumpt',
  'goimports',
  'gopls',
  'hadolint',
  'json-lsp',
  'lua-language-server',
  'markdownlint-cli2',
  'prettier',
  'ruff',
  'shfmt',
  'stylua',
  'taplo',
  'terraform-ls',
  'tflint',
  'ty',
  'typescript-language-server',
  'yaml-language-server',
  'yamllint',
}

vim.pack.add({
  { src = 'https://github.com/mason-org/mason.nvim', data = { build = 'MasonUpdate', setup = 'mason' } },
}, { confirm = false })

-- Setup Mason right away, so its bin directory is added to PATH before the
-- first buffer is loaded and the LSP servers are started.
require('mason').setup()

vim.api.nvim_create_autocmd('UIEnter', {
  once = true,
  callback = function()
    local mr = require('mason-registry')
    mr:on('package:install:success', function()
      vim.defer_fn(function()
        -- trigger FileType event to possibly load this newly installed LSP server or linter
        vim.api.nvim_exec_autocmds('FileType', {
          buffer = vim.api.nvim_get_current_buf(),
        })
      end, 100)
    end)

    mr.refresh(function()
      for _, tool in ipairs(ensure_installed) do
        local pkg = mr.get_package(tool)
        if not pkg:is_installed() then
          pkg:install()
        end
      end
    end)
  end,
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
