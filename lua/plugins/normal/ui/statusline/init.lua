local M = {}

local function colors()
  local lib = require("heirline-components.all")
  local base = require("base.colors")

  return vim.tbl_extend(
    "force",
    base.palette(),
    lib.hl.get_colors(),
    base.mode_colors()
  )
end

function M.setup()
  local heirline = require("heirline")
  local lib = require("heirline-components.all")
  local utils = require("heirline.utils")
  local util = require("plugins.normal.ui.statusline.util")

  lib.init.subscribe_to_events()
  heirline.load_colors(colors())

  require("base.colors").on_change("Heirline", function()
    utils.on_colorscheme(colors)
  end)

  local statusline = {
    hl = {
      fg = "subtle",
      bg = "bar_bg",
    },
  }

  heirline.setup({
    statusline = utils.insert(
      statusline,
      require("plugins.normal.ui.statusline.left").build(),
      require("plugins.normal.ui.statusline.center").build(),
      util.Align,
      require("plugins.normal.ui.statusline.right").build(),
      util.Space
    ),
  })
end

return M
