-- A gray bolt in the statuscolumn on the cursor line when an LSP code action
-- is available there. The statuscolumn segment (plugins.normal.ui) shows the
-- namespace's signs and opens tiny-code-action on a click.

local M = {}

local ns = vim.api.nvim_create_namespace("code_action_sign")

-- Re-ask only when the line or the text changed
---@type table<integer, { lnum: integer, tick: integer }>
local asked = {}

---@param buf integer
local function clear(buf)
  asked[buf] = nil

  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  end
end

---@param buf integer
local function update(buf)
  if buf ~= vim.api.nvim_get_current_buf() then
    return
  end

  local win = vim.api.nvim_get_current_win()
  local lnum = vim.api.nvim_win_get_cursor(win)[1] - 1
  local tick = vim.b[buf].changedtick
  local last = asked[buf]

  if last and last.lnum == lnum and last.tick == tick then
    return
  end

  asked[buf] = { lnum = lnum, tick = tick }

  local diagnostics = vim.tbl_filter(
    function(d)
      return d ~= nil
    end,
    vim.tbl_map(function(d)
      return d.user_data and d.user_data.lsp
    end, vim.diagnostic.get(buf, { lnum = lnum }))
  )

  vim.lsp.buf_request_all(buf, "textDocument/codeAction", function(client)
    local params = vim.lsp.util.make_range_params(win, client.offset_encoding)

    -- Automatic trigger: the user did not ask for the list
    params.context = { diagnostics = diagnostics, triggerKind = 2 }

    return params
  end, function(results)
    -- The cursor has moved on since the request
    local stale = not vim.api.nvim_buf_is_valid(buf)
      or buf ~= vim.api.nvim_get_current_buf()
      or vim.api.nvim_win_get_cursor(0)[1] - 1 ~= lnum

    if stale then
      return
    end

    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

    for _, response in pairs(results) do
      if response.result and not vim.tbl_isempty(response.result) then
        vim.api.nvim_buf_set_extmark(buf, ns, lnum, 0, {
          sign_text = require("base.constants.icons").code_action,
          sign_hl_group = "CodeActionSign",
          priority = 1000,
        })

        return
      end
    end
  end)
end

-- While the cursor keeps moving, ask once it has paused for this long (ms).
-- The first move after a pause is asked at once.
local delay = 60

---@type table<integer, uv.uv_timer_t>
local timers = {}

---@type table<integer, boolean>
local pending = {}

---@param buf integer
local function request(buf)
  local last = asked[buf]

  -- Moving along the same line of unchanged text needs no new answer
  if
    last
    and last.tick == vim.b[buf].changedtick
    and last.lnum == vim.api.nvim_win_get_cursor(0)[1] - 1
  then
    return
  end

  local timer = timers[buf]

  if not timer then
    timer = vim.uv.new_timer()
    timers[buf] = timer
  end

  if timer:is_active() then
    pending[buf] = true
  else
    pending[buf] = false
    update(buf)
  end

  -- Every event restarts the wait; the last one gets the trailing request
  timer:stop()
  timer:start(
    delay,
    0,
    vim.schedule_wrap(function()
      if pending[buf] then
        pending[buf] = false

        if vim.api.nvim_buf_is_valid(buf) then
          update(buf)
        end
      end
    end)
  )
end

---@param buf integer
local function stop(buf)
  clear(buf)
  pending[buf] = nil

  if timers[buf] then
    timers[buf]:stop()
    timers[buf]:close()
    timers[buf] = nil
  end
end

---Start showing the sign in a buffer; safe to call again for every client
---@param buf integer
function M.attach(buf)
  if vim.b[buf].code_action_sign then
    return
  end

  vim.b[buf].code_action_sign = true

  local group = vim.api.nvim_create_augroup("code_action_sign_" .. buf, {
    clear = true,
  })

  -- No waiting for 'updatetime': ask as soon as the cursor lands on a line.
  -- The sign belongs to the line it was asked for
  vim.api.nvim_create_autocmd(
    { "CursorMoved", "InsertLeave", "TextChanged", "DiagnosticChanged" },
    {
      group = group,
      buffer = buf,
      callback = function(e)
        if buf ~= vim.api.nvim_get_current_buf() then
          return
        end

        local lnum = vim.api.nvim_win_get_cursor(0)[1] - 1

        if asked[buf] and asked[buf].lnum ~= lnum then
          clear(buf)
        end

        -- Code actions depend on the diagnostics of the line
        if e.event == "DiagnosticChanged" then
          asked[buf] = nil
        end

        request(buf)
      end,
    }
  )

  request(buf)

  vim.api.nvim_create_autocmd("LspDetach", {
    group = group,
    buffer = buf,
    callback = function(e)
      for _, c in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
        if
          c.id ~= e.data.client_id
          and c:supports_method("textDocument/codeAction", buf)
        then
          return
        end
      end

      stop(buf)
      vim.b[buf].code_action_sign = nil
      vim.api.nvim_del_augroup_by_id(group)
    end,
  })

  vim.api.nvim_create_autocmd("BufUnload", {
    group = group,
    buffer = buf,
    callback = function()
      stop(buf)
    end,
  })
end

-- Gray, like the other inactive indicators
require("base.colors").on_change("code_action_hl", function()
  vim.api.nvim_set_hl(0, "CodeActionSign", {
    fg = require("base.colors").palette().muted,
  })
end, { run = true })

local kinds = {
  "quickfix",
  "refactor",
  "refactor.extract",
  "refactor.inline",
  "refactor.rewrite",
  "source",
  "source.organizeImports",
  "source.fixAll",
}

-- :[range]CodeAction [kind...], the command counterpart of `gra`
function M.setup_command()
  vim.api.nvim_create_user_command("CodeAction", function(args)
    local method = "textDocument/codeAction"

    if vim.tbl_isempty(vim.lsp.get_clients({ bufnr = 0, method = method })) then
      vim.notify("No LSP client supports code actions", vim.log.levels.WARN)

      return
    end

    local opts = { range = require("base.utils.range").from_command(args) }

    if #args.fargs > 0 then
      opts.context = { only = args.fargs }
    end

    require("tiny-code-action").code_action(opts)
  end, {
    range = true,
    nargs = "*",
    complete = function(lead)
      return vim.tbl_filter(function(kind)
        return vim.startswith(kind, lead)
      end, kinds)
    end,
    desc = "LSP code actions (optionally only the given kinds)",
  })
end

return M
