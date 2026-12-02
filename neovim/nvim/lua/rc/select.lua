-- 選択肢を通常のカーソル移動や検索で選ぶ
return function(items, opts, on_choice)
  vim.validate('items', items, 'table')
  vim.validate('on_choice', on_choice, 'function')
  opts = opts or {}
  local title = (opts.prompt or 'Select one of:'):gsub('[\r\n]+', ' ')
  local format_item = opts.format_item or tostring
  local lines = {}
  local width = vim.fn.strdisplaywidth(title)
  for i, item in ipairs(items) do
    local line = format_item(item):gsub('[\r\n]+', ' ')
    lines[i] = line
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
  if #lines == 0 then
    on_choice(nil, nil)
    return
  end

  local buf = vim.api.nvim_create_buf(false, false)
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].swapfile = false
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modified = false
  vim.bo[buf].readonly = true
  vim.bo[buf].modifiable = false

  local columns = vim.o.columns
  local rows = vim.o.lines - vim.o.cmdheight
  width = math.max(1, math.min(width, math.floor(columns * 0.8), columns - 2))
  local height = math.max(1, math.min(#lines, math.floor(rows * 0.8), rows - 2))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    row = math.floor((rows - height - 2) / 2),
    col = math.floor((columns - width - 2) / 2),
    width = width,
    height = height,
    style = 'minimal',
    border = 'rounded',
    title = title,
  })
  vim.wo[win].wrap = false

  local finished = false
  local function finish(item, index)
    finished = true
    vim.api.nvim_win_close(win, false)
    on_choice(item, index)
  end

  vim.keymap.set('n', '<CR>', function()
    local index = vim.api.nvim_win_get_cursor(win)[1]
    finish(items[index], index)
  end, { buffer = buf })
  local function cancel()
    finish(nil, nil)
  end
  vim.keymap.set('n', '<Esc>', cancel, { buffer = buf })
  vim.keymap.set('n', 'q', cancel, { buffer = buf })

  vim.api.nvim_create_autocmd('WinClosed', {
    pattern = tostring(win),
    once = true,
    callback = function()
      if not finished then
        vim.schedule(function()
          on_choice(nil, nil)
        end)
      end
    end,
  })

  -- 呼び出し元がカーソルを別のウィンドウに移動させることがあるので、このフローティングウィンドウに戻す
  -- カーソル移動が vim.schedule で遅延されることがあるので、2回スケジュールする
  local tab = vim.api.nvim_get_current_tabpage()
  vim.schedule(function()
    vim.schedule(function()
      if vim.api.nvim_get_current_tabpage() == tab
          and vim.api.nvim_win_is_valid(win)
          and vim.api.nvim_win_get_buf(win) == buf
          and vim.api.nvim_get_current_win() ~= win then
        vim.api.nvim_set_current_win(win)
      end
    end)
  end)
end
