local M = {}

-- Indicator color
local function set_indicator_hl()
  vim.api.nvim_set_hl(0, "TabLineSel", {
    bg = require("base.colors").palette().red,
  })
end

function M.opts()
  require("base.colors").on_change(
    "bufferline_hl",
    set_indicator_hl,
    { run = true }
  )

  return {
    highlights = require("base.colors").bufferline_highlights(),
    options = {
      close_command = function(bufnr)
        require("mini.bufremove").delete(bufnr)
      end,
      right_mouse_command = "vertical sbuffer %d",
      indicator = {
        style = "underline",
      },
      diagnostics = "nvim_lsp",
      diagnostics_indicator = function(count, level)
        local text = vim.diagnostic.config().signs.text
        local severity = vim.diagnostic.severity

        if level:match("error") then
          return text[severity.ERROR] .. count
        elseif level:match("warning") then
          return text[severity.WARN] .. count
        end

        return ""
      end,
      get_element_icon = function(element)
        return require("nvim-web-devicons").get_icon_by_filetype(
          element.filetype,
          { default = false }
        )
      end,
      always_show_bufferline = false,
      hover = {
        enabled = true,
        delay = 200,
        reveal = { "close" },
      },
    },
  }
end

return M
