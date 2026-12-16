-- Completion, autopairs, surround, formatting
return {
  -- Local LLM completion, served by llama.cpp
  {
    "ggml-org/llama.vim",
    init = function()
      -- Keep Shift+Tab for leaving insert mode
      -- A trigger starting with Space would delay every space typed in Insert mode
      vim.g.llama_config = { keymap_fim_accept_line = "<C-j>", keymap_fim_trigger = "<M-f>" }
    end,
  },
  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>f",
        function() require("conform").format({ async = true }) end,
        mode = { "n", "v" },
        desc = "Format",
      },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        sh = { "shfmt" },
        python = { "ruff_format" },
      },
      default_format_opts = { lsp_format = "fallback" },
    },
  },
}
