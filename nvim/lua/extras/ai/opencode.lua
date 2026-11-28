local cmd = "opencode"
---@type snacks.terminal.Opts
local terminal_opts = {
  win = {
    position = "right",
    enter = false,
  },
}

return {
  -- https://github.com/nickjvandyke/opencode.nvim
  {
    "nickjvandyke/opencode.nvim",
    ---@type opencode.Opts
    opts = {
      server = {
        start = function()
          Snacks.terminal.open(cmd, terminal_opts)
        end,
      },
    },
    config = function(_, opts)
      vim.g.opencode_opts = opts

      vim.api.nvim_create_autocmd("User", {
        pattern = "OpencodeEvent:session.execution.started",
        callback = function()
          local win = Snacks.terminal.get(cmd, { create = false })
          if win then
            win:show()
          end
        end,
      })
    end,
    -- stylua: ignore
    keys = {
      { "<leader>a", "", desc = "+ai", mode = { "n", "v" } },
      { "<leader>ao", function() require("opencode").ask("@this: ") end, mode = { "n", "x" }, desc = "Ask OpenCode…" },
      { "<leader>aO", function() require("opencode").select() end, mode = { "n", "x" }, desc = "Select OpenCode…" },
      { "<leader>at", function() Snacks.terminal.toggle(cmd, terminal_opts) end, desc = "Toggle OpenCode" },
      { "<c-.>", function() Snacks.terminal.toggle(cmd, terminal_opts) end, mode = { "n", "t" }, desc = "Toggle OpenCode" },
      { "go", function() return require("opencode").operator("@this") end, mode = { "n", "x" }, expr = true, desc = "Send range to OpenCode" },
      { "goo", function() return require("opencode").operator("@this") .. "_" end, expr = true, desc = "Send line to OpenCode" },
    },
  },

  -- https://github.com/folke/snacks.nvim/blob/main/docs/picker.md
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        actions = {
          opencode_send = function(picker) ---@param picker snacks.Picker
            local items = vim.tbl_map(function(item) ---@param item snacks.picker.Item
              return item.file and require("opencode").format({ path = item.file, from = item.pos, to = item.end_pos })
                or item.text
            end, picker:selected({ fallback = true }))
            require("opencode").prompt(table.concat(items, ", ") .. " ")
          end,
        },
        win = {
          input = {
            keys = {
              ["<a-o>"] = { "opencode_send", mode = { "n", "i" } },
            },
          },
        },
      },
    },
  },

  -- https://github.com/saghen/blink.cmp
  {
    "saghen/blink.cmp",
    optional = true,
    opts = {
      sources = {
        per_filetype = {
          opencode_ask = { "lsp", "buffer" },
        },
        providers = {
          lsp = {
            -- The Ask LSP always returns items, so buffer words would never appear as a fallback
            fallbacks = function()
              return vim.bo.filetype == "opencode_ask" and {} or { "buffer" }
            end,
          },
        },
      },
    },
  },

  -- https://github.com/nvim-lualine/lualine.nvim
  {
    "nvim-lualine/lualine.nvim",
    optional = true,
    opts = function(_, opts)
      table.insert(opts.sections.lualine_x, 2, {
        function()
          return require("opencode").statusline()
        end,
        cond = function()
          return package.loaded["opencode"] ~= nil
        end,
      })
    end,
  },
}
