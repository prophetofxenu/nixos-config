vim.g.mapleader = " "

require('autoclose').setup {}

require('blink.cmp').setup {
  -- toggle commpletions/documentation: <C-space>
  -- hide: <C-e>
  -- prev: <Up>, <C-p>
  -- next: <Down>, <C-n>
  -- docs page up: <C-b>
  -- docs page down: <C-f>
  keymap = { preset = 'super-tab' }
}

require('bufferline').setup {
  options = {
    numbers = "buffer_id"
  }
}

local dropbar_api = require('dropbar.api')
vim.keymap.set('n', '<Leader>;', dropbar_api.pick, { desc = 'Pick symbols in winbar' })
vim.keymap.set('n', '[;', dropbar_api.goto_context_start, { desc = 'Go to start of current context' })
vim.keymap.set('n', '];', dropbar_api.select_next_context, { desc = 'Select next context' })

-- gcc: toggle comment for current line, or visual block
require('nvim_comment').setup()

require('omni').colorscheme()

require('gitsigns').setup {}

require('guess-indent').setup {}

require('ibl').setup {}

require('lualine').setup {
  options = {
    theme = 'omni'
  }
}

require('neogit').setup {}

require('telescope').setup {
  extensions = {
    file_browser = {
      --theme = "omni",
      hijack_netrw = true,
    }
  }
}
require('telescope').load_extension "file_browser"
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
vim.keymap.set('n', '<leader>fsw', builtin.lsp_workspace_symbols, { desc = 'Search workspace symbols' })
vim.keymap.set('n', '<leader>fsb', builtin.lsp_document_symbols, { desc = 'Search buffer symbols' })
vim.keymap.set('n', '<leader>fsr', builtin.lsp_references, { desc = 'Search references' })
vim.keymap.set('n', '<leader>fsd', builtin.lsp_definitions, { desc = 'Search definitions' })
vim.keymap.set('n', '<leader>do', vim.diagnostic.open_float, { noremap = true, silent = true })
vim.keymap.set('n', '<leader>fd', builtin.diagnostics, { noremap = true, silent = true })
vim.keymap.set('n', '<leader>ef', function()
  require('telescope').extensions.file_browser.file_browser()
end)

require('toggleterm').setup {
  size = function(term)
    if term.direction == "horizontal" then
      return 15
    elseif term.direction == "vertical" then
      return vim.o.columns * 0.4
    end
  end,
  open_mapping = [[<c-j>]]
}

-- LSP
-- https://github.com/neovim/nvim-lspconfig/tree/master/lsp

local blink_caps = require('blink.cmp').get_lsp_capabilities()

vim.lsp.config('clangd', {
  capabilities = blink_caps,
  cmd = {
    'clangd',
    -- this is needed for platformio
    '--query-driver ' .. table.concat({
      vim.env.HOME .. '/.platformio/packages/toolchain-*/bin/*'
    })
  }
})
vim.lsp.enable('clangd')

vim.lsp.config('gopls', {
  capabilities = blink_caps,
  cmd = { 'gopls' },
  filetypes = { 'go' }
})
vim.lsp.enable('gopls')

vim.lsp.config('nixd', {
  capabilities = blink_caps,
  cmd = { 'nixd' },
  filetypes = { 'nix' },
})
vim.lsp.enable('nixd')

vim.lsp.config('pyright', {
  capabilities = blink_caps
})
vim.lsp.enable('pyright')

vim.lsp.config('rust_analyzer', {
  capabilities = blink_caps
})
vim.lsp.enable('rust_analyzer')

vim.lsp.config('zls', {
  capabilities = blink_caps,
  cmd = { 'zls' },
  filetypes = { 'zig' },
})
vim.lsp.enable('zls')

vim.keymap.set('n', '<leader>gd', vim.lsp.buf.definition, { desc = 'Go to definition' })

-- settings
vim.cmd[[set number]]

