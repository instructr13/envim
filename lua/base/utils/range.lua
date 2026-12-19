local M = {}

---LSP-style range of a user command's line range, nil without one
---@param args { range: integer, line1: integer, line2: integer }
---@return { start: integer[], ["end"]: integer[] }?
function M.from_command(args)
  if args.range == 0 then
    return nil
  end

  local last = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)

  return {
    start = { args.line1, 0 },
    ["end"] = { args.line2, #last[1] },
  }
end

return M
