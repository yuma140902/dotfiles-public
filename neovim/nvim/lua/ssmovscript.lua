local M = {}

function M.foldexpr()
  local line_number = vim.v.lnum
  local line = vim.fn.getline(line_number)
  if line_number == 1 or not line:match('^%s*{') then
    return 0
  end

  local previous = vim.fn.getline(line_number - 1)
  if previous:match('^%s*$') or previous:match('^[VFR]:') or previous:match('^#') or previous:match('^%s*{') then
    return 0
  end

  local is_json = pcall(vim.json.decode, line)
  return is_json and '>1' or 0
end

return M
