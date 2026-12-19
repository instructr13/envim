local api = vim.api

local M = {}

-- First diagnostic line per severity, and counts
local function diagnostic_summary(buf)
  local counts, first = {}, {}

  for _, d in ipairs(vim.diagnostic.get(buf)) do
    local s = d.severity
    counts[s] = (counts[s] or 0) + 1

    if not first[s] or d.lnum < first[s] then
      first[s] = d.lnum
    end
  end

  return counts, first
end

local function create_arrow(win, lnum)
  local row = api.nvim_win_get_cursor(win)[1]

  if row > lnum then
    return "\u{f431}"
  elseif row == lnum then
    return "\u{f432}"
  end

  return "\u{f433}"
end

local function to_hex(number)
  if number == nil then
    return "NONE"
  end

  return ("#%06x"):format(number)
end

-- Diagnostics summary in a floating window at the top right of each window,
-- level with the winbar (dropbar.nvim)
function M.setup()
  local severity = vim.diagnostic.severity
  local icons = vim.diagnostic.config().signs.text
  local colors

  local function update_colors()
    local palette = require("base.colors").palette()

    local function hl(name, attr)
      return to_hex(require("base.colors").hl(name)[attr])
    end

    colors = {
      inactive = palette.faint,
      ok = palette.green,
      [severity.ERROR] = {
        hl("DiagnosticError", "fg"),
        hl("DiagnosticVirtualTextError", "bg"),
      },
      [severity.WARN] = {
        hl("DiagnosticWarn", "fg"),
        hl("DiagnosticVirtualTextWarn", "bg"),
      },
      [severity.INFO] = {
        hl("DiagnosticInfo", "fg"),
        hl("DiagnosticVirtualTextInfo", "bg"),
      },
      [severity.HINT] = {
        hl("DiagnosticHint", "fg"),
        hl("DiagnosticVirtualTextHint", "bg"),
      },
    }
  end

  require("base.colors").on_change("incline_colors", function()
    update_colors()
    require("incline").refresh()
  end)
  update_colors()

  require("incline").setup({
    window = {
      placement = { horizontal = "right", vertical = "top" },
      margin = { horizontal = 1, vertical = 0 },
      padding = 1,
      zindex = 40,
    },
    hide = {
      cursorline = true,
    },
    ignore = {
      buftypes = function(_, buftype)
        return buftype ~= ""
      end,
      unlisted_buffers = true,
    },
    render = function(props)
      local counts, first = diagnostic_summary(props.buf)
      local label = {}

      for _, s in ipairs({
        severity.ERROR,
        severity.WARN,
        severity.INFO,
        severity.HINT,
      }) do
        local count = counts[s] or 0

        -- Errors and warnings are always shown, info and hints only if any
        if count > 0 or s <= severity.WARN then
          table.insert(label, {
            icons[s] .. count,
            guifg = count > 0 and colors[s][1] or colors.inactive,
          })

          if count > 0 then
            local lnum = first[s] + 1

            table.insert(label, {
              create_arrow(props.win, lnum),
              guifg = colors[s][2],
            })
            table.insert(label, { tostring(lnum), guifg = colors[s][1] })
          end

          table.insert(label, { " " })
        end
      end

      local ok = next(counts) == nil

      table.insert(label, {
        require("base.constants.icons").diagnostics.Ok .. " ",
        guifg = ok and colors.ok or colors.inactive,
      })

      return label
    end,
  })
end

return M
