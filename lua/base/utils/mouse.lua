local M = {}

local ns = vim.api.nvim_create_namespace("mouse_picker")
local timer = vim.uv.new_timer()

local function insert()
  if vim.bo.filetype == "fzf" and vim.fn.mode() ~= "t" then
    vim.cmd.startinsert()
  end
end

local function stop()
  timer:stop()
  vim.on_key(nil, ns)
end

---Wrap a function that opens an fzf-lua picker so it works from a click.
---fzf-lua's own startinsert is undone by the mouse release that follows the
---press, which would leave the picker in terminal-Normal mode.
---@param open fun()
---@return fun()
function M.picker(open)
  return function()
    open()

    -- Released before the picker opened, or after
    vim.defer_fn(insert, 50)
    vim.on_key(function(key)
      if vim.fn.keytrans(key):find("Release", 1, true) then
        stop()
        vim.schedule(insert)
      end
    end, ns)
    timer:start(2000, 0, vim.schedule_wrap(stop))
  end
end

return M
