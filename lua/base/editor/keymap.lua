-- Non-plugin-related keymaps

local keymap = require("base.utils.keymap").keymap
local constants = require("base.constants.buffers")

keymap({ "n", "x" }, "<Space>", "<Nop>", "Leader")

vim.g.mapleader = " "
vim.g.maplocalleader = ","

local bufnr_keymap = function(bufnr)
  keymap("n", "<leader>" .. bufnr, function()
    local ok, bufferline = pcall(require, "bufferline")

    if ok then
      bufferline.go_to(bufnr)

      return
    end

    local buf = vim.fn.getbufinfo({ buflisted = 1 })[bufnr]

    if buf then
      vim.api.nvim_set_current_buf(buf.bufnr)
    end
  end, "Buffer #" .. bufnr)
end

for i = 1, 9 do
  bufnr_keymap(i)
end

local function cycle_buffer(cmd)
  return function()
    if
      vim.list_contains(constants.filetypes.ignore_buf_change, vim.bo.filetype)
    then
      return
    end

    pcall(vim.cmd, { cmd = cmd, count = vim.v.count1 })
  end
end

local bnext, bprevious = cycle_buffer("bnext"), cycle_buffer("bprevious")

keymap("n", "<Tab>", bnext, "Next Buffer")
keymap("n", "<S-Tab>", bprevious, "Previous Buffer")
keymap("n", "]b", bnext, "Next Buffer")
keymap("n", "[b", bprevious, "Previous Buffer")

-- join lines without moving the cursor (keeps the count, unlike `mzJ`z`)
keymap("n", "J", function()
  if not vim.bo.modifiable then
    return vim.notify("Buffer is not modifiable", vim.log.levels.WARN)
  end

  local view = vim.fn.winsaveview()

  vim.cmd.normal({ args = { math.max(vim.v.count1, 2) .. "J" }, bang = true })
  vim.fn.winrestview(view)
end, "Join lines")

-- better terminal esc
keymap("t", "<esc><esc>", [[<C-\><C-n>]], "Escape from Terminal")

-- split undo with
local function split_undo_keymap(key)
  keymap("i", key, key .. "<C-g>u", "Insert " .. key .. " and split undo")
end

for _, key in ipairs({ ";", ",", "!", ".", "?", "_" }) do
  split_undo_keymap(key)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("quit_with_q", { clear = true }),
  pattern = constants.filetypes.quit_with_q,
  callback = function(e)
    keymap("n", "q", function()
      if not pcall(vim.cmd.close) then
        vim.cmd.bdelete()
      end
    end, "Quit", { buffer = e.buf, nowait = true })
  end,
})

keymap(
  "n",
  "gl",
  vim.diagnostic.open_float,
  "Show diagnostics in a floating window"
)

keymap("c", "<C-f>", "<Nop>", "Disable command-line window")

keymap("n", "<esc>", function()
  vim.cmd.nohlsearch()

  local ok, juu = pcall(require, "juu.notify")

  if ok and juu.clear then
    pcall(juu.clear)
  end
end, "Nohlsearch / Dismiss notifications")

-- Move by display lines; counted moves are added to the jumplist
local function vertical_move(key)
  return function()
    if vim.v.count == 0 then
      return "g" .. key
    end

    return "m'" .. vim.v.count .. key
  end
end

keymap(
  { "n", "x" },
  "j",
  vertical_move("j"),
  "Move cursor down",
  { expr = true }
)
keymap({ "n", "x" }, "k", vertical_move("k"), "Move cursor up", { expr = true })

-- split and vsplit
keymap("n", "-", "<cmd>split<cr>", "Split horizontally")
keymap("n", "|", "<cmd>vsplit<cr>", "Split vertically")

keymap("i", "<C-BS>", "<C-w>", "Kill word")

keymap("n", "x", function()
  local blank = vim.api.nvim_get_current_line():match("^%s*$")

  return vim.v.count == 0 and blank and '"_dd' or '"_x'
end, "Delete character without yanking", { expr = true })

keymap("x", "x", '"_x', "Delete character without yanking")

keymap({ "n", "x" }, "c", '"_c', "Change without yanking")
keymap({ "n", "x" }, "C", '"_C', "Change to end of line without yanking")

keymap("x", "<", "<gv", "Shift left and reselect")
keymap("x", ">", ">gv", "Shift right and reselect")

-- <C-r><C-o> inserts literally: no 'textwidth' wrapping or auto-indent
keymap({ "i", "c" }, "<C-v>", "<C-r><C-o>+", "Paste from clipboard")

local leader = require("base.utils.keymap.presets").leader("n", "")

leader("K", "<cmd>norm! K<cr>", "Keywordprg")

leader("bn", "<cmd>enew<cr>", "New buffer")

leader("Q", "<cmd>qa<cr>", "Quit all")

leader("cw", function()
  if not vim.bo.modifiable then
    return vim.notify("Buffer is not modifiable", vim.log.levels.WARN)
  end

  local view = vim.fn.winsaveview()

  vim.cmd([[keeppatterns %s/\s\+$//e]])
  vim.fn.winrestview(view)
end, "Trim trailing whitespace")

leader("xd", function()
  vim.diagnostic.setloclist({ open = true })
end, "Buffer diagnostics (location list)")
leader("xD", function()
  vim.diagnostic.setqflist({ open = true })
end, "Workspace diagnostics (quickfix)")

leader("ww", "<C-W>p", "Other window")
leader("wd", "<C-W>c", "Delete window")
leader("w-", "<C-W>s", "Split window below")
leader("w|", "<C-W>v", "Split window right")
leader("w=", "<C-W>=", "Equalize windows")
leader("wo", "<C-W>o", "Close other windows")
leader("wx", "<C-W>x", "Swap with next window")
leader("wT", "<C-W>T", "Move window to new tab")

leader("<tab>l", "<cmd>tablast<cr>", "Last Tab")
leader("<tab>f", "<cmd>tabfirst<cr>", "First Tab")
leader("<tab><tab>", "<cmd>tabnew<cr>", "New Tab")
leader("<tab>]", "<cmd>tabnext<cr>", "Next Tab")
leader("<tab>d", "<cmd>tabclose<cr>", "Close Tab")
leader("<tab>o", "<cmd>tabonly<cr>", "Close other tabs")
leader("<tab>[", "<cmd>tabprevious<cr>", "Previous Tab")

-- Toggles (definitions live in base.editor.toggles)
local toggles = require("base.editor.toggles")

for _, t in ipairs(toggles.list()) do
  leader("t" .. t.key, function()
    toggles.toggle(t.key)
  end, "Toggle " .. t.name)
end
