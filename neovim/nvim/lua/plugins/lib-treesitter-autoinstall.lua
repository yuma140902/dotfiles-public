---@type LazySpec
return {
  'https://github.com/mks-h/treesitter-autoinstall.nvim',
  lazy = false,
  dependencies = { 'nvim-treesitter' },
  main = 'treesitter-autoinstall',
  opts = {
    ignore = {},
    highlight = true,
  },
}
