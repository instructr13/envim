local M = {}

function M.setup()
  require("base.core.options")
  require("base.editor.autocommand")
  require("base.editor.keymap")

  require("base.core.bootstrap").setup()

  if not vim.g.vscode then
    require("base.colors").set_colorscheme()
    require("base.editor.column").setup()
    require("base.lsp").setup()
  end

  require("base.editor").cd()
end

return M
