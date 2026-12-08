return {
  "nvim-treesitter/nvim-treesitter",

  event = { "BufReadPost", "BufNewFile" },

  cmd = { "TSInstall", "TSBufEnable", "TSBufDisable", "TSModuleInfo" },

  build = ":TSUpdate",

  opts = {
    ensure_installed = { "bibtex", "latex", "markdown", "markdown_inline" },
    highlight = { enable = true },
    indent = { enable = true },
  },

  config = function(_, opts)
    require("nvim-treesitter").setup(opts)
    -- disable built-in TODO/BUG/NOTE highlights (managed by custom matchadd in core/init.lua)
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang then return end
        local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
        if ok and query then
          query.query:disable_capture("comment.error")
          query.query:disable_capture("comment.warning")
          query.query:disable_capture("comment.todo")
          query.query:disable_capture("comment.note")
        end
      end,
    })
  end,
}

