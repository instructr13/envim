local M = {}

function M.spider_init()
  local keymap =
    require("base.utils.keymap").omit("append", { "n", "o", "x" }, "")

  for _, key in ipairs({ "w", "e", "b", "ge" }) do
    keymap(key, function()
      require("spider").motion(key)
    end, "Spider-" .. key)
  end

  -- spider does not keep the built-in `cw` == `ce` rule
  require("base.utils.keymap").keymap("n", "cw", "ce", "Change Word", {
    remap = true,
  })
end

function M.various_textobjs_keys()
  local keys = {}

  ---@param lhs string
  ---@param call string
  ---@param desc string
  local function add(lhs, call, desc)
    keys[#keys + 1] = {
      lhs,
      ('<cmd>lua require("various-textobjs").%s<cr>'):format(call),
      mode = { "o", "x" },
      desc = desc,
    }
  end

  add("ii", 'indentation("inner", "inner")', "Indentation")
  add("ai", 'indentation("outer", "inner")', "Indentation with start border")
  add("aI", 'indentation("outer", "outer")', "Indentation with borders")
  add("iS", 'subword("inner")', "Subword")
  add("aS", 'subword("outer")', "Subword with separator")
  add("iv", 'value("inner")', "Value")
  add("av", 'value("outer")', "Value with separator")
  add("ik", 'key("inner")', "Key")
  add("ak", 'key("outer")', "Key with separator")
  add("iz", 'closedFold("inner")', "Closed fold")
  add("az", 'closedFold("outer")', "Closed fold with next line")
  add("im", 'chainMember("inner")', "Chain member")
  add("am", 'chainMember("outer")', "Chain member with separator")
  add("gL", "url()", "URL")

  return keys
end

function M.dial_init()
  local keymap = require("base.utils.keymap").keymap

  for mode, kind in pairs({ n = "normal", x = "visual" }) do
    for _, m in ipairs({
      { "<C-a>", "increment", kind, "Increment" },
      { "<C-x>", "decrement", kind, "Decrement" },
      { "g<C-a>", "increment", "g" .. kind, "Increment (progressive)" },
      { "g<C-x>", "decrement", "g" .. kind, "Decrement (progressive)" },
    }) do
      keymap(mode, m[1], function()
        require("dial.map").manipulate(m[2], m[3])
      end, m[4])
    end
  end
end

return M
