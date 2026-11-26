-- Los .md se abren ya renderizados (títulos, tablas, checkboxes, code blocks)
-- dentro de nvim: los edita un agente, acá solo se leen. En modo insert se ve
-- el texto plano. <leader>um alterna entre renderizado y texto plano.
return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown" },
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
  opts = {},
  keys = {
    { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle Render Markdown" },
  },
}
