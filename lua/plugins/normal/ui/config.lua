local M = {}

function M.devicons_colors()
  local devicons = require("nvim-web-devicons")
  local tiny = require("tiny-devicons-auto-colors")
  local original = vim.deepcopy(devicons.get_icons())

  local function colors()
    return vim.tbl_values(require("base.colors").palette())
  end

  tiny.setup({ colors = colors() })

  -- apply() maps each icon's current color: start from the originals
  require("base.colors").on_change("devicons_colors", function()
    devicons.set_icon(vim.deepcopy(original))
    tiny.apply(colors())
  end, { schedule = true })
end

-- Whitespace in the selection: dimmed like 'listchars' (NonText) on the
-- selection background. Always-visible trailing whitespace uses the same look.
function M.whitespace_hl()
  local function set_hl()
    local hl = require("base.colors").hl

    vim.api.nvim_set_hl(0, "VisualNonText", {
      fg = hl("NonText").fg,
      bg = hl("Visual").bg,
    })
    vim.api.nvim_set_hl(0, "Whitespace", { link = "VisualNonText" })
  end

  -- Also runs after the plugin's own (default) VisualNonText definition
  require("base.colors").on_change("whitespace_hl", set_hl)
end

-- Same colors as the statusline's mode block
function M.modicator_hl()
  local function set_hl()
    local c = require("base.colors").mode_colors()

    for name, color in pairs({
      Normal = c.normal,
      Insert = c.insert,
      Visual = c.visual,
      Select = c.visual,
      Replace = c.replace,
      Command = c.command,
      Terminal = c.terminal,
      TerminalNormal = c.terminal,
    }) do
      vim.api.nvim_set_hl(0, name .. "Mode", { fg = color })
    end
  end

  require("base.colors").on_change("modicator_hl", set_hl, { run = true })
end

return M
