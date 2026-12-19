local M = {}

function M.opts()
  local builtin = require("statuscol.builtin")

  return {
    bt_ignore = { "nofile", "terminal" },
    ft_ignore = require("base.constants.buffers").filetypes.no_statuscol,
    relculright = true,
    segments = {
      {
        -- Code action available on the line (base.lsp.code_action)
        sign = {
          namespace = { "code_action_sign" },
          colwidth = 1,
          maxwidth = 1,
        },
        click = "v:lua.ScSa",
      },
      {
        text = { builtin.lnumfunc, " " },
        click = "v:lua.ScLa",
      },
      {
        sign = {
          text = { ".*" }, -- extmark signs (vim.diagnostic) have no name
          auto = true,
          wrap = true,
        },
      },
      {
        text = { builtin.foldfunc },
        click = "v:lua.ScFa",
      },
      { text = { " " } },
      {
        sign = {
          namespace = { "gitsigns" },
          colwidth = 1,
        },
        click = "v:lua.ScSa",
      },
      { text = { require("base.constants.icons").indent_bar } },
    },
    clickhandlers = {
      code_action_sign = function(args)
        if args.button == "l" then
          require("base.utils.mouse").picker(function()
            require("tiny-code-action").code_action({})
          end)()
        end
      end,
    },
  }
end

return M
