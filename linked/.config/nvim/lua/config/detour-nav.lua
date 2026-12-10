local M = {}

-- True while a detour popup is open on the current tabpage
local function detour_active()
  local popups = require('detour.internal').list_popups()
  if next(popups) == nil then
    return false
  end
  local wins = vim.api.nvim_tabpage_list_wins(0)
  for _, popup in ipairs(popups) do
    if vim.tbl_contains(wins, popup) then
      return true
    end
  end
  return false
end
M.detour_active = detour_active

-- While previewing, move with detour.
-- a no-op means movement is "outbound", so use vim-tmux-navigator cmd
function M.pane_nav(dir, tmux_cmd)
  return function()
    if not detour_active() then
      vim.cmd(tmux_cmd)
      return
    end

    local util = require('detour.util')
    local before = vim.api.nvim_get_current_win()
    require('detour.movements')['DetourWinCmd' .. dir]()
    if vim.api.nvim_get_current_win() ~= before then
      return
    end

    -- Outbound
    local base = before
    if util.is_floating(before) then
      local bases = util.find_covered_bases(before)
      base = (bases and bases[1]) or before
    end
    vim.fn.win_gotoid(base)
    vim.cmd(tmux_cmd)
  end
end

return M
