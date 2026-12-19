local api, fn = vim.api, vim.fn

local M = {}

-- Winbar on nvim-treesitter-context's background, with symbol names colored
-- like their kind icons
local function set_hl()
  local hl = require("base.colors").hl

  local bg = hl("TreesitterContext").bg or hl("NormalFloat").bg

  api.nvim_set_hl(0, "WinBar", { fg = hl("Normal").fg, bg = bg })
  api.nvim_set_hl(0, "WinBarNC", { fg = hl("Comment").fg, bg = bg })
  api.nvim_set_hl(0, "DropBarFileName", { bold = true })

  for name in pairs(api.nvim_get_hl(0, {})) do
    local kind = name:match("^DropBarIconKind(.+)$")

    if kind and not kind:match("NC$") then
      api.nvim_set_hl(0, "DropBarKind" .. kind, { link = name })
    end
  end
end

local function enabled(buf, win)
  if buf == nil or buf == 0 then
    buf = api.nvim_get_current_buf()
  end

  if
    not api.nvim_buf_is_valid(buf)
    or not api.nvim_win_is_valid(win)
    or fn.win_gettype(win) ~= ""
    or vim.wo[win].winbar ~= ""
    or vim.list_contains(
      require("base.constants.buffers").filetypes.tool,
      vim.bo[buf].filetype
    )
  then
    return false
  end

  if
    api.nvim_buf_get_offset(buf, api.nvim_buf_line_count(buf)) > 1024 * 1024
  then
    return false
  end

  return vim.bo[buf].filetype == "oil"
    or vim.bo[buf].buftype == "terminal"
    or vim.bo[buf].filetype == "markdown"
    or vim.treesitter.get_parser(buf, nil, { error = false }) ~= nil
    or not vim.tbl_isempty(vim.lsp.get_clients({
      bufnr = buf,
      method = "textDocument/documentSymbol",
    }))
end

-- oil:// buffers: relative to cwd when inside it, else the full path
local function path_root(buf, win)
  local name = api.nvim_buf_get_name(buf)
  local ok, cwd = pcall(fn.getcwd, win)

  cwd = ok and cwd or fn.getcwd()

  if not vim.startswith(name, "oil://") then
    return cwd
  end

  local dir = name:gsub("^%S+://", "", 1)

  if vim.fs.relpath(cwd, dir) then
    return cwd
  end

  while dir ~= vim.fs.dirname(dir) do
    dir = vim.fs.dirname(dir)
  end

  return dir
end

function M.opts()
  local sources = require("dropbar.sources")
  local utils = require("dropbar.utils")

  -- Highlight the file name (the modified flag is in the statusline)
  local path = {
    get_symbols = function(buf, win, cursor)
      local symbols = sources.path.get_symbols(buf, win, cursor)
      local file = symbols[#symbols]

      if file and vim.bo[buf].buftype == "" then
        file.name_hl = "DropBarFileName"
      end

      return symbols
    end,
  }

  local symbols = {}

  for kind, icon in pairs(require("base.constants.icons").kinds) do
    -- Keep dropbar's own folder icon for paths
    if kind ~= "Folder" then
      symbols[kind] = icon .. " "
    end
  end

  return {
    icons = {
      kinds = { symbols = symbols },
    },
    bar = {
      enable = function(buf, win, _)
        return enabled(buf, win)
      end,
      sources = function(buf, _)
        if vim.bo[buf].buftype == "terminal" then
          return { sources.terminal }
        end

        if vim.bo[buf].filetype == "oil" then
          return { path }
        end

        if vim.bo[buf].filetype == "markdown" then
          return { path, sources.markdown }
        end

        return {
          path,
          utils.source.fallback({ sources.lsp, sources.treesitter }),
        }
      end,
    },
    sources = {
      path = { relative_to = path_root },
    },
  }
end

function M.setup(opts)
  require("dropbar").setup(opts)
  set_hl()

  -- After dropbar has redefined its own groups
  require("base.colors").on_change("dropbar_hl", set_hl, { schedule = true })
end

return M
