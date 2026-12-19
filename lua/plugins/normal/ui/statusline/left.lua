local api, fn = vim.api, vim.fn

local M = {}

local function file_part(h)
  local lib = require("heirline-components.all")
  local utils = require("heirline.utils")

  local FileType = utils.insert(
    {
      on_click = h.click("filetype", {
        l = h.picker(function()
          require("fzf-lua").filetypes()
        end),
      }),
    },
    lib.component.file_info({
      file_icon = false,
      filetype = {
        padding = { right = 1 },
      },
      surround = false,
      file_read_only = false,
    })
  )

  -- The name is in dropbar's winbar; show it here only where dropbar is not
  local FileName = {
    condition = function()
      return vim.wo.winbar == ""
        and vim.bo.buftype == ""
        and api.nvim_buf_get_name(0) ~= ""
    end,

    provider = function()
      return fn.fnamemodify(api.nvim_buf_get_name(0), ":~:.") .. " "
    end,

    hl = { fg = "text" },
  }

  local FileFlags = {
    condition = h.is_file,

    {
      on_click = h.click("write", {
        l = function()
          local ok, err = pcall(vim.cmd.update)

          if not ok then
            vim.notify(err, vim.log.levels.ERROR)
          end
        end,
      }),

      -- Without BufModifiedSet (removed in 0.13), no cache: OptionSet does not
      -- fire for 'modified'
      update = vim.fn.exists("##BufModifiedSet") == 1
          and { "BufModifiedSet", "BufEnter" }
        or nil,

      provider = "\u{ebb4}",
      hl = function()
        local fg = vim.bo.modified and "green" or "faint"

        return { fg = fg }
      end,
    },
    {
      condition = function()
        return not vim.bo.modifiable or vim.bo.readonly
      end,

      provider = " \u{ea75}",
      hl = { fg = "orange" },
    },
  }

  local LeftSeparator = {
    condition = function()
      return vim.bo.buftype ~= "terminal"
    end,

    h.Separator,
  }

  return { FileType, FileName, FileFlags, LeftSeparator }
end

local function quickfix_part(h)
  local utils = require("heirline.utils")

  local QuickFixBlock = {
    condition = function()
      return vim.bo.buftype == "quickfix"
    end,

    on_click = h.click("quickfix", {
      l = function()
        local info = fn.getwininfo(api.nvim_get_current_win())[1]

        require("quicker").toggle({ loclist = info and info.loclist == 1 })
      end,
    }),

    init = function(self)
      local info = fn.getwininfo(api.nvim_get_current_win())[1]
      local what = { items = 1, idx = 0 }
      local list = info and info.loclist == 1 and fn.getloclist(0, what)
        or fn.getqflist(what)
      local seen = {}

      self.loclist = info and info.loclist == 1
      self.current = 0
      self.count = 0
      self.files = 0

      for n, item in ipairs(list.items or {}) do
        if item.valid == 1 then
          self.count = self.count + 1

          if n == list.idx then
            self.current = self.count
          end

          if not seen[item.bufnr] then
            seen[item.bufnr] = true
            self.files = self.files + 1
          end
        end
      end
    end,
  }

  local QuickFixIcon = {
    provider = " \u{eab3} ",

    hl = { fg = "green" },
  }

  local QuickFixText = {
    {
      provider = function(self)
        return self.loclist and "LL" or "QF"
      end,
    },
    {
      provider = " \u{f460} ",

      hl = { fg = "muted" },
    },
    {
      provider = function(self)
        return self.current
      end,

      hl = { bold = true },
    },
    {
      provider = " of ",

      hl = { fg = "muted" },
    },
    {
      provider = function(self)
        return self.count
      end,

      hl = { bold = true },
    },
    {
      condition = function(self)
        return self.files ~= 0
      end,

      {
        provider = " in ",

        hl = { fg = "muted" },
      },
      {
        provider = function(self)
          return self.files .. " "
        end,
      },
      {
        provider = function(self)
          return "file" .. (self.files > 1 and "s" or "")
        end,

        hl = { fg = "muted" },
      },
    },
  }

  return utils.insert(QuickFixBlock, QuickFixIcon, QuickFixText, h.Separator)
end

-- Added / changed / removed lines, each shown only when non-zero
local function diff_part(key, sign, color)
  return {
    condition = function()
      local status = vim.b.gitsigns_status_dict

      return status ~= nil and (status[key] or 0) > 0
    end,

    provider = function()
      return " " .. sign .. " " .. vim.b.gitsigns_status_dict[key]
    end,

    hl = { fg = color },
  }
end

local function git_part(h)
  -- gitsigns updates its status asynchronously, without a redraw
  api.nvim_create_autocmd("User", {
    group = api.nvim_create_augroup("heirline_gitsigns", { clear = true }),
    pattern = { "GitSignsUpdate", "GitSignsChanged" },
    callback = vim.schedule_wrap(function()
      vim.cmd.redrawstatus()
    end),
  })

  local GitBranch = {
    on_click = h.click("git_branch", {
      l = h.picker(function()
        require("fzf-lua").git_branches()
      end),
      r = function()
        vim.cmd.Neogit()
      end,
    }),

    {
      provider = "\u{f418} ",

      hl = { fg = "orange" },
    },
    {
      provider = function()
        local status = vim.b.gitsigns_status_dict

        return status and status.head or vim.b.gitsigns_head or ""
      end,

      hl = { fg = "text" },
    },
  }

  local GitDiff = {
    condition = h.is_file,

    on_click = h.click("git_diff", {
      l = function()
        require("gitsigns").setqflist("all")
      end,
    }),

    diff_part("added", "\u{eadc}", "green"),
    diff_part("changed", "\u{eade}", "yellow"),
    diff_part("removed", "\u{eadf}", "red"),
  }

  return {
    condition = require("heirline.conditions").is_git_repo,

    h.Space,
    GitBranch,
    GitDiff,
    h.Space,
    h.Separator,
  }
end

local function terminal_part(h)
  local utils = require("heirline.utils")

  local TerminalBlock = {
    condition = function()
      return vim.bo.buftype == "terminal"
    end,

    update = { "TermOpen", "BufEnter" },
  }

  local TerminalIcon = {
    provider = "\u{ea85} ",
    hl = { fg = "green" },
  }

  local TerminalName = {
    provider = function()
      local tname, _ = api.nvim_buf_get_name(0):gsub(".*:", "")

      return tname
    end,
  }

  return utils.insert(TerminalBlock, TerminalIcon, TerminalName, h.Space)
end

local function help_part(h)
  local utils = require("heirline.utils")

  local HelpBlock = {
    condition = function()
      return vim.bo.filetype == "help"
    end,
  }

  local HelpIcon = {
    provider = "\u{ebaf} ",
    hl = { fg = "blue" },
  }

  local HelpFileName = {
    provider = function()
      local filename = api.nvim_buf_get_name(0)

      return fn.fnamemodify(filename, ":t")
    end,
  }

  return utils.insert(HelpBlock, HelpIcon, HelpFileName, h.Space)
end

function M.build()
  local h = require("plugins.normal.ui.statusline.util")
  local left = { require("heirline-components.all").component.mode() }

  vim.list_extend(left, file_part(h))
  vim.list_extend(left, {
    quickfix_part(h),
    git_part(h),
    terminal_part(h),
    help_part(h),
  })

  return left
end

return M
