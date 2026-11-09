return {
  "Pocco81/auto-save.nvim",
  config = function()
    require("auto-save").setup({
      enabled = true, 
      trigger_events = { "InsertLeave", "TextChanged" },
      condition = function(buf)
        return vim.bo[buf].buftype == ""
          and vim.bo[buf].modifiable
          and not vim.bo[buf].readonly
          and vim.api.nvim_buf_get_name(buf) ~= ""
      end,
      write_all_buffers = false,
      debounce_delay = 135, 
    })
  end,
}
