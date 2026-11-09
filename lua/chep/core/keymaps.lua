vim.keymap.set("n", "<C-q>", "<Cmd>bd!<CR>", { silent = true, desc = "Fechar aba/buffer atual" })
vim.keymap.set("t", "<C-q>", [[<C-\><C-n><Cmd>bd!<CR>]], { silent = true, desc = "Fechar aba/buffer do terminal" })

vim.keymap.set("t", "<A-h>", [[<C-\><C-n><Cmd>wincmd h<CR>]], { silent = true })
vim.keymap.set("t", "<A-l>", [[<C-\><C-n><Cmd>wincmd l<CR>]], { silent = true })
vim.keymap.set("t", "<A-j>", [[<C-\><C-n><Cmd>wincmd j<CR>]], { silent = true })
vim.keymap.set("t", "<A-k>", [[<C-\><C-n><Cmd>wincmd k<CR>]], { silent = true })

vim.keymap.set('n', '<M-Insert>', vim.lsp.buf.code_action, { desc = 'LSP Code Action' })

vim.keymap.set("n", "<F5>", function()
  require("chep.core.runner").run()
end, { desc = "Compilar / executar arquivo ou projeto" })
