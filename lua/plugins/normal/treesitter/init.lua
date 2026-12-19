return {
  {
    "HiPhish/rainbow-delimiters.nvim",

    lazy = false,

    init = function()
      vim.g.rainbow_delimiters = {
        condition = function(buf)
          return not require("base.constants.buffers").is_large(buf)
        end,
      }
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",

    event = "VeryLazy",

    opts = {
      max_lines = 3,
      multiline_threshold = 1,
    },
  },
  {
    "m-demare/hlargs.nvim",

    event = { "BufReadPost", "BufNewFile" },

    opts = {},
  },
}
