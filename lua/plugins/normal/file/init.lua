return {
  {
    "stevearc/oil.nvim",

    dependencies = { "nvim-tree/nvim-web-devicons" },

    lazy = false,

    opts = function()
      local function parse_output(proc)
        local ok, result = pcall(proc.wait, proc)
        local ret = {}
        if ok and result.code == 0 then
          for line in
            vim.gsplit(result.stdout, "\n", { plain = true, trimempty = true })
          do
            ret[line:gsub("/$", "")] = true
          end
        end
        return ret
      end

      local function git(args, cwd)
        local cmd = { "git", "-c", "core.quotepath=off" }
        vim.list_extend(cmd, args)
        local ok, proc = pcall(vim.system, cmd, { cwd = cwd, text = true })
        return ok and proc or nil
      end

      local empty = { ignored = {}, tracked = {} }

      local function new_git_status()
        return setmetatable({}, {
          __index = function(self, key)
            local ret = empty

            if vim.fn.executable("git") == 1 and vim.fs.root(key, ".git") then
              local ignored = git({
                "ls-files",
                "--ignored",
                "--exclude-standard",
                "--others",
                "--directory",
              }, key)
              local tracked = git({ "ls-tree", "HEAD", "--name-only" }, key)
              ret = {
                ignored = ignored and parse_output(ignored) or {},
                tracked = tracked and parse_output(tracked) or {},
              }
              -- unborn HEAD: fall back to the index so staged dotfiles show
              if next(ret.tracked) == nil then
                local staged = git({ "ls-files", "--cached" }, key)
                for path in pairs(staged and parse_output(staged) or {}) do
                  ret.tracked[path:match("^[^/]+")] = true
                end
              end
            end

            rawset(self, key, ret)
            return ret
          end,
        })
      end

      local git_status = new_git_status()

      -- Clear git status cache on refresh
      local refresh = require("oil.actions").refresh
      local orig_refresh = refresh.callback

      refresh.callback = function(...)
        git_status = new_git_status()

        orig_refresh(...)
      end

      vim.api.nvim_create_autocmd("User", {
        pattern = "OilMutationComplete",
        callback = function()
          git_status = new_git_status()
        end,
      })

      return {
        delete_to_trash = true,
        skip_confirm_for_simple_edits = true,
        watch_for_changes = true,
        keymaps = {
          ["gd"] = {
            desc = "Toggle file detail view",
            callback = function()
              vim.w.oil_detail = not vim.w.oil_detail

              if vim.w.oil_detail then
                require("oil").set_columns({
                  "icon",
                  "permissions",
                  "size",
                  "mtime",
                })
              else
                require("oil").set_columns({ "icon" })
              end
            end,
          },
        },
        win_options = {
          number = false,
          relativenumber = false,
          signcolumn = "yes:2",
        },
        view_options = {
          is_hidden_file = function(name, bufnr)
            local dir = require("oil").get_current_dir(bufnr)
            local is_dotfile = vim.startswith(name, ".") and name ~= ".."
            -- if no local directory (e.g. for ssh connections), just hide dotfiles
            if not dir then
              return is_dotfile
            end
            -- dotfiles are considered hidden unless tracked
            if is_dotfile then
              return not git_status[dir].tracked[name]
            else
              -- Check if file is gitignored
              return git_status[dir].ignored[name]
            end
          end,
        },
      }
    end,
  },
  {
    "refractalize/oil-git-status.nvim",

    lazy = true,

    ft = "oil",

    dependencies = { "stevearc/oil.nvim" },

    opts = {},
  },
  {
    "maelwalser/oil-bar.nvim",

    dependencies = { "stevearc/oil.nvim" },

    opts = {
      keymap = [[\]],
    },
  },
}
