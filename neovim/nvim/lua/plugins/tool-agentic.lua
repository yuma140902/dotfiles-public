---@type LazySpec
return {
  'https://github.com/carlos-algms/agentic.nvim',
  cond = not vim.g.vscode,
  main = 'agentic',
  init = function()
    require 'which-key'.add { '<space>e', group = 'agentic' }
  end,
  config = function()
    local agentic = require 'agentic'
    agentic.setup {
      provider = 'codex-acp',
      slash_commands = { auto_trigger = false },
      file_picker = { auto_trigger = false },
      keymaps = { prompt = { accept_completion = {} } },
      headers = {
        chat = function(parts, session)
          local header = parts.title
          if session then
            local used = session:get_context_used_raw()
            local total = session:get_context_size_raw()
            if used and total then
              local percentage = math.floor((used / total) * 100)
              header = header .. ' (context ' .. (100 - percentage) .. '%% left)'
            end
            local model = session:get_model_name()
            local level = session:get_thought_level_name()
            if model and level then
              header = header .. ' [' .. model .. ' ' .. level .. ']'
            end
          end
          return header
        end
      }
    }

    vim.api.nvim_create_autocmd('User', {
      pattern = 'PersistedSavePre',
      group = vim.api.nvim_create_augroup('agentic_persisted', { clear = true }),
      callback = function()
        for _, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
          vim.api.nvim_win_call(vim.api.nvim_tabpage_get_win(tabpage), agentic.close)
        end
      end,
    })
  end,
  keys = {
    {
      '<space>ee',
      function() require 'agentic'.toggle() end,
      desc = 'チャットをトグル',
    },
    {
      '<space>ew',
      function() require 'agentic'.toggle { auto_add_to_context = false } end,
      desc = 'コンテキストに追加せずにチャットをトグル',
    },
    {
      '<space>en',
      function() require 'agentic'.new_session() end,
      desc = '新しいチャットセッションを作成',
    },
    {
      '<space>eR',
      function() require 'agentic'.restore_session() end,
      desc = '以前のチャットセッションを復元',
    },
    {
      '<space>e<right>',
      function() require 'agentic'.add_selection_or_file_to_context() end,
      mode = { 'n', 'v' },
      desc = '選択範囲またはファイルをコンテキストに追加',
    },
    {
      '<space>ed',
      function() require 'agentic'.add_current_line_diagnostics() end,
      desc = '現在の行の診断をコンテキストに追加',
    },
    {
      '<space>eD',
      function() require 'agentic'.add_buffer_diagnostics() end,
      desc = 'バッファの診断をコンテキストに追加',
    },
    {
      '<space>e<space>',
      function() require 'agentic'.rotate_layout() end,
      desc = 'レイアウトを変更',
    },
  },
}
