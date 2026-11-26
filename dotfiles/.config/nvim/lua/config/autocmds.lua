-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Sin corrector ortográfico (LazyVim lo prende en inglés y marca todo el español).
-- Corre después del de LazyVim, así que se mantiene el wrap. Space u s lo prende a mano.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("sin_spell", { clear = true }),
  pattern = { "text", "plaintext", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.spell = false
  end,
})
