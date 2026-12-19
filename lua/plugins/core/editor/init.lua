local C = require("plugins.core.editor.config")

return {
  {
    "chrisgrieser/nvim-spider",

    lazy = true,

    init = function()
      C.spider_init()
    end,
  },
  {
    "nvim-mini/mini.ai",

    lazy = true,

    event = "VeryLazy",

    version = "*",

    dependencies = {
      {
        "nvim-mini/mini.extra",

        lazy = true,

        version = "*",

        opts = {},
      },
    },

    opts = function()
      local ik = require("base.utils.keymap").omit(
        "append",
        { "x", "o" },
        "ij",
        { remap = true }
      )

      local ak = require("base.utils.keymap").omit(
        "append",
        { "x", "o" },
        "aj",
        { remap = true }
      )

      ik("[", "i?「<cr>」<cr>", "Inside 「」")
      ak("[", "a?「<cr>」<cr>", "Around 「」")
      ik("<", "i?＜<cr>＞<cr>", "Inside ＜＞")
      ak("<", "a?＜<cr>＞<cr>", "Around ＜＞")
      ik("{", "i?｛<cr>｝<cr>", "Inside ｛｝")
      ak("{", "a?｛<cr>｝<cr>", "Around ｛｝")

      local ai = require("mini.ai")
      local ts = ai.gen_spec.treesitter
      local extra = require("mini.extra").gen_ai_spec

      return {
        n_lines = 500,
        custom_textobjects = {
          -- Treesitter queries from nvim-treesitter-textobjects. Only the
          -- languages that define a capture respond to its key
          f = ts({ a = "@function.outer", i = "@function.inner" }),
          c = ts({ a = "@class.outer", i = "@class.inner" }),
          o = ts({
            a = { "@conditional.outer", "@loop.outer", "@block.outer" },
            i = { "@conditional.inner", "@loop.inner", "@block.inner" },
          }),
          u = ai.gen_spec.function_call(),
          F = ts({ a = "@call.outer", i = "@call.inner" }),
          r = ts({ a = "@return.outer", i = "@return.inner" }),
          -- Only `@statement.outer` exists, so `is` equals `as`
          s = ts({ a = "@statement.outer", i = "@statement.outer" }),
          -- Prefer the explicit lhs / rhs over the ambiguous
          -- `@assignment.inner`
          ["="] = ts({ a = "@assignment.outer", i = "@assignment.rhs" }),
          ["+"] = ts({ a = "@assignment.outer", i = "@assignment.lhs" }),
          e = extra.buffer(),
          l = extra.line(),
          D = extra.diagnostic(),
        },
        -- Keep an / in free for Nvim's incremental selection
        mappings = {
          around_next = "aN",
          inside_next = "iN",
          around_last = "aL",
          inside_last = "iL",
        },
      }
    end,
  },
  {
    "chrisgrieser/nvim-various-textobjs",

    lazy = true,

    keys = C.various_textobjs_keys(),
  },
  {
    "nvim-mini/mini.operators",

    event = "VeryLazy",

    opts = {
      evaluate = { prefix = "g=" },
      exchange = { prefix = "gX" },
      multiply = { prefix = "gm" },
      replace = { prefix = "gR" },
      sort = { prefix = "gs" },
    },
  },
  {
    "nvim-mini/mini.move",

    event = "VeryLazy",

    opts = {},
  },
  {
    "monaqa/dial.nvim",

    lazy = true,

    init = function()
      C.dial_init()
    end,
  },
  {
    "nvim-mini/mini.surround",

    -- `s` is unmapped until this loads, so it must not act as `cl`
    init = function()
      require("base.utils.keymap").keymap(
        { "n", "x" },
        "s",
        "<Nop>",
        "Surround prefix"
      )
    end,

    keys = {
      { "sa", mode = { "n", "x" }, desc = "Add surrounding" },
      { "sd", desc = "Delete surrounding" },
      { "sr", desc = "Replace surrounding" },
      { "sf", desc = "Find surrounding (right)" },
      { "sF", desc = "Find surrounding (left)" },
      { "sh", desc = "Highlight surrounding" },
      { "sn", desc = "Update surrounding search lines" },
    },

    opts = {
      search_method = "cover_or_next",
    },
  },
  {
    "folke/flash.nvim",

    keys = {
      {
        -- `s` belongs to mini.surround
        "gz",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Treesitter Search",
      },
      { "f", mode = { "n", "x", "o" } },
      { "F", mode = { "n", "x", "o" } },
      { "t", mode = { "n", "x", "o" } },
      { "T", mode = { "n", "x", "o" } },
    },
    opts = {
      modes = {
        char = {
          jump_labels = true,
        },
      },
    },
  },
  {
    "folke/ts-comments.nvim",

    event = "VeryLazy",

    opts = {},
  },
  {
    "chrisgrieser/nvim-puppeteer",

    lazy = false,
  },
  {
    "chrisgrieser/nvim-recorder",

    lazy = true,

    -- Default mappings of the plugin
    keys = { "q", "Q", "<C-q>", "cq", "dq", "yq", "<M-q>" },

    opts = {
      lessNotifications = true,
      -- The default `##` is a prefix of hlslens' `#`
      mapping = { addBreakPoint = "<M-q>" },
    },
  },
}
