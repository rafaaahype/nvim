return {
  {
    "SmiteshP/nvim-navic",

    config = function()
      local navic = require("nvim-navic")

      navic.setup({
        highlight = true,
        separator = " > ",
        depth_limit = 5,
      })

      vim.o.winbar =
        "%{%v:lua.require'nvim-navic'.get_location()%}"
    end,
  },
}
