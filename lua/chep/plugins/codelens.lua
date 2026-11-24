return {
  "VidocqH/lsp-lens.nvim",
  event = "BufReadPost",
  opts = {
    ignore_filetype = { "prisma", "java" },
    enable_variable_references = true,
    include_declaration = true,
    sections = {
      definition = true,
      references = true,
      implementation = true,
    },
  }
}
