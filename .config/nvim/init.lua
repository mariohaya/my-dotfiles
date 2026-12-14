----------- Security -----------
vim.opt.exrc = false
vim.opt.modeline = false
vim.opt.modelineexpr = false

vim.g.mapleader = "\\"

----------- Auto-install Packer -----------
local ensure_packer = function()
  local fn = vim.fn
  local install_path = fn.stdpath('data')..'/site/pack/packer/start/packer.nvim'
  if fn.empty(fn.glob(install_path)) > 0 then
    fn.system({'git', 'clone', '--depth', '1', 'https://github.com/wbthomason/packer.nvim', install_path})
    vim.cmd [[packadd packer.nvim]]
    return true
  end
  return false
end

local packer_bootstrap = ensure_packer()

----------- Initialize Packer -----------
require('packer').startup(function(use)
  use 'wbthomason/packer.nvim'
  use 'ellisonleao/gruvbox.nvim'
  use 'Vallen217/eidolon.nvim'
  use 'shaunsingh/moonlight.nvim'
  use 'navarasu/onedark.nvim'
  use 'scottmckendry/cyberdream.nvim'
  use ('Tsuzat/NeoSolarized.nvim')
  -- more colorschemes in vimcolorschemes.com --

  if packer_bootstrap then
    require('packer').sync()
  end
end)

----------- Custom Keybinds -----------
for _, cmd in ipairs({ { 'W', 'w' }, { 'Q', 'q' }, { 'WQ', 'wq' }, { 'Wq', 'wq' } }) do
  vim.api.nvim_create_user_command(cmd[1], cmd[2], {})
end
vim.keymap.set('n', 'a', 'I', { noremap = true })
vim.keymap.set('n', 'I', 'a', { noremap = true })

-- Comment/uncomment selected LaTeX lines
vim.keymap.set('v', '<leader>/', ':normal I%<CR>', { silent = true })
vim.keymap.set('v', '<leader>?', ':s/^%//<CR>', { silent = true })

----------- Clipboard Setup -----------
vim.o.clipboard = "unnamedplus"
vim.g.clipboard = {
  name = "wl-clipboard", 
  copy = { ["+"] = "wl-copy", ["*"] = "wl-copy" },
  paste = { ["+"] = "wl-paste", ["*"] = "wl-paste" },
  cache_enabled = 1,
}

----------- Yank Shortcuts -----------
vim.keymap.set('n', '\\d', function()
  vim.fn.setreg('+', vim.fn.expand('%:p:h'))
  print('The directory has been copied to the clipboard')
end, { desc = 'Copy current file directory to clipboard' })

vim.keymap.set('n', '\\y', function()
  vim.cmd('normal! gg"+yG')
  print('Entire file has been copied to clipboard !')
end, { desc = 'Yank entire file to clipboard' })

----------- LaTeX Compiler -----------
-- vim.g.mapleader = "\\"
vim.api.nvim_create_user_command('CompileLatex', function()
  vim.cmd('w')
  local filename = vim.fn.expand('%:p')
  vim.fn.mkdir('build', 'p')

local result = vim.system({
  'latexmk',
  '-norc',
  '-pdfxe',
  '-xelatex=xelatex -no-shell-escape %O %S',
  '-interaction=nonstopmode',
  '-halt-on-error',
  '-outdir=build',
  filename
}, { text = true }):wait()

  print(result.stdout or "")

  if result.code ~= 0 then
    vim.notify(result.stderr or "Compilation failed",
      vim.log.levels.ERROR)
  end
end, {})

vim.keymap.set('n', '<leader>l', ':CompileLatex<CR>',
  { noremap = true, silent = true })

----------- Visual Settings -----------
vim.o.termguicolors = true
vim.wo.number = true
vim.o.statusline = "%F %m"

-- vim.cmd("colorscheme gruvbox")
-- vim.cmd("colorscheme eidolon-midnight")
 vim.cmd("colorscheme moonlight")

vim.cmd('highlight Normal guibg=NONE') -- normal text bg 
vim.cmd('highlight NonText guibg=NONE') -- non-text 
vim.cmd('highlight LineNr guibg=NONE') -- line no.
vim.cmd('highlight StatusLine guibg=NONE guifg=#FFA500') -- status line bg
vim.cmd('highlight TabLine guibg=NONE') -- tab line bg
vim.cmd('highlight Special guibg=NONE')
vim.cmd('highlight Comment guibg=NONE')
vim.cmd('highlight EndOfBuffer guibg=NONE')

vim.opt.spell = true
vim.opt.spelllang = { 'en_us' }  -- Set language; can add more like 'en_gb', 'es', etc.

