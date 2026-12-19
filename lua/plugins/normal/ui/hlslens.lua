local M = {}

-- Defined at startup so tiny-glimmer (VeryLazy) wraps these mappings
function M.search_keys()
  local function search_key(key)
    require("base.utils.keymap").keymap("n", key, function()
      local ok, err = pcall(
        vim.cmd.normal,
        { args = { vim.v.count1 .. key .. "zv" }, bang = true }
      )

      -- E486 and friends: report like the built-in command, not as a Lua error
      if not ok then
        vim.api.nvim_echo(
          { { (err:gsub("^Vim[^:]*:", "")), "ErrorMsg" } },
          true,
          {}
        )

        return
      end

      require("hlslens").start()
    end, "Search " .. key)
  end

  for _, key in ipairs({ "n", "N", "*", "#", "g*", "g#" }) do
    search_key(key)
  end
end

-- Search count at the match as a rounded pill: accent text on a faint tint of
-- the accent, like noice's popups
---@return table # nvim-hlslens options
function M.opts()
  local colors = require("base.colors")

  colors.on_change("hlslens_hl", function()
    local p = colors.palette()
    local base = colors.hl("Normal").bg or p.bar_bg

    local function pill(name, accent, bold)
      local bg = colors.blend(base, accent, 0.2)

      vim.api.nvim_set_hl(0, name, { fg = accent, bg = bg, bold = bold })
      vim.api.nvim_set_hl(0, name .. "Edge", { fg = bg })
    end

    pill("HlSearchLensNear", p.blue, true)
    pill("HlSearchLens", p.muted, false)
  end, { run = true })

  return {
    enable_incsearch = false,
    calm_down = true,
    nearest_only = true,
    nearest_float_when = "never",
    override_lens = function(render, posList, nearest, idx)
      local lnum, col = unpack(posList[idx])
      local group = nearest and "HlSearchLensNear" or "HlSearchLens"
      local count = nearest and ("%d/%d"):format(idx, #posList) or idx

      render.setVirt(0, lnum - 1, col - 1, {
        { " " },
        { "\u{e0b6}", group .. "Edge" },
        { (" \u{ea6d} %s "):format(count), group },
        { "\u{e0b4}", group .. "Edge" },
      }, nearest)
    end,
  }
end

return M
