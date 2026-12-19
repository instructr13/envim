local M = {}

---@param mode string|string[]
---@param key string
---@param action string|function
---@param desc? string|table description, or the opts table itself
---@param opts? table
function M.keymap(mode, key, action, desc, opts)
  if type(desc) == "table" then
    opts, desc = desc, nil
  end

  opts =
    vim.tbl_extend("force", opts or {}, { desc = desc or opts and opts.desc })

  vim.keymap.set(mode, key, action, opts)
end

-- Create a keymap function with a shared key prefix and options.
---@param behavior "append" the given key is appended to `omit_key`
---@param mode string|string[]
---@param omit_key string
---@param omit_opts? table
function M.omit(behavior, mode, omit_key, omit_opts)
  if behavior ~= "append" then
    error("Unknown behavior: " .. tostring(behavior))
  end

  return function(key, action, desc, opts)
    if type(desc) == "table" then
      opts, desc = desc, nil
    end

    M.keymap(
      mode,
      omit_key .. key,
      action,
      desc,
      vim.tbl_extend("force", omit_opts or {}, opts or {})
    )
  end
end

return M
