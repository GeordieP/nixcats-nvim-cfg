local load_w_after = function(name)
  vim.cmd.packadd(name)
  vim.cmd.packadd(name .. '/after')
end

-- TODO: 1796705804132 This is not working just yet.
local auto_show_filetypes = {
  lua = true,
  python = true,
  rust = true,
  go = true,
  c = true,
  cpp = true,
  cs = true,
  zig = true,
  java = true,
  javascript = true,
  typescript = true,
  javascriptreact = true,
  typescriptreact = true,
  vue = true,
  svelte = true,
  html = true,
  css = true,
  scss = true,
  astro = true,
  sh = true,
  php = true,
  ruby = true,
  sql = true,
  json = true,
  yaml = true,
  toml = true,
  ron = true,
  nix = true,
  kdl = true,
  sql = true,
}

return {
  {
    "cmp-cmdline",
    for_cat = "general.blink",
    on_plugin = { "blink.cmp" },
    load = load_w_after,
  },
  {
    "blink.compat",
    for_cat = "general.blink",
    dep_of = { "cmp-cmdline" },
  },
  {
    "luasnip",
    for_cat = "general.blink",
    dep_of = { "blink.cmp" },
    after = function (_)
      local luasnip = require 'luasnip'
      require('luasnip.loaders.from_vscode').lazy_load()

      -- TODO: 1796705804132 This is not working just yet.
      -- require('luasnip.loaders.from_lua').lazy_load({
      --   paths = { vim.fn.stdpath("config") .. "/lua/snippets" },
      -- })

      luasnip.config.setup {}

      local ls = require('luasnip')

      vim.keymap.set({ "i", "s" }, "<M-n>", function()
          if ls.choice_active() then
              ls.change_choice(1)
          end
      end)
    end,
  },
  {
    "colorful-menu.nvim",
    for_cat = "general.blink",
    on_plugin = { "blink.cmp" },
  },
  {
    "blink.cmp",
    for_cat = "general.blink",
    event = "DeferredUIEnter",
    after = function (_)
      require("blink.cmp").setup({
        -- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
        -- See :h blink-cmp-config-keymap for configuring keymaps
        keymap = {
          preset = 'default',
          ["<CR>"] = { "accept", "fallback" },
        },
        cmdline = {
          enabled = true,
          completion = {
            menu = {
              -- -- TODO: 1796705804132 This is not working just yet.
              -- auto_show = function ()
              --   return auto_show_filetypes[vim.bo.filetype] == true
              -- end,
            },
            list = {
              selection = { preselect = true, auto_insert = false }
            },
          },
          sources = function()
            local type = vim.fn.getcmdtype()
            -- Search forward and backward
            if type == '/' or type == '?' then return { 'buffer' } end
            -- Commands
            if type == ':' or type == '@' then return { 'cmdline', 'cmp_cmdline' } end
            return {}
          end,
        },
        fuzzy = {
          sorts = {
            'exact',
            -- defaults
            'score',
            'sort_text',
          },
        },
        signature = {
          enabled = true,
          window = {
            show_documentation = true,
          },
        },
        completion = {
          menu = {
            auto_show = true,
            draw = {
              treesitter = { 'lsp' },
              components = {
                label = {
                  text = function(ctx)
                    return require("colorful-menu").blink_components_text(ctx)
                  end,
                  highlight = function(ctx)
                    return require("colorful-menu").blink_components_highlight(ctx)
                  end,
                },
              },
            },
          },
          documentation = {
            auto_show = true,
          },
        },
        snippets = {
          preset = 'luasnip',
          active = function(filter)
            local snippet = require "luasnip"
            local blink = require "blink.cmp"
            if snippet.in_snippet() and not blink.is_visible() then
              return true
            else
              if not snippet.in_snippet() and vim.fn.mode() == "n" then snippet.unlink_current() end
              return false
            end
          end,
        },
        sources = {
          default = {
            'lsp',
            'path',
            'snippets',
            'omni',
            -- 'buffer', -- INFO: disabling this dec-7-2026, I don't find it useful very often; would rather jump to & copy an existing label/string than autocomplete it
          },
          providers = {
            path = {
              score_offset = 50,
            },
            lsp = {
              score_offset = 40,
            },
            snippets = {
              score_offset = 40,
            },
            cmp_cmdline = {
              name = 'cmp_cmdline',
              module = 'blink.compat.source',
              score_offset = -100,
              opts = {
                cmp_name = 'cmdline',
              },
            },
          },
        },
      })
    end,
  },
}
