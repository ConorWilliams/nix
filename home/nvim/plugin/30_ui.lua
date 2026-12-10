-- Look and feel. Plugins come from Nix (home/nvim.nix) and are already
-- loaded; each file here sets up its own.

-- Colour scheme: Rose Pine Dawn, always (detecting the terminal's
-- background fails over mosh and inside zellij).
require('rose-pine').setup({
  variant = 'dawn',
  highlight_groups = {
    -- Tab bar (below): the current file's tab in solid foam; unsaved
    -- changes show as a * after the name, not as differently coloured tabs.
    MiniTablineCurrent = { fg = 'base', bg = 'foam', bold = true },
    MiniTablineModifiedCurrent = { link = 'MiniTablineCurrent' },
    MiniTablineModifiedVisible = { link = 'MiniTablineVisible' },
    MiniTablineModifiedHidden = { link = 'MiniTablineHidden' },
    -- Statusline (below): a macro being recorded
    StatusRecording = { fg = 'base', bg = 'love', bold = true },
  },
})
vim.cmd.colorscheme('rose-pine')

-- Command line and messages: Neovim 0.12's built-in redesign (ui2,
-- experimental). The command line row is hidden until : or / is typed,
-- and messages show in a small window that disappears by itself, so
-- there are no "Press ENTER" prompts. Use :messages for the history.
vim.o.cmdheight = 0
require('vim._core.ui2').enable({ msg = { targets = 'msg' } })

-- go-up: scroll above line 1, as is possible below the last line, so zz can
-- centre the top of a file too. It sets scrolloff=0 and splitkeep=topline,
-- which it needs to work well.
require('go-up').setup()

-- mini.nvim: one repo of small modules (icons, statusline, hipatterns and
-- tabline here; ai and surround in 50_editing.lua). Icons for file types,
-- used by which-key and others.
require('mini.icons').setup()

-- Statusline at the bottom, kept light: mode, @host over SSH (as nvim's
-- own statusline does), a red REC @q while a macro records (ui2 with
-- cmdheight=0 doesn't show it), git branch, diagnostics counts, file name
-- (+ [+] when modified), then search count and line:col.
local statusline = require('mini.statusline')
local remote = vim.env.SSH_CONNECTION and ('@' .. vim.fn.hostname()) or ''
statusline.setup({
  content = {
    active = function()
      local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
      return statusline.combine_groups({
        { hl = mode_hl, strings = { mode } },
        { hl = 'StatusLineRemote', strings = { remote } },
        {
          hl = 'StatusRecording',
          strings = { vim.fn.reg_recording() ~= '' and ('REC @' .. vim.fn.reg_recording()) or '' },
        },
        {
          hl = 'MiniStatuslineDevinfo',
          strings = { statusline.section_git({}), statusline.section_diagnostics({}) },
        },
        '%<', -- truncate from here when narrow
        { hl = 'MiniStatuslineFilename', strings = { '%f%m%r' } }, -- path from cwd
        '%=', -- the rest goes on the right
        {
          hl = mode_hl,
          strings = {
            statusline.section_searchcount({}),
            '%l:%v',
          },
        },
      })
    end,
  },
})

vim.api.nvim_create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  group = vim.api.nvim_create_augroup('config-recording'),
  callback = function() vim.schedule(vim.cmd.redrawstatus) end,
})

-- TODO, FIXME, HACK and NOTE stand out wherever they're written.
local hipatterns = require('mini.hipatterns')
local word = function(w, hl) return { pattern = '%f[%w]()' .. w .. '()%f[%W]', group = hl } end
hipatterns.setup({
  highlighters = {
    fixme = word('FIXME', 'MiniHipatternsFixme'),
    hack = word('HACK', 'MiniHipatternsHack'),
    todo = word('TODO', 'MiniHipatternsTodo'),
    note = word('NOTE', 'MiniHipatternsNote'),
  },
})

-- Tabline at the top: open buffers as tabs (Shift-h / Shift-l move
-- between them); tab pages, when there's more than one, show at the right.
require('mini.tabline').setup({
  tabpage_section = 'right',
  -- name* when the file has unsaved changes; the scratch buffer (<leader>bs,
  -- 55_picker.lua) as "Scratch" rather than its file's hash name, with its
  -- repo's name when another repo's is open too
  format = function(buf, label)
    local scratch = vim.b[buf].scratch
    if scratch then
      local others = vim.tbl_filter(
        function(b) return b ~= buf and vim.bo[b].buflisted and vim.b[b].scratch end,
        vim.api.nvim_list_bufs()
      )
      label = #others == 0 and 'Scratch' or ('Scratch (' .. scratch .. ')')
    end
    return MiniTabline.default_format(buf, label .. (vim.bo[buf].modified and '*' or ''))
  end,
})

-- which-key: pause after a prefix (e.g. <Space>) to see what follows
require('which-key').setup({
  preset = 'helix', -- LazyVim's layout: a narrow column in the bottom right
  spec = {
    -- Names for the leader groups, so the popup shows "+buffer" etc.
    { '<leader>b', group = 'buffer' },
    { '<leader>c', group = 'code' },
    { '<leader>g', group = 'git' },
    { '<leader>s', group = 'search' },
    { '<leader>u', group = 'ui' },
    { '<leader>p', group = 'pane' },
    { 'gs', group = 'surround' },
    { '[', group = 'prev' },
    { ']', group = 'next' },
    { 'g', group = 'goto' },
  },
})
