-- Explorador a la derecha, como VS Code (workbench.sideBar.location = right).
-- Ctrl+b o Alt+b lo abren y lo cierran (también dentro del árbol; Alt+b también
-- desde el chat de Claude, en modo terminal), en la carpeta donde
-- abriste nvim: la misma en la que arranca Claude (<leader>ac).
-- Ctrl+b ya no hace "página arriba" en modo normal; para eso queda Ctrl+u.
local function toggle_tree()
  require("neo-tree.command").execute({ toggle = true, dir = vim.uv.cwd() })
end

-- El árbol y Claude se abren los dos con "botright": el último en abrirse queda
-- en el extremo derecho. Si Claude aparece con el árbol ya abierto, el árbol
-- vuelve al extremo derecho (código | Claude | árbol), sin cambiar los anchos.
local function tree_to_far_right()
  local tree, claude
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    if ft == "neo-tree" then
      tree = win
    elseif ft == "claudecode" and vim.api.nvim_win_get_config(win).relative == "" then
      claude = win
    end
  end
  if not (tree and claude) then
    return
  end
  if vim.api.nvim_win_get_position(tree)[2] > vim.api.nvim_win_get_position(claude)[2] then
    return
  end
  local tree_w, claude_w = vim.api.nvim_win_get_width(tree), vim.api.nvim_win_get_width(claude)
  vim.api.nvim_win_call(tree, function()
    vim.cmd("wincmd L")
  end)
  vim.api.nvim_win_set_width(tree, tree_w)
  vim.api.nvim_win_set_width(claude, claude_w)
end

return {
  -- LazyVim le da <C-b> a noice ("Scroll Backward" de la doc LSP, y si no hay
  -- doc hace página arriba) y como noice carga después, pisaba el toggle.
  { "folke/noice.nvim", keys = { { "<c-b>", false, mode = { "i", "n", "s" } } } },
  {
    "nvim-neo-tree/neo-tree.nvim",
    init = function()
      -- Este init reemplaza el de LazyVim (lazy.nvim no los combina), así que se
      -- repite su arranque: con `nvim .` carga neo-tree, que toma el lugar de
      -- netrw y abre el árbol a la derecha.
      vim.api.nvim_create_autocmd("BufEnter", {
        group = vim.api.nvim_create_augroup("Neotree_start_directory", { clear = true }),
        once = true,
        callback = function()
          if package.loaded["neo-tree"] then
            return
          end
          local stats = vim.uv.fs_stat(vim.fn.argv(0))
          if stats and stats.type == "directory" then
            require("neo-tree")
          end
        end,
      })
      vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType" }, {
        group = vim.api.nvim_create_augroup("tree_right_of_claude", { clear = true }),
        callback = function()
          vim.schedule(tree_to_far_right)
        end,
      })
    end,
    keys = {
      { "<C-b>", toggle_tree, desc = "Explorer NeoTree (toggle)" },
      { "<M-b>", toggle_tree, mode = { "n", "t" }, desc = "Explorer NeoTree (toggle)" },
    },
    opts = {
      window = {
        position = "right",
        mappings = {
          ["<C-b>"] = "close_window",
          ["<M-b>"] = "close_window",
        },
      },
    },
  },
}
