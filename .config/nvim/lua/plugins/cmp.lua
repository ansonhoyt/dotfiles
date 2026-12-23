-- Autocompletion
return {
  "hrsh7th/nvim-cmp",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",    -- LSP completions
    "hrsh7th/cmp-buffer",      -- Buffer words
    "hrsh7th/cmp-path",        -- File paths
  },
  config = function()
    local cmp = require('cmp')
    local default_enabled = require('cmp.config.default')().enabled
    local multicursor_ns = vim.api.nvim_create_namespace('nvim.multicursor')

    -- Accepting a cmp item corrupts text at the other multicursors, so turn cmp
    -- off while any exist. Built-in <C-n> completion still works there.
    local function has_multicursors()
      return #vim.api.nvim_buf_get_extmarks(0, multicursor_ns, 0, -1, { limit = 1 }) > 0
    end

    -- `enabled` only stops the automatic popup; mappings need their own check.
    local function skip_with_multicursors(mappings)
      for key, mapping in pairs(mappings) do
        local modes = cmp.mapping(mapping) -- wraps a bare function as { i = fn }
        mappings[key] = modes
        for mode, action in pairs(modes) do
          modes[mode] = function(fallback)
            if has_multicursors() then fallback() else action(fallback) end
          end
        end
      end
      return mappings
    end

    local mapping = skip_with_multicursors(cmp.mapping.preset.insert({
      ['<C-b>'] = cmp.mapping.scroll_docs(-4),
      ['<C-f>'] = cmp.mapping.scroll_docs(4),
      ['<C-e>'] = cmp.mapping.abort(),
      ['<CR>'] = cmp.mapping.confirm({ select = true }),
      -- Tab through completion items
      ['<Tab>'] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_next_item()
        elseif vim.snippet.active({ direction = 1 }) then
          vim.snippet.jump(1)
        else
          fallback()
        end
      end, { 'i', 's' }),
      ['<S-Tab>'] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_prev_item()
        elseif vim.snippet.active({ direction = -1 }) then
          vim.snippet.jump(-1)
        else
          fallback()
        end
      end, { 'i', 's' }),
    }))
    -- No fallback here: Neovim's own <C-Space> inserts the last inserted text
    mapping['<C-Space>'] = cmp.mapping(function()
      if not has_multicursors() then cmp.complete() end
    end)

    cmp.setup({
      enabled = function()
        return default_enabled() and not has_multicursors()
      end,
      snippet = {
        expand = function(args)
          vim.snippet.expand(args.body)
        end,
      },
      mapping = mapping,
      sources = cmp.config.sources({
        { name = 'nvim_lsp' },  -- LSP (pyright, lua_ls, etc)
      }, {
        { name = 'buffer' },    -- Words from current buffer
        { name = 'path' },      -- File system paths
      })
    })
  end
}
