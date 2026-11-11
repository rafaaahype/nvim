local M = {}

function M.run()
  local ft = vim.bo.filetype
  if vim.bo.buftype ~= "" or ft == "dashboard" then return end
  if vim.api.nvim_buf_get_name(0) == "" then
    vim.notify("Salve o arquivo antes de executar.", vim.log.levels.WARN)
    return
  end
  local saved, err = pcall(vim.cmd.write)
  if not saved then
    vim.notify("Não foi possível salvar o arquivo: " .. tostring(err), vim.log.levels.ERROR)
    return
  end
  if ft == "html" then
    vim.cmd.LiveServerStart()
    return
  end

  local file = vim.api.nvim_buf_get_name(0)
  local cwd = vim.fs.root(file, { "Makefile", "makefile", "GNUmakefile", ".git" })
    or vim.fn.fnamemodify(file, ":h")
  local cmd
  if vim.fn.filereadable(cwd .. "/Makefile") == 1
    or vim.fn.filereadable(cwd .. "/makefile") == 1
    or vim.fn.filereadable(cwd .. "/GNUmakefile") == 1 then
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
  local source_buf = vim.api.nvim_get_current_buf()
  local source_tab = vim.api.nvim_get_current_tabpage()
  vim.cmd("botright " .. (height or 12) .. "new")
  local terminal_win = vim.api.nvim_get_current_win()
  local terminal_buf = vim.api.nvim_get_current_buf()
  vim.bo[terminal_buf].bufhidden = "wipe"

  local function restore_focus()
    vim.schedule(function()
      if not vim.api.nvim_tabpage_is_valid(source_tab)
        or vim.api.nvim_get_current_tabpage() ~= source_tab then return end
      vim.cmd.stopinsert()
      if vim.api.nvim_win_is_valid(source_win)
        and vim.api.nvim_win_get_buf(source_win) == source_buf then
        vim.api.nvim_set_current_win(source_win)
        return
      end
      -- A janela original pode ter sido fechada enquanto o programa rodava.
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(source_tab)) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "dashboard" then
          vim.api.nvim_set_current_win(win)
          return
        end
      end
    end)
  end

  vim.api.nvim_create_autocmd("BufWipeout", {
    buffer = terminal_buf,
    once = true,
    callback = restore_focus,
  })

  local function close()
    if vim.api.nvim_win_is_valid(terminal_win) then
      vim.api.nvim_win_close(terminal_win, true)
    end
    if vim.api.nvim_buf_is_valid(terminal_buf) then
      vim.api.nvim_buf_delete(terminal_buf, { force = true })
    end
  end
  vim.keymap.set({ "n", "t" }, "<C-q>", close,
    { buffer = terminal_buf, silent = true, desc = "Fechar saída e voltar ao código" })

  -- Comandos de compilação usam sh para não carregar a configuração do Fish.
  if type(cmd) == "string" then
    cmd = { "/bin/sh", "-c", cmd }
  end
  -- Listas preservam os argumentos sem interpolação pelo shell.
  local ok, job = pcall(vim.fn.jobstart, cmd, { term = true, cwd = cwd })
  if not ok or job <= 0 then
    close()
    vim.notify("Não foi possível iniciar o programa: " .. tostring(job), vim.log.levels.ERROR)
    return
  end
  vim.cmd.startinsert()
  return terminal_buf, job
end

return M
