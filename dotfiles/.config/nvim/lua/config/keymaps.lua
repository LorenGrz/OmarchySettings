-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- Tabs (buffers de bufferline) con Alt+1..5, también desde el panel de Claude.
-- Si el foco está en Claude o en el árbol, primero salta a la ventana de código
-- para no reemplazar ese panel por el archivo.
local function es_codigo(win)
  local buf = vim.api.nvim_win_get_buf(win)
  return vim.bo[buf].buftype == "" and vim.bo[buf].buflisted
end

local function ir_a_tab(n)
  return function()
    if not es_codigo(0) then
      local destino
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if es_codigo(win) then
          destino = win
          break
        end
      end
      if not destino then
        return
      end
      vim.cmd("stopinsert")
      vim.api.nvim_set_current_win(destino)
    end
    vim.cmd("BufferLineGoToBuffer " .. n)
  end
end

for n = 1, 5 do
  map({ "n", "t" }, "<M-" .. n .. ">", ir_a_tab(n), { desc = "Ir a la tab " .. n })
end

-- Ctrl+w cierra la tab actual (reemplaza el prefijo de ventanas de Vim).
map("n", "<C-w>", function()
  Snacks.bufdelete()
end, { desc = "Cerrar tab" })

-- LazyVim arma estos atajos sobre <C-w>; se redefinen para que no cierren tabs.
map("n", "<C-h>", "<cmd>wincmd h<cr>", { desc = "Go to Left Window" })
map("n", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Go to Lower Window" })
map("n", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Go to Upper Window" })
map("n", "<C-l>", "<cmd>wincmd l<cr>", { desc = "Go to Right Window" })
map("n", "<leader>-", "<cmd>split<cr>", { desc = "Split Window Below" })
map("n", "<leader>|", "<cmd>vsplit<cr>", { desc = "Split Window Right" })
map("n", "<leader>wd", "<cmd>close<cr>", { desc = "Delete Window" })

-- Alt+l corre el divisor vertical a la derecha y Alt+h a la izquierda, según la
-- ventana con foco: si tiene vecina a la derecha se mueve su borde derecho; si es
-- la de más a la derecha, su borde izquierdo. Funciona también desde el chat de
-- Claude (modo terminal) sin salir de él.
local function mover_divisor(hacia_derecha)
  return function()
    local tiene_derecha = vim.fn.winnr("l") ~= vim.fn.winnr()
    local delta = (hacia_derecha == tiene_derecha) and "+5" or "-5"
    vim.cmd("vertical resize " .. delta)
  end
end

map({ "n", "t" }, "<M-l>", mover_divisor(true), { desc = "Mover divisor a la derecha" })
map({ "n", "t" }, "<M-h>", mover_divisor(false), { desc = "Mover divisor a la izquierda" })

-- Alt+c (abrir/cerrar Claude) vive en lua/plugins/claude-alt-c.lua.
