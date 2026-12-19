local fn = vim.fn

local M = {}

local function workdir_part(h)
  local WorkDirIcon = {
    provider = require("base.constants.icons").kinds.Folder .. " ",

    hl = { fg = "blue" },
  }

  local function path(shorten)
    return function(self)
      local cwd = shorten and fn.pathshorten(self.cwd) or self.cwd
      local trail = self.cwd:sub(-1) == "/" and "" or "/"

      return self.indicator .. cwd .. trail .. "  "
    end
  end

  return {
    init = function(self)
      self.indicator = (fn.haslocaldir(0) == 1 and "(L) " or "")
      self.cwd = fn.fnamemodify(fn.getcwd(0), ":~")
    end,

    on_click = h.click("cwd", {
      l = function()
        require("oil").open(fn.getcwd(0))
      end,
    }),

    hl = { fg = "subtle", bold = false },

    -- Shrinks first: full path, shortened path, hidden
    flexible = 1,

    { WorkDirIcon, { provider = path(false) } },
    { WorkDirIcon, { provider = path(true) } },
    {
      -- evaluates to "", hiding the component
      provider = "",
    },
  }
end

local function ssh_part()
  return {
    condition = function()
      return vim.env.SSH_CONNECTION ~= nil
    end,

    init = function(self)
      self.host = self.host or vim.uv.os_gethostname()
    end,

    {
      provider = " \u{f048b} ",

      hl = { fg = "purple" },
    },
    {
      provider = function(self)
        return self.host .. " "
      end,
    },
  }
end

function M.build()
  local h = require("plugins.normal.ui.statusline.util")
  local lib = require("heirline-components.all")

  return {
    workdir_part(h),
    lib.component.virtual_env(),
    ssh_part(),
  }
end

return M
