-- vim.ui.select() by goda-fi.vim (the source and the kind "uiselect" of
-- rc/goda-fi/sources.go)
local M = {}

local name = "ui_select"

---@type { items: any[], on_choice: fun(item: any?, idx: integer?) }?
local pending = nil

local function cancel()
  local p = pending
  pending = nil
  if p then
    p.on_choice(nil, nil)
  end
end

---@generic T
---@param items T[]
---@param opts { prompt: string?, format_item: (fun(item: T): string)?, kind: string? }
---@param on_choice fun(item: T?, idx: integer?)
function M.select(items, opts, on_choice)
  opts = opts or {}
  cancel()

  local format_item = opts.format_item or tostring
  local words = {}
  for i, item in ipairs(items) do
    words[i] = format_item(item)
  end

  pending = { items = items, on_choice = on_choice }
  vim.fn["goda_fi#start"]({
    name = name,
    sources = { { name = "uiselect", params = { items = words } } },
    uiParams = {
      ff = {
        startAutoAction = false,
        floatingTitle = opts.prompt or "",
        floatingBorder = "rounded",
      },
    },
  })
end

--- Called by the action "select" (the UI is not closed yet).
---@param idx integer
function M.choose(idx)
  local p = pending
  pending = nil
  if not p then
    return
  end
  vim.schedule(function()
    vim.fn["goda_fi#ui#do_action"]("quit", vim.empty_dict(), name)
    p.on_choice(p.items[idx], idx)
  end)
end

function M.setup()
  vim.ui.select = M.select
  vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("ui_select", {}),
    pattern = "GodaFi:uiQuit",
    callback = function()
      -- Closed without choosing (another session closed: still shown).
      vim.schedule(function()
        if pending and vim.fn["goda_fi#ui#visible"](name) == 0 then
          cancel()
        end
      end)
    end,
  })
end

return M
