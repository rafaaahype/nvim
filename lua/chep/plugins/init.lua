local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local output = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath
  })
  if vim.v.shell_error ~= 0 then
    error("Falha ao instalar lazy.nvim: " .. output)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  require("chep.plugins.ui"),
  require("chep.plugins.dashboard"),
  require("chep.plugins.explorer"),
  require("chep.plugins.telescope"),
  require("chep.plugins.lsp"),
  require("chep.plugins.cmp"),
  require("chep.plugins.treesitter"),
  require("chep.plugins.terminal"),
  require("chep.plugins.git"),
  require("chep.plugins.neocord"),
  require("chep.plugins.indent"),
  require("chep.plugins.autopairs"),
  require("chep.plugins.autotag"),
  require("chep.plugins.liveserver"),
  require("chep.plugins.autosave"),
  require("chep.plugins.notify"),
  require("chep.plugins.arduino"),
  require("chep.plugins.ufo"),
  require("chep.plugins.statuscol"),
  require("chep.plugins.instant"),
  require("chep.plugins.navic"),
  require("chep.plugins.jdtls"),
  require("chep.plugins.diffview"),
  require("chep.plugins.codelens"),
  require("chep.plugins.dap"),
})
