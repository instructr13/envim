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

      -- Floating windows are previews (fzf-lua), not the file being opened
      if
        name == ""
        or vim.bo[e.buf].buftype ~= ""
        or not vim.bo[e.buf].buflisted
        or api.nvim_win_get_config(0).relative ~= ""
      then
        return
      end

      local file = fs.abspath(name)
      local stat = uv.fs_stat(file)

      -- `nvim new_file.lua` has no file yet, but its directory is a project
      if stat then
        if stat.type ~= "file" then
          return
        end
      else
        local dir = uv.fs_stat(fs.dirname(file))

        if not (dir and dir.type == "directory") then
          return
        end
      end

      api.nvim_del_augroup_by_id(augroup)

      local root = fs.root(file, ".git")

      if root then
        vim.fn.chdir(root)

        return
      end

      local cwd = uv.cwd()

      if cwd and fs.normalize(cwd) == fs.normalize(vim.env.HOME) then
        vim.fn.chdir(fs.dirname(file))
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
  vim.w[win].managed_fold = expr ~= nil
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

-- Window-local fold options are lost for buffers loaded in the background, and
-- stay behind when a window moves on to a buffer without managed folds
api.nvim_create_autocmd("BufWinEnter", {
  group = api.nvim_create_augroup("buffer_fold_expr", { clear = true }),
  callback = function(e)
    local expr = vim.b[e.buf].fold_expr

    local win = api.nvim_get_current_win()

    if expr or vim.w[win].managed_fold then
      apply_fold(win, expr)
    end
  end,
})

return M
