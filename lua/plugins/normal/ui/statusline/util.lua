local M = {}

M.Align = { provider = "%=" }
M.Space = { provider = " " }
M.Separator = { provider = " │ ", hl = { fg = "border" } }

M.picker = require("base.utils.mouse").picker

-- Components about the file itself make no sense in terminals, help, oil...
function M.is_file()
  return vim.bo.buftype == ""
end

-- Heirline calls the callback as (self, minwid, nclicks, button, mods).
-- `name` becomes a global function, so it must be unique per component.
---@param name string
---@param handlers table<"l"|"r"|"m", fun()>
function M.click(name, handlers)
  return {
    name = "sl_" .. name,
    callback = function(_, _, _, button)
      local handler = handlers[button]

      if handler then
        vim.schedule(function()
          handler()

          -- The options and state a handler changes fire no redraw
          vim.cmd.redrawstatus()
        end)
      end
    end,
  }
end

return M
