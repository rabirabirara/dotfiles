-- Syntax highlighting and parsing
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master", -- "main" needs a newer Neovim than 0.11
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "bash", "c", "cpp", "lua", "markdown", "markdown_inline", "python", "vim", "vimdoc", "rust", "haskell" },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },
}
