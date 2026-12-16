-- Language servers
return {
  {
    "mason-org/mason-lspconfig.nvim", -- enables servers installed with Mason
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = {},
  },
}
