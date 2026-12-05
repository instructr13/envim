return {
  {
    "HiPhish/rainbow-delimiters.nvim",

    lazy = false,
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
