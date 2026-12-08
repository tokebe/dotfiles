local util = require('util')
return {
  {
    'linrongbin16/gitlinker.nvim',
    config = function()
      require('gitlinker').setup()
      vim.keymap.set('n', '<Leader>gl', '<CMD>GitLink!<CR>', { desc = 'Open on remote' })
      vim.keymap.set('n', '<Leader>gL', '<CMD>GitLink<CR>', { desc = 'Copy remote permalink' })
      vim.keymap.set('n', '<Leader>gb', '<CMD>GitLink! blame<CR>', { desc = 'Open blame on remote' })
      vim.keymap.set('n', '<Leader>gB', '<CMD>GitLink blame<CR>', { desc = 'Copy remote permalink for blame' })
    end,
  },
  { -- Show status of issues linked in comments
    'noamsto/resolved.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    event = 'VeryLazy',
    opts = {},
  },
  { -- Inline conflict viewing and resolving, for when the more unwieldy diffview UI is not needed
    'akinsho/git-conflict.nvim',
    version = '*',
    config = true,
  },
  { -- Primary integration
    'lewis6991/gitsigns.nvim',
    config = function()
      require('gitsigns').setup({
        word_diff = true,
        signs = {
          add = { text = '┃' },
          change = { text = '┃' },
          delete = { text = '┃' },
          topdelete = { text = '‾' },
          changedelete = { text = '~' },
        },
        preview_config = {
          border = 'solid',
        },
        current_line_blame = true,
        current_line_blame_formatter = '<author> • <author_time:%R> • <summary>',
        current_line_blame_opts = {
          delay = 1000,
          virt_text_priority = 9998,
        },
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns

          -- Navigation
          vim.keymap.set('n', ']h', function()
            if vim.wo.diff then
              return ']h'
            end
            vim.schedule(function()
              gs.nav_hunk('next')
              vim.defer_fn(gs.preview_hunk_inline, 10)
            end)
            return '<Ignore>'
          end, { expr = true, desc = 'Next hunk' })

          vim.keymap.set('n', '[h', function()
            if vim.wo.diff then
              return '[h'
            end
            vim.schedule(function()
              gs.prev_hunk('prev')
              vim.defer_fn(gs.preview_hunk_inline, 10)
            end)
            return '<Ignore>'
          end, { expr = true, desc = 'Previous hunk' })

          -- Actions
          vim.keymap.set('n', '<Leader>hs', gs.stage_hunk, { desc = 'Stage hunk' })
          vim.keymap.set('n', '<Leader>hr', gs.reset_hunk, { desc = 'Reset hunk' })
          vim.keymap.set('v', '<Leader>hs', function()
            gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, { desc = 'Stage selection' })
          vim.keymap.set('v', '<Leader>hr', function()
            gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, { desc = 'Reset selection' })
          vim.keymap.set('n', '<Leader>hS', gs.stage_buffer, { desc = 'Stage buffer' })
          vim.keymap.set('n', '<Leader>hu', gs.undo_stage_hunk, { desc = 'Unstage hunk' })
          vim.keymap.set('n', '<Leader>hR', gs.reset_buffer, { desc = 'Reset buffer' })
          vim.keymap.set('n', '<Leader>hp', gs.preview_hunk_inline, { desc = 'Preview hunk' })
          vim.keymap.set('n', '<Leader>hh', gs.preview_hunk_inline, { desc = 'Preview hunk' })
          vim.keymap.set('n', '<Leader>ha', function()
            gs.diffthis(nil, { unified = true })
          end, { desc = 'Toggle all hunk previews.' })

          -- Text object
          vim.keymap.set({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>')

          vim.keymap.set(
            'n',
            '<Leader>otb',
            '<CMD>Gitsigns toggle_current_line_blame<CR>',
            { desc = 'Toggle hover blame' }
          )
          vim.keymap.set('n', 'gb', '<CMD>Gitsigns blame_line<CR>', { desc = 'View line blame' })
        end,
      })
    end,
  },
  { -- Dedicated UI for most other purposes
    'NeogitOrg/neogit',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'sindrets/diffview.nvim',
      'ibhagwan/fzf-lua',
    },
    config = function()
      local neogit = require('neogit')
      neogit.setup({
        process_spinner = true,
        graph_style = 'kitty',
        disable_insert_on_commit = true,
        integrations = { fzf_lua = true },
      })
      vim.keymap.set('n', '<Leader>gg', '<CMD>Neogit cwd=%:p:h<CR>', { desc = 'Open neogit (current file repo)' })
      vim.keymap.set('n', '<Leader>gG', '<CMD>Neogit<CR>', { desc = 'Open neogit (cwd repo)' })
    end,
  },
  { -- For very complex conflicts
    'sindrets/diffview.nvim',
    config = function()
      local actions = require('diffview.actions')

      require('diffview').setup({
        enhanced_diff_hl = true,
        file_panel = {
          win_config = {
            position = 'right',
          },
        },
        merge_tool = {
          layout = 'diff3_mixed',
        },
        hooks = {
          view_enter = function()
            vim.cmd('WindowsDisableAutowidth')
          end,
          view_leave = function()
            vim.cmd('WindowsEnableAutowidth')
          end,
        },
        keymaps = {
          view = {
            { 'n', 'q', actions.close, { desc = 'Close Diffview' } },
          },
          file_panel = {
            { 'n', 'q', actions.close, { desc = 'Close Diffview' } },
          },
          file_history_panel = {
            { 'n', 'q', actions.close, { desc = 'Close Diffview' } },
          },
        },
      })
      vim.keymap.set('n', '<Leader>gd', ':DiffviewOpen<CR>', { desc = 'Open git diff view' })
      vim.keymap.set('n', '<Leader>gh', ':DiffviewFileHistory<CR>', { desc = 'Open file history' })
    end,
  },
  { -- For blame searching, usually prefer neogit
    'FabijanZulj/blame.nvim',
    config = function()
      require('blame').setup({
        virtual_style = 'float',
        blame_opts = { '--color-by-age', '-CCC' },
        format_fn = function(line_porcelain, config, idx)
          local hash = string.sub(line_porcelain.hash, 0, 7)
          local is_commited = hash ~= '0000000'
          if is_commited then
            local summary
            if #line_porcelain.summary > config.max_summary_width then
              summary = string.sub(line_porcelain.summary, 0, config.max_summary_width - 3) .. '...'
            else
              summary = line_porcelain.summary
            end
            return {
              idx = idx,
              values = {
                {
                  textValue = hash,
                  hl = 'Comment',
                },
                {
                  textValue = line_porcelain.author,
                  hl = hash,
                },
                {
                  textValue = os.date(config.date_format, line_porcelain.committer_time),
                },
                {
                  textValue = summary,
                  hl = hash,
                },
              },
              format = '%s %s %s %s',
            }
          end

          return {
            idx = idx,
            values = {
              {
                textValue = 'Not Committed Yet',
                hl = 'Comment',
              },
            },
            format = '%s',
          }
        end,
      })
      vim.keymap.set('n', 'gB', '<CMD>BlameToggle<CR>', { desc = 'Toggle blame mode' })
    end,
  },
}
