return {
  "lukas-reineke/indent-blankline.nvim",

  main = "ibl",

  dependencies = { "nvim-treesitter/nvim-treesitter" },

  event = { "BufReadPre", "BufNewFile" },

  opts = {
    scope = { enabled = true },
  },

  init = function()
    require("utils").load_mappings("blankline")
  end,
}
