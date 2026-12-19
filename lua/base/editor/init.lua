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

return M
