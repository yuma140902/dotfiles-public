vim.filetype.add {
  extension = { ssmovscript = 'ssmovscript' },
  filename = {
    ['script.txt'] = function(path)
      if path:find('/ssmov/', 1, true) then
        return 'ssmovscript'
      end
    end,
  },
}
