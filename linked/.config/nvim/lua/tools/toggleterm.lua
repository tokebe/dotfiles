return {
  'akinsho/toggleterm.nvim',
  version = '*',
  config = function()
    require('toggleterm').setup({
      open_mapping = [[<C-Space>]],
      shade_terminals = false,
    })
    local pane_nav = require('config.detour-nav').pane_nav
    vim.keymap.set('t', '<C-h>', pane_nav('H', 'TmuxNavigateLeft'))
    vim.keymap.set('t', '<C-j>', pane_nav('J', 'TmuxNavigateDown'))
    vim.keymap.set('t', '<C-k>', pane_nav('K', 'TmuxNavigateUp'))
    vim.keymap.set('t', '<C-l>', pane_nav('L', 'TmuxNavigateRight'))
    vim.keymap.set('t', '<C-z>', [[<C-\><C-n>]])
  end,
}
