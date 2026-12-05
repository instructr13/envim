return {
  {
    "chrisgrieser/nvim-origami",

    event = "VeryLazy",

    opts = {
      -- folds are set by base.lsp and core.treesitter; foldtext.nvim renders
      foldtext = { enabled = false },
      useLspFoldsWithTreesitterFallback = { enabled = false },
    },
  },
}
