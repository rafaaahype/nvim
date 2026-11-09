return {
  "yuukiflow/Arduino-Nvim",
  ft = "arduino",
  dependencies = { "nvim-telescope/telescope.nvim", "neovim/nvim-lspconfig" },
  config = function()
    require("Arduino-Nvim")
    local board = require("Arduino-Nvim.board_config")
    local commands = require("Arduino-Nvim.commands")
    local picker = require("Arduino-Nvim.pickers.telescope")
    local active_dir
    local function activate()
      if vim.bo.filetype ~= "arduino" then
        vim.notify("Abra um sketch .ino para usar os comandos Arduino.", vim.log.levels.WARN)
        return false
      end
      local dir = vim.fn.expand("%:p:h")
      if active_dir ~= dir then
        active_dir = dir
        _ArduinoConfigValues.board = "arduino:avr:uno"
        _ArduinoConfigValues.port = "/dev/ttyUSB0"
        _ArduinoConfigValues.baudrate = 115200
        _ArduinoConfigValues.compile_options = {}
        _ArduinoConfigValues.config_file = dir .. "/.arduino_config.lua"
        board.load_or_create_config()
      end
      return true
    end
    local actions = {
      InoCheck = commands.compile,
      InoUpload = commands.upload,
      InoUploadSlow = commands.upload_slow,
      InoUploadReset = commands.upload_reset,
      InoDebugUpload = commands.upload_debug,
      InoMonitor = commands.monitor,
      InoGUI = picker.select_board_and_port,
      InoLib = picker.open_library_manager,
      InoSelectBoard = picker.select_board,
      InoSelectPort = picker.select_port,
      InoList = board.arduino_board_list,
      InoStatus = board.board_config_status,
    }
    for name, action in pairs(actions) do
      vim.api.nvim_create_user_command(name, function()
        if not activate() then return end
        local ok, err = pcall(action)
        if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
      end, {})
    end
    vim.api.nvim_create_user_command("InoSetBaud", function(args)
      if activate() then board.set_baudrate(args.args) end
    end, { nargs = 1 })
    local function attach(buf)
      local mappings = { ac = "InoCheck", au = "InoUpload", ar = "InoUploadReset", am = "InoMonitor",
        ag = "InoGUI", al = "InoLib", ab = "InoSelectBoard", ap = "InoSelectPort", as = "InoStatus" }
      for key, command in pairs(mappings) do
        vim.keymap.set("n", "<leader>" .. key, "<Cmd>" .. command .. "<CR>",
          { buffer = buf, silent = true, desc = "Arduino: " .. command })
      end
    end
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("ChepArduino", { clear = true }),
      pattern = "arduino",
      callback = function(args) attach(args.buf) end,
    })
    if vim.bo.filetype == "arduino" then attach(0) end
  end,
}
