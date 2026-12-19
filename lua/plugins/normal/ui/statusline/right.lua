local api, fn = vim.api, vim.fn

local M = {}

local visual_modes = { v = true, V = true, ["\22"] = true }

-- Size of the Visual selection: lines, or characters within one line
local function visual_size()
  local mode = fn.mode()
  local lines = math.abs(fn.line("v") - fn.line(".")) + 1

  if mode == "\22" then
    return lines .. "x" .. math.abs(fn.virtcol("v") - fn.virtcol(".")) + 1
  elseif mode == "V" or lines > 1 then
    return tostring(lines)
  end

  return tostring(math.abs(fn.charcol("v") - fn.charcol(".")) + 1)
end

-- Transient state starts the Right group: it grows into the Align gap and
-- moves nothing else
local function transient_part(h)
  api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
    group = api.nvim_create_augroup("heirline_recording", { clear = true }),
    callback = vim.schedule_wrap(function()
      vim.cmd.redrawstatus()
    end),
  })

  local Recording = {
    condition = function()
      return fn.reg_recording() ~= ""
    end,

    on_click = h.click("recording", {
      l = function()
        -- Through nvim-recorder's `q` mapping
        if api.nvim_get_mode().mode:sub(1, 1) == "n" then
          api.nvim_feedkeys("q", "m", false)
        end
      end,
    }),

    provider = function()
      return "● @" .. fn.reg_recording() .. " "
    end,

    hl = { fg = "red" },
  }

  -- Redraws of the statusline from other plugins (dropbar's :redrawstatus!)
  -- clear 'showcmd' until the next command, so the Visual selection size is
  -- computed here instead of taken from it
  api.nvim_create_autocmd("CursorMoved", {
    group = api.nvim_create_augroup("heirline_visual", { clear = true }),
    callback = function()
      if visual_modes[fn.mode()] then
        vim.cmd.redrawstatus()
      end
    end,
  })

  -- Pending keys ('showcmdloc') and the Visual selection size
  local ShowCmd = {
    provider = function()
      if visual_modes[fn.mode()] then
        return visual_size() .. " "
      end

      return "%0.10(%S%)"
    end,

    hl = { fg = "yellow" },
  }

  return { Recording, ShowCmd }
end

local function lsp_part(h)
  -- Names of the LSP clients attached to the buffer
  api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
    group = api.nvim_create_augroup("heirline_lsp", { clear = true }),
    callback = function(e)
      -- LspDetach fires before the client is removed from the buffer
      vim.schedule(function()
        if not api.nvim_buf_is_valid(e.buf) then
          return
        end

        local names = vim.tbl_map(function(client)
          return client.name
        end, vim.lsp.get_clients({ bufnr = e.buf }))

        vim.b[e.buf].lsp_names = table.concat(names, " ")
        vim.b[e.buf].lsp_count = #names

        vim.cmd.redrawstatus()
      end)
    end,
  })

  local LspIcon = {
    provider = "\u{f140c} ",

    hl = { fg = "green" },
  }

  return {
    condition = function()
      return h.is_file() and (vim.b.lsp_count or 0) > 0
    end,

    on_click = h.click("lsp", {
      l = function()
        vim.cmd("checkhealth vim.lsp")
      end,
      r = function()
        vim.cmd.lsp("restart")
      end,
      m = function()
        vim.cmd.ConformInfo()
      end,
    }),

    -- Shrinks after the working directory: names, count, hidden
    flexible = 2,

    {
      h.Separator,
      LspIcon,
      {
        provider = function()
          return vim.b.lsp_names
        end,
      },
    },
    {
      h.Separator,
      LspIcon,
      {
        provider = function()
          return tostring(vim.b.lsp_count)
        end,
      },
    },
    {
      provider = "",
    },
  }
end

-- The <leader>t toggles that have an icon: lit when on, dim when off
local function toggles_part(h)
  local icons = require("base.constants.icons")
  local toggles = require("base.editor.toggles")

  local ToggleIcons = { { provider = " │", hl = { fg = "border" } } }

  for _, t in ipairs(toggles.list()) do
    local key = t.key

    if icons.toggles[key] then
      table.insert(ToggleIcons, {
        on_click = h.click("toggle_" .. key, {
          l = function()
            toggles.toggle(key)
          end,
          -- Leaves <leader>t pending, so which-key lists all the toggles
          r = function()
            if api.nvim_get_mode().mode:sub(1, 1) == "n" then
              api.nvim_feedkeys(vim.keycode("<leader>t"), "m", false)
            end
          end,
        }),

        provider = "  " .. icons.toggles[key],

        hl = function()
          return { fg = toggles.get(key) and "green" or "faint" }
        end,
      })
    end
  end

  table.insert(ToggleIcons, h.Space)

  return {
    condition = h.is_file,

    -- Shrinks last: shown or hidden as a whole
    flexible = 3,

    ToggleIcons,
    {
      provider = "",
    },
  }
end

local function current_indent()
  return vim.bo.expandtab and fn.shiftwidth() or vim.bo.tabstop
end

local function indent_part(h)
  local utils = require("heirline.utils")

  local IndentBlock = {
    init = function(self)
      self.use_spaces = vim.bo.expandtab
      self.indent_size = current_indent()
    end,

    condition = h.is_file,

    on_click = h.click("indent", {
      -- Next size: 2, 4, 8
      l = function()
        local sizes = { 2, 4, 8 }
        local current = current_indent()
        local size = sizes[1]

        for i, s in ipairs(sizes) do
          if s == current then
            size = sizes[i % #sizes + 1]
          end
        end

        if vim.bo.expandtab then
          vim.bo.shiftwidth = size
        else
          vim.bo.tabstop = size
        end
      end,
      r = function()
        if vim.bo.expandtab then
          -- Keep the indent width when 'shiftwidth' no longer applies
          vim.bo.tabstop = fn.shiftwidth()
          vim.bo.shiftwidth = 0
        end

        vim.bo.expandtab = not vim.bo.expandtab
      end,
    }),
  }

  local IndentIcon = {
    provider = "\u{f0276} ",

    hl = { fg = "green" },
  }

  local IndentIndicator = {
    {
      provider = function(self)
        return self.indent_size .. " "
      end,
    },
    {
      provider = function(self)
        return self.use_spaces and "SPC" or "TAB"
      end,

      hl = function(self)
        return {
          fg = self.use_spaces and "green" or "red",
        }
      end,
    },
  }

  return utils.insert(IndentBlock, h.Separator, IndentIcon, IndentIndicator)
end

function M.build()
  local h = require("plugins.normal.ui.statusline.util")
  local right = {}

  vim.list_extend(right, transient_part(h))
  vim.list_extend(right, {
    lsp_part(h),
    toggles_part(h),
    indent_part(h),
  })
  vim.list_extend(right, require("plugins.normal.ui.statusline.stats").build(h))

  return right
end

return M
