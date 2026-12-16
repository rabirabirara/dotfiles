-- File explorer, fuzzy finder, git signs
return {
  -- Reload buffers as soon as files change on disk (local plugin)
  { dir = "~/Source/autoread.nvim", lazy = false, opts = {} },
  { "lewis6991/gitsigns.nvim", opts = {} },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
    },
  },
}
