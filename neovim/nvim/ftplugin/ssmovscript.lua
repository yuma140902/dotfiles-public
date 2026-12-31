vim.opt_local.commentstring = '# %s'
vim.opt_local.comments = ':#'
vim.opt_local.foldexpr = "v:lua.require'ssmovscript'.foldexpr()"
vim.opt_local.foldtext = "'  {…}'"
vim.opt_local.foldminlines = 0
vim.opt_local.foldmethod = 'expr'
vim.opt_local.foldenable = true
vim.opt_local.foldlevel = 0

vim.b.undo_ftplugin =
  'setlocal commentstring< comments< foldmethod< foldexpr< foldtext< foldminlines< foldenable< foldlevel<'
