local M = {}

local function concat(...)
  return vim.iter({ ... }):flatten():totable()
end

-- Read-only tool windows
local tool = {
  "help",
  "man",
  "qf",
  "checkhealth",
  "startuptime",
  "grug-far",
}

-- Plugin panels that own their window
local panel = {
  "DiffviewFiles",
  "DiffviewFileHistory",
  "time-machine-list",
}

local explorer = { "oil" }

-- Purpose-specific sets, derived from the groups above
M.filetypes = {
  tool = tool,
  panel = panel,
  quit_with_q = concat(tool, "query"),
  ignore_buf_change = concat(tool, "query", panel, explorer),
  no_statuscol = concat(explorer, panel),
  no_scrollbar = concat(tool, explorer, panel, "fzf"),
}

-- Treesitter and other per-buffer highlighting are skipped at this size
M.large_file = 100 * 1024

-- Loaded buffers are measured by content so unnamed/stdin ones count too
function M.is_large(buf)
  buf = buf or 0

  if vim.api.nvim_buf_is_loaded(buf) then
    local bytes =
      vim.api.nvim_buf_get_offset(buf, vim.api.nvim_buf_line_count(buf))

    return bytes >= M.large_file
  end

  local name = vim.api.nvim_buf_get_name(buf)
  local stat = name ~= "" and vim.uv.fs_stat(name) or nil

  return stat ~= nil and stat.size >= M.large_file
end

return M
