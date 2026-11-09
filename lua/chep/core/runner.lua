local M = {}

function M.run()
  local ft = vim.bo.filetype
  if vim.bo.buftype ~= "" or ft == "dashboard" then return end
  if vim.api.nvim_buf_get_name(0) == "" then
    vim.notify("Salve o arquivo antes de executar.", vim.log.levels.WARN)
    return
  end
  vim.cmd.write()
  if ft == "html" then
    vim.cmd.LiveServerStart()
    return
  end

  local cwd = vim.fn.getcwd()
  local file = vim.api.nvim_buf_get_name(0)
  local cmd
  if vim.fn.filereadable(cwd .. "/Makefile") == 1 then
    cmd = "make && ./main"
  elseif ft == "c" or ft == "cpp" then
    vim.fn.system({ "rg", "--quiet", "--glob", "*.{c,cpp,h,hpp}", "raylib", cwd })
    local uses_raylib = vim.v.shell_error == 0
    cmd = (ft == "c" and "gcc *.c" or "g++ *.cpp") .. " -o main"
      .. (uses_raylib and " -lraylib -lm -ldl -lpthread -lX11" or "") .. " && ./main"
  elseif ft == "python" then
    cwd = vim.fn.fnamemodify(file, ":h")
    cmd = { vim.fn.executable("python3") == 1 and "python3" or "python", file }
  elseif ft == "odin" then
    cmd = { "odin", "run", file, "-file" }
  elseif ft == "lua" then
    cmd = { "lua", file }
  elseif ft == "javascript" then
    cmd = { "node", file }
  else
    vim.notify("F5: execução não configurada para " .. ft, vim.log.levels.INFO)
    return
  end
  M.terminal(cmd, cwd, 12)
end

function M.terminal(cmd, cwd, height)
  local source_win = vim.api.nvim_get_current_win()
  vim.cmd("botright " .. (height or 12) .. "new")
  -- Listas preservam os argumentos sem interpolação pelo shell.
  vim.fn.jobstart(cmd, { term = true, cwd = cwd })
  -- Exibe a saída sem tirar o foco da janela que executou o arquivo.
  if vim.api.nvim_win_is_valid(source_win) then
    vim.api.nvim_set_current_win(source_win)
  end
end

return M
