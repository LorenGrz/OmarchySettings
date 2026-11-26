-- Abrir carpetas como en un IDE y ver los archivos ocultos (.claude, .agents...).
--
-- <leader>fp y la "p" del dashboard: Projects. Por defecto snacks busca repos en
-- ~/projects a 2 niveles, y los repos agrupados en una carpeta quedan a 3
-- (~/projects/<grupo>/<repo>). Ahora busca a 4 niveles por .git (repos y worktrees)
-- o AGENTS.md (workspaces que agrupan repos). Al elegir uno hace cd y abre su sesión o el buscador.
--
-- <leader>fd: cualquier carpeta de ~ (ocultas incluidas), hace cd y abre el árbol.

local function abrir_carpeta()
  local home = vim.fn.expand("~")
  Snacks.picker.pick({
    title = "Abrir carpeta",
    finder = "proc",
    cmd = "fd",
    -- fd respeta los .gitignore de cada repo; estos excludes cortan el ruido de ~.
    args = {
      "--type", "d", "--hidden", "--max-depth", "5", "--absolute-path",
      "--exclude", ".git", "--exclude", "node_modules", "--exclude", ".cache",
      "--exclude", ".local", "--exclude", ".npm", "--exclude", ".cargo",
      "--exclude", ".mozilla", "--exclude", ".var",
      ".", home,
    },
    transform = function(item)
      item.file = item.text:gsub("/$", "")
      item.dir = true
    end,
    format = "file",
    preview = "directory",
    confirm = function(picker, item)
      picker:close()
      if not item then
        return
      end
      vim.fn.chdir(item.file)
      require("neo-tree.command").execute({ dir = item.file })
    end,
  })
end

return {
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>fd", abrir_carpeta, desc = "Abrir carpeta" },
    },
    opts = {
      picker = {
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = { hidden = true },
          projects = {
            dev = { "~/projects" },
            max_depth = 4,
            patterns = { ".git", "AGENTS.md" },
          },
        },
      },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      filesystem = {
        filtered_items = {
          -- Muestra ocultos e ignorados por git (atenuados), como VS Code.
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
        },
      },
    },
  },
}
