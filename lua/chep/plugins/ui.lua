return {
  {
    "nvim-tree/nvim-web-devicons",

    config = function()
      require("nvim-web-devicons").setup({
        default = true,
      })
    end,
  },

  {
    "sunjon/stylish.nvim",
    cond = function()
      return vim.fn.executable("xdotool") == 1 and vim.fn.executable("xwininfo") == 1
    end,
    lazy = false,
    priority = 1000,

    config = function()
      require("stylish").setup()
    end,
  },

  {
    "catppuccin/nvim",

    name = "catppuccin",
    lazy = false,
    priority = 1000,

    config = function()
      require("catppuccin").setup({
        transparent_background = true,

        integrations = {
          bufferline = true,
        },
      })

      vim.cmd.colorscheme("catppuccin")

      vim.cmd([[highlight IblIndent guifg=#313244]])
      vim.cmd([[highlight IblScope guifg=#f5c2e7]])
    end,
  },

  {
    "nvim-lualine/lualine.nvim",

    dependencies = {
      "nvim-tree/nvim-web-devicons",
      "catppuccin/nvim",
    },

    config = function()
      require("lualine").setup({
        options = {
          theme = "auto",
        },

        sections = {
          lualine_a = { "mode" },

          lualine_b = {
            "branch",
            "diff",
            "diagnostics",
          },

          lualine_c = {
            {
              "filename",
              path = 1,
            },
          },

          lualine_x = {
            "encoding",
            "fileformat",
            "filetype",
          },

          lualine_y = {
            "progress",
          },

          lualine_z = {
            "location",
          },
        },
      })
    end,
  },

  {
    "akinsho/bufferline.nvim",

    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },

    config = function()
      require("bufferline").setup({})

      vim.keymap.set(
        "n",
        "<Tab>",
        ":BufferLineCycleNext<CR>"
      )

      vim.keymap.set(
        "n",
        "<S-Tab>",
        ":BufferLineCyclePrev<CR>"
      )
    end,
  },
}
