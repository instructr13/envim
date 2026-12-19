local C = require("plugins.normal.ui.config")

return {
  {
    "catppuccin/nvim",

    name = "catppuccin",

    priority = 1000,

    opts = {
      term_colors = true,
      no_bold = true,

      lsp_styles = {
        virtual_text = {
          errors = {},
          hints = {},
          warnings = {},
          information = {},
          ok = {},
        },
        underlines = {
          errors = { "undercurl" },
          hints = { "underdashed" },
          warnings = { "undercurl" },
          information = { "underline" },
        },
      },

      auto_integrations = true,

      integrations = {},
    },
  },
  {
    "rachartier/tiny-devicons-auto-colors.nvim",

    lazy = true,

    event = "VeryLazy",

    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },

    config = function()
      C.devicons_colors()
    end,
  },
  {
    "dont-be-evil-company/juu.nvim",

    lazy = false,

    priority = 900,

    opts = {
      notify = {
        configs = {
          -- No box around each notification
          default = { borders = false },
        },
      },
      -- The cmdline is handled by tiny-cmdline.nvim
      cmdline = false,
      select = {
        backend = { "fzf_lua", "builtin" },
      },
    },
  },
  {
    "rachartier/tiny-cmdline.nvim",

    lazy = false,

    config = function()
      require("tiny-cmdline").setup({
        -- Keep blink.cmp's cmdline menu attached to the floating window
        on_reposition = require("tiny-cmdline").adapters.blink,
      })
    end,
  },
  {
    "nvim-mini/mini.hipatterns",

    lazy = true,

    event = { "BufReadPost", "BufNewFile" },

    opts = function()
      return {
        highlighters = {
          hex_color = require("mini.hipatterns").gen_highlighter.hex_color(),
        },
      }
    end,
  },
  {
    "nvim-mini/mini.misc",

    lazy = true,

    keys = {
      {
        "<leader>wz",
        function()
          require("mini.misc").zoom()
        end,
        desc = "Zoom window",
      },
    },
  },
  {
    "luukvbaal/statuscol.nvim",

    opts = function()
      return require("plugins.normal.ui.statuscol").opts()
    end,
  },
  {
    "nvim-mini/mini.animate",

    lazy = true,

    event = "VeryLazy",

    opts = {
      cursor = { enable = false },
      scroll = { enable = false },
    },
  },
  {
    "b0o/incline.nvim",

    lazy = true,

    event = { "VeryLazy" },

    config = function()
      require("plugins.normal.ui.incline").setup()
    end,
  },
  {
    "rebelot/heirline.nvim",

    event = "BufEnter",

    dependencies = {
      {
        "Zeioth/heirline-components.nvim",

        opts = {},

        version = "*",
      },
    },

    config = function()
      require("plugins.normal.ui.statusline").setup()
    end,
  },
  {
    "akinsho/bufferline.nvim",

    version = "*",

    event = "BufEnter",

    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },

    keys = {
      {
        "gb",
        function()
          require("bufferline").pick()
        end,
        desc = "Pick Buffer",
      },
      {
        "<leader>bo",
        "<cmd>BufferLineCloseOthers<cr>",
        desc = "Close other buffers",
      },
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Pin buffer" },
    },

    opts = function()
      return require("plugins.normal.ui.bufferline").opts()
    end,
  },
  {
    "folke/which-key.nvim",

    lazy = true,

    event = { "VeryLazy" },

    opts = {
      preset = "helix",

      spec = {
        { "<leader>b", group = "Buffer" },
        { "<leader>c", group = "Code", mode = { "n", "x" } },
        { "<leader>f", group = "Find", mode = { "n", "x" } },
        { "<leader>g", group = "Git", mode = { "n", "x" } },
        { "<leader>l", group = "LSP" },
        { "<leader>m", group = "Markdown" },
        { "<leader>p", group = "Plugins" },
        { "<leader>s", group = "Search & replace", mode = { "n", "x" } },
        { "<leader>t", group = "Toggle" },
        { "<leader>u", group = "Undo history" },
        { "<leader>w", group = "Window" },
        { "<leader>x", group = "Lists (quickfix)" },
        { "<leader><tab>", group = "Tab" },
        -- Buffer jumps are noise in the popup
        { "<leader>1", hidden = true },
        { "<leader>2", hidden = true },
        { "<leader>3", hidden = true },
        { "<leader>4", hidden = true },
        { "<leader>5", hidden = true },
        { "<leader>6", hidden = true },
        { "<leader>7", hidden = true },
        { "<leader>8", hidden = true },
        { "<leader>9", hidden = true },
      },
    },
  },
  {
    "saghen/blink.indent",

    event = { "BufReadPre", "BufNewFile" },

    opts = function()
      local bar = require("base.constants.icons").indent_bar

      return {
        static = { char = bar },
        scope = { char = bar },
      }
    end,
  },
  {
    "y3owk1n/time-machine.nvim",

    cmd = {
      "TimeMachineToggle",
      "TimeMachinePurgeBuffer",
      "TimeMachinePurgeAll",
      "TimeMachineLogShow",
      "TimeMachineLogClear",
    },

    keys = {
      {
        "<leader>uu",
        "<cmd>TimeMachineToggle<cr>",
        desc = "Toggle tree",
      },
      {
        "<leader>ux",
        "<cmd>TimeMachinePurgeBuffer<cr>",
        desc = "Purge current buffer",
      },
      {
        "<leader>uX",
        "<cmd>TimeMachinePurgeAll<cr>",
        desc = "Purge all",
      },
      {
        "<leader>ul",
        "<cmd>TimeMachineLogShow<cr>",
        desc = "Show log",
      },
    },

    opts = {},
  },
  {
    "lewis6991/satellite.nvim",

    event = { "BufReadPost", "BufNewFile" },

    opts = function()
      return {
        excluded_filetypes = require("base.constants.buffers").filetypes.no_scrollbar,
      }
    end,
  },
  {
    "nvim-zh/colorful-winsep.nvim",

    lazy = true,

    event = { "WinLeave" },

    opts = {},
  },
  {
    "Bekaboo/dropbar.nvim",

    event = { "BufReadPost", "BufNewFile", "FileType", "TermOpen" },

    dependencies = { "nvim-tree/nvim-web-devicons" },

    keys = {
      {
        "<leader>;",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick symbol in winbar",
      },
    },

    opts = function()
      return require("plugins.normal.ui.dropbar").opts()
    end,

    config = function(_, opts)
      require("plugins.normal.ui.dropbar").setup(opts)
    end,
  },
  {
    "OXY2DEV/foldtext.nvim",

    event = "VeryLazy",

    -- Defaults already use Nerd Font icons (conventional-commit kinds)
    opts = {},
  },
  {
    "mcauley-penney/visual-whitespace.nvim",

    event = "ModeChanged *:[vV\22]",

    opts = function()
      local bullet = require("base.constants.icons").bullet

      return {
        match_types = {
          lead = true,
          trail = true,
        },
        -- Same dot as 'listchars' trail
        list_chars = {
          space = bullet,
          lead = bullet,
          trail = bullet,
        },
        -- No end-of-line marker
        fileformat_chars = { unix = "", mac = "", dos = "" },
      }
    end,

    init = function()
      C.whitespace_hl()
    end,
  },
  {
    -- Mapped to K in base.lsp
    "Fildo7525/pretty_hover",

    lazy = true,

    opts = {},
  },
  {
    -- Search count ([2/5]) at the end of the current match's line
    "kevinhwang91/nvim-hlslens",

    event = "CmdlineEnter",

    init = function()
      require("plugins.normal.ui.hlslens").search_keys()
    end,

    opts = function()
      return require("plugins.normal.ui.hlslens").opts()
    end,
  },
  {
    "nacro90/numb.nvim",

    lazy = true,

    event = { "CmdlineEnter" },

    opts = {},
  },
  {
    "rachartier/tiny-glimmer.nvim",

    lazy = true,

    event = { "VeryLazy" },

    opts = {
      overwrite = {
        -- smart-paste's expr mappings return "g@l"; glimmer's wrapper drops
        -- that return value, which turns p / P into no-ops
        paste = {
          enabled = false,
        },
        -- Wraps the n / N / * / # mappings set up for nvim-hlslens
        search = {
          enabled = true,
        },
        undo = {
          enabled = true,
        },
        redo = {
          enabled = true,
        },
      },
    },
  },
  {
    "mawkler/modicator.nvim",

    event = "ModeChanged",

    opts = function()
      C.modicator_hl()

      return { show_warnings = false }
    end,
  },
  {
    "0xAdk/full_visual_line.nvim",

    lazy = true,

    event = "ModeChanged *:V",

    opts = {},
  },
}
