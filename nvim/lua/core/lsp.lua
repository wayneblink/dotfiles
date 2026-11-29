vim.lsp.config("*", {
  root_markers = { ".git" },
})

vim.lsp.enable({
  "angularls",
  "basedpyright",
  "clangd",
  "fennel_ls",
  "gopls",
  "lua_ls",
  "nixd",
  "ruby_lsp",
  "rust_analyzer",
  "sqls",
  "vtsls",
  "zls",
})

vim.opt.completeopt:append("noselect")

vim.diagnostic.config({
  virtual_text = true,
  jump = {
    on_jump = function(diagnostic, bufnr)
      if diagnostic then
        vim.diagnostic.open_float({ bufnr = bufnr })
      end
    end,
  },
})
