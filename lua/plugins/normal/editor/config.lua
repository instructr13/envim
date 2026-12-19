local M = {}

local path_cmdline_types = {
  file = true,
  dir = true,
  file_in_path = true,
  dir_in_path = true,
}

local closers = {
  [")"] = true,
  ["]"] = true,
  ["}"] = true,
  ['"'] = true,
  ["'"] = true,
  ["`"] = true,
}

local openers = {
  ["("] = true,
  ["["] = true,
  ["{"] = true,
  ['"'] = true,
  ["'"] = true,
  ["`"] = true,
}

-- Step over the character next to the cursor. Unlike mini.keymap's
-- jump_after_close it never searches ahead, so <Tab> keeps indenting
---@param set table<string, boolean>
---@param offset integer 0: character after the cursor, -1: before it
---@param key string
local function step_over(set, offset, key)
  return {
    condition = function()
      if vim.fn.mode() ~= "i" then
        return false
      end

      local col = vim.fn.col(".") + offset

      return col >= 1
        and set[vim.api.nvim_get_current_line():sub(col, col)] == true
    end,
    action = function()
      return key
    end,
  }
end

function M.tab_init()
  local map_multistep = require("mini.keymap").map_multistep

  map_multistep({ "i", "s" }, "<Tab>", {
    "vimsnippet_next",
    step_over(closers, 0, "<Right>"),
  }, { desc = "Next snippet tabstop or step over closing character" })

  map_multistep({ "i", "s" }, "<S-Tab>", {
    "vimsnippet_prev",
    step_over(openers, -1, "<Left>"),
  }, { desc = "Previous snippet tabstop or step back over opening character" })
end

-- <A-1> .. <A-9>, <A-0>: accept the Nth completion item
---@return table<string, table>
function M.blink_accept_keys()
  local keys = {}

  for i = 1, 10 do
    keys[("<A-%d>"):format(i % 10)] = {
      function(cmp)
        return cmp.accept({ index = i })
      end,
      "fallback",
    }
  end

  return keys
end

-- Icon and highlight for a blink.cmp item: devicons / folder icon for file
-- paths (Path source and :e-style cmdline completion), kind icons otherwise
---@return string icon, string? hl
function M.blink_kind_icon(ctx)
  local icons = require("base.constants.icons").kinds
  local is_path = ctx.source_id == "path"
    or (
      ctx.source_id == "cmdline"
      and path_cmdline_types[vim.fn.getcmdcompltype()]
    )

  if is_path then
    if vim.endswith(ctx.label, "/") then
      return icons.Folder, "Directory"
    end

    local icon, hl = require("nvim-web-devicons").get_icon(
      vim.fs.basename(ctx.label),
      nil,
      { default = false }
    )

    if icon then
      return icon, hl
    end

    return icons.File, ctx.kind_hl
  end

  return icons[ctx.kind] or ctx.kind_icon, ctx.kind_hl
end

-- blink.cmp keymap action: scroll the window under the mouse pointer
---@param direction 1|-1
function M.blink_mouse_scroll(direction)
  return function(cmp)
    -- Internal modules: degrade to the default wheel behavior if renamed
    local ok_menu, menu_mod =
      pcall(require, "blink.cmp.completion.windows.menu")
    local ok_docs, docs_mod =
      pcall(require, "blink.cmp.completion.windows.documentation")

    if not (ok_menu and ok_docs) then
      return
    end

    local winid = vim.fn.getmousepos().winid
    local menu = menu_mod.win:get_win()
    local docs = docs_mod.win:get_win()

    if menu and winid == menu then
      -- Scroll the view; the selection (the window's cursor line) only moves
      -- when it would leave the window
      vim.schedule(function()
        if not vim.api.nvim_win_is_valid(menu) then
          return
        end

        local before = vim.api.nvim_win_get_cursor(menu)[1]

        vim.api.nvim_win_call(menu, function()
          vim.cmd.normal({
            args = { "3" .. (direction > 0 and "\5" or "\25") },
            bang = true,
          })
        end)

        local after = vim.api.nvim_win_get_cursor(menu)[1]

        if after ~= before then
          pcall(function()
            require("blink.cmp.completion.list").select(after, {
              auto_insert = false,
            })
          end)
        end
      end)

      return true
    end

    if docs and winid == docs then
      return direction > 0 and cmp.scroll_documentation_down(3)
        or cmp.scroll_documentation_up(3)
    end
  end
end

function M.clasp_init()
  local keymap = require("base.utils.keymap").keymap

  -- Insert only: Normal <C-e> stays the built-in scroll
  keymap("i", "<C-e>", function()
    require("clasp").wrap("next", function(nodes)
      local n = {}

      for _, node in ipairs(nodes) do
        if node.end_row == vim.api.nvim_win_get_cursor(0)[1] - 1 then
          table.insert(n, node)
        end
      end

      return n
    end)
  end, "Wrap next")

  keymap({ "n", "i" }, "<C-;>", function()
    require("clasp").wrap("prev")
  end, "Wrap previous")
end

function M.matchup_init()
  vim.g.matchup_matchparen_offscreen = {}

  vim.g.matchup_matchparen_deferred = 1
  vim.g.matchup_surround_enabled = 1

  vim.g.matchup_treesitter_enable_quotes = true
  vim.g.matchup_treesitter_disable_virtual_text = true
  vim.g.matchup_treesitter_include_match_words = true
end

function M.todo_comment()
  local keymap = require("base.utils.keymap").keymap

  keymap("n", "]t", function()
    require("todo-comments").jump_next()
  end, "Next todo comment")

  keymap("n", "[t", function()
    require("todo-comments").jump_prev()
  end, "Previous todo comment")

  local tree_comment = require("tree-comment")
  local folkified_keywords, colors =
    tree_comment.folkify_keywords(tree_comment.get_keywords())

  require("todo-comments").setup({
    keywords = folkified_keywords,
    colors = colors,
    highlight = { keyword = "wide_fg", after = "" },
  })
end

return M
