local api, fs, uv = vim.api, vim.fs, vim.uv

local M = {}

-- cd to the project root (or the file's directory when started from $HOME)
-- once, for the first real file opened
function M.cd()
  local augroup = api.nvim_create_augroup("CdToRoot", { clear = true })

  api.nvim_create_autocmd("BufWinEnter", {
    group = augroup,
    callback = function(e)
      local name = api.nvim_buf_get_name(e.buf)

      if name == "" or vim.bo[e.buf].buftype ~= "" then
        return
      end

      local file = fs.abspath(name)
      local stat = uv.fs_stat(file)

      if stat == nil or stat.type ~= "file" then
        return
      end

      api.nvim_del_augroup_by_id(augroup)

      local root = fs.root(file, ".git")

      if root then
        vim.cmd.cd(root)

        return
      end

      local cwd = uv.cwd()

      if cwd and fs.normalize(cwd) == vim.env.HOME then
        vim.cmd.cd(fs.dirname(file))
      end
    end,
  })
end

local function apply_fold(win, expr)
  -- keep 'foldmethod'=diff
  if vim.wo[win].diff then
    return
  end

  vim.wo[win][0].foldmethod = expr and "expr" or "manual"
  vim.wo[win][0].foldexpr = expr or "0"
end

---Set the fold method of `bufnr`, now and whenever a window shows it.
---@param bufnr integer
---@param expr? string 'foldexpr'; nil falls back to manual folds
function M.set_foldexpr(bufnr, expr)
  vim.b[bufnr].fold_expr = expr

  for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
    apply_fold(win, expr)
  end
end

-- Window-local fold options are lost for buffers loaded in the background
api.nvim_create_autocmd("BufWinEnter", {
  group = api.nvim_create_augroup("buffer_fold_expr", { clear = true }),
  callback = function(e)
    local expr = vim.b[e.buf].fold_expr

    if expr then
      apply_fold(api.nvim_get_current_win(), expr)
    end
  end,
})

return M
