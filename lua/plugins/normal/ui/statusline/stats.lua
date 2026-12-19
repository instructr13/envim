local api, fn = vim.api, vim.fn

local M = {}

-- Character count for prose; Japanese has no word boundaries to count
local prose = { "markdown", "text", "gitcommit", "typst", "tex", "org" }

local function char_count_part(h)
  return {
    condition = function()
      return vim.list_contains(prose, vim.bo.filetype)
        and not require("base.constants.buffers").is_large(0)
    end,

    update = { "TextChanged", "TextChangedI", "BufEnter" },

    h.Separator,
    {
      provider = function()
        return fn.wordcount().chars
      end,
    },
    {
      provider = "chars",

      hl = { fg = "faint" },
    },
  }
end

local function binary_size(bytes)
  if bytes < 1024 then
    return { size = math.max(bytes, 0), postfix = "B" }
  elseif bytes < 1024 * 1024 then
    return { size = math.floor(bytes / 1024 * 100 + 0.5) / 100, postfix = "KiB" }
  end

  return {
    size = math.floor(bytes / 1024 ^ 2 * 100 + 0.5) / 100,
    postfix = "MiB",
  }
end

local function file_size_part(h)
  api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
    group = api.nvim_create_augroup("heirline_filesize", { clear = true }),
    callback = function(e)
      vim.b[e.buf].file_size = fn.getfsize(api.nvim_buf_get_name(e.buf))
    end,
  })

  local large_file = require("base.constants.buffers").large_file

  return {
    -- The size only changes with these events
    update = { "BufReadPost", "BufWritePost", "BufEnter", "BufWinEnter" },

    init = function(self)
      if vim.b.file_size == nil then
        vim.b.file_size = fn.getfsize(api.nvim_buf_get_name(0))
      end

      self.large = vim.b.file_size >= large_file
      self.fsize = binary_size(vim.b.file_size)
    end,

    condition = h.is_file,

    h.Separator,
    {
      provider = function(self)
        return self.fsize.size
      end,
    },
    {
      provider = function(self)
        return self.fsize.postfix
      end,

      hl = function(self)
        return { fg = self.large and "yellow" or "faint" }
      end,
    },
  }
end

local function encoding_part(h)
  local default_fileformat = fn.has("win32") == 1 and "dos" or "unix"
  local line_endings = { unix = "LF", dos = "CRLF", mac = "CR" }

  -- Shown only when it differs from the platform's usual UTF-8 / line ending
  return {
    condition = h.is_file,

    init = function(self)
      local enc = vim.bo.fileencoding ~= "" and vim.bo.fileencoding
        or vim.o.encoding
      local labels = {}

      if enc ~= "utf-8" then
        table.insert(labels, enc:upper())
      end

      if vim.bo.bomb then
        table.insert(labels, "BOM")
      end

      if vim.bo.fileformat ~= default_fileformat then
        table.insert(labels, line_endings[vim.bo.fileformat])
      end

      self.label = table.concat(labels, " ")
    end,

    {
      on_click = h.click("fileformat", {
        l = h.picker(function()
          local buf = api.nvim_get_current_buf()

          vim.ui.select(
            { "unix", "dos", "mac" },
            { prompt = "File format" },
            function(choice)
              if choice and api.nvim_buf_is_valid(buf) then
                vim.bo[buf].fileformat = choice
                vim.cmd.redrawstatus()
              end
            end
          )
        end),
      }),

      provider = function(self)
        return self.label ~= "" and " " .. self.label or ""
      end,

      hl = { fg = "yellow" },
    },
  }
end

-- %v is the screen column: %c counts bytes, which is off for CJK text
local function ruler_part(h)
  local function faint(text)
    return { provider = text, hl = { fg = "faint" } }
  end

  return {
    condition = function()
      return h.is_file() or vim.bo.buftype == "help"
    end,

    h.Separator,
    {
      -- Static %-items are evaluated by Neovim, so the result can stay cached
      update = { "ColorScheme" },

      faint("\u{ea9c} "),
      { provider = "%2v" },
      faint(", "),
      { provider = "%3L" },
      faint("LOC"),
      faint(", "),
      { provider = "%3p" },
      faint("%%"),
    },
  }
end

function M.build(h)
  return {
    char_count_part(h),
    file_size_part(h),
    encoding_part(h),
    ruler_part(h),
  }
end

return M
