---@type (boolean|table)
local schemas
local schemastore_ok, schemastore = pcall(require, 'schemastore')
if schemastore_ok then
  schemas = schemastore.yaml.schemas()
else
  schemas = false
end

-- Conjur policy statements (see plugin/conjur.lua). A tag can be written with a scalar
-- (`- !variable db-password`, or nothing: `- !layer`) or a mapping of attributes.
local conjur_tags = {}
for _, tag in ipairs({
  'policy', 'user', 'host', 'group', 'layer', 'variable', 'webservice',
  'host-factory', 'grant', 'revoke', 'permit', 'deny', 'delete', 'update',
}) do
  table.insert(conjur_tags, '!' .. tag .. ' scalar')
  table.insert(conjur_tags, '!' .. tag .. ' mapping')
end

---@type vim.lsp.Config
return {
  -- The full list replaces nvim-lspconfig's default, so repeat its entries.
  filetypes = { 'yaml', 'yaml.docker-compose', 'yaml.gitlab', 'yaml.helm-values', 'yaml.conjur' },
  settings = {
    yaml = {
      customTags = conjur_tags,
      format = {
        enable = false,
      },
      schemaStore = {
        -- Must disable built-in schemaStore support to use schemas from SchemaStore.nvim plugin
        enable = not schemas and true or false,
        -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
        url = '',
      },
      schemas = schemas,
    },
  },
}
