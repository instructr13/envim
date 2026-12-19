return {
  {
    "MarcusSanchez/crease.nvim",

    -- Early enough that the first window is taken over, not re-folded later
    event = { "BufReadPost", "BufNewFile" },

    opts = {
      keys = {
        -- Already owned elsewhere (spider, base.editor.keymap, leader, split);
        -- crease would leave them alone anyway, say so to keep :checkhealth quiet
        caret = {
          w = false,
          b = false,
          e = false,
          ge = false,
          x = false,
          ["<Space>"] = false,
          ["<Bar>"] = false,
        },
      },
    },
  },
}
