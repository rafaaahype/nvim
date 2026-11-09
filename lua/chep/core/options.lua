vim.opt.number = true
vim.opt.termguicolors = true
vim.g.mapleader = "="

vim.opt.guicursor = "n-v-c-i-ci-ve:block-blinkwait175-blinkoff150-blinkon175"

vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.softtabstop = 2

vim.g.live_server = {
  port = 5500,
  browser = nil,
}

-- Desativar o netrw antes de carregar os plugins do explorador.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.maplocalleader = "="
vim.filetype.add({ extension = { ino = "arduino", odin = "odin" } })
