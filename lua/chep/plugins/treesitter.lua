return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    ts.setup({})
    ts.install({ "javascript", "typescript", "tsx", "html", "css", "c", "cpp", "lua", "odin", "python", "java", "sql", "vim", "vimdoc" })
    vim.treesitter.language.register("cpp", "arduino")

    local function attach(buf)
      if vim.bo[buf].buftype ~= "" then return end
      local ok = pcall(vim.treesitter.start, buf)
      if ok then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("ChepTreesitter", { clear = true }),
      callback = function(args) attach(args.buf) end,
    })
  end,
}
