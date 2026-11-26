-- Alt+c abre/cierra el panel de Claude, además de <leader>ac. También desde
-- adentro del chat (modo terminal), para cerrarlo sin salir primero.
-- Va en los keys del plugin y no en keymaps.lua: claudecode.nvim carga recién
-- con uno de sus atajos, y antes de eso :ClaudeCode no existe. Así Alt+c lo carga.
return {
  {
    "coder/claudecode.nvim",
    keys = {
      { "<M-c>", "<cmd>ClaudeCode<cr>", mode = { "n", "t" }, desc = "Toggle Claude" },
    },
  },
}
