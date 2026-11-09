return {
  "neovim/nvim-lspconfig",

  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "hrsh7th/cmp-nvim-lsp",
    "SmiteshP/nvim-navic",
    "mfussenegger/nvim-jdtls", -- Suporte ao Java
  },

  config = function()
    require("mason").setup()

    require("mason-lspconfig").setup({
      automatic_enable = false, -- A configuração abaixo controla os servidores, inclusive Java.
      ensure_installed = {
        "clangd",
        "html",
        "cssls",
        "ts_ls",
        "emmet_ls",
        "ols",
        "lua_ls",
        "arduino_language_server",
        "sqls",
        "jdtls",
        "pyright",
      },
    })

    local capabilities = require("cmp_nvim_lsp").default_capabilities()
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("ChepLspAttach", { clear = true }),
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client then return end
        if client.server_capabilities.documentSymbolProvider then
          local navic = require("nvim-navic")
          if not navic.is_available(args.buf) then navic.attach(client, args.buf) end
        end
        if client.server_capabilities.inlayHintProvider then
          vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
        end
      end,
    })

    local server_settings = {
      ts_ls = {
        typescript = {
          inlayHints = {
            includeInlayParameterNameHints = "all",
            includeInlayParameterNameHintsWhenArgumentMatchesName = true,
          },
        },
        javascript = {
          inlayHints = {
            includeInlayParameterNameHints = "all",
            includeInlayParameterNameHintsWhenArgumentMatchesName = true,
          },
        },
      },
      lua_ls = {
        Lua = {
          hint = {
            enable = true,
            paramName = "All",
            paramType = true,
          },
        },
      },
    }

    -- Servidores genéricos
    local servers = {
      "clangd",
      "html",
      "cssls",
      "ts_ls",
      "emmet_ls",
      "ols",
      "lua_ls",
      "pyright",
      "sqls",
    }

    for _, server in ipairs(servers) do
      vim.lsp.config(server, {
        capabilities = capabilities,
        settings = server_settings[server] or {},
      })
      vim.lsp.enable(server)
    end

    -- Arduino
    vim.lsp.config("arduino_language_server", {
      capabilities = capabilities,
      cmd = {
        "arduino-language-server",
        "-cli", "arduino-cli",
        "-clangd", "clangd",
        "-cli-config", vim.fn.expand("~/.arduino15/arduino-cli.yaml"),
        "-fqbn", "arduino:avr:uno",
      },
    })
    vim.lsp.enable("arduino_language_server")

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, {})
    vim.keymap.set("n", "K", vim.lsp.buf.hover, {})

    vim.keymap.set("n", "<M-,>", function()
      local current_buf = 0
      local is_enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = current_buf })
      vim.lsp.inlay_hint.enable(not is_enabled, { bufnr = current_buf })
    end, { desc = "Toggle Inlay Hints (Alt+,)" })
  end,
}
