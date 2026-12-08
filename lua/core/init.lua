local opt = vim.opt
local g = vim.g

local utils = require("utils")

g.mapleader = " "

mappings = require("core.mappings")
utils.load_mappings("general")

require("core.abbreviations")

-------------------------------------- plugins -----------------------------------------
local lazy_opts = require("core.lazy_opts")
lazy_opts.spec = {
	{ import = "core.plugins" },
	{ import = "add_plugins" },
}
require("lazy").setup(lazy_opts)

-------------------------------------- options ------------------------------------------
opt.laststatus = 3
opt.showmode = true

opt.cedit = ""
opt.cmdheight = 1
opt.pumheight = 8 -- keep completion menu short so docs have room
opt.scrolloff = 10 -- avoid sitting on the last line in the first place

opt.clipboard = "unnamedplus"
opt.cursorline = true

-- Indenting
opt.expandtab = true
opt.shiftwidth = 2
opt.smartindent = true
opt.tabstop = 2
opt.softtabstop = 2

opt.fillchars = {
	eob = " ",
	vert = "│",
	vertleft = "│",
	vertright = "│",
	verthoriz = "┼",
}

opt.ignorecase = true
opt.smartcase = true
opt.mouse = "a"

-- Numbers
opt.number = true
opt.numberwidth = 2
opt.ruler = true

-- Nvim intro
vim.opt.shortmess:append("sI")

-- Searching
opt.signcolumn = "yes"
opt.splitbelow = true
opt.splitright = true
opt.termguicolors = true
opt.timeoutlen = 400
opt.undofile = true

-- interval for writing swap file to disk, also used by gitsigns
opt.swapfile = false

-- go to previous/next line with h,l,left arrow and right arrow
-- when cursor reaches end/beginning of line
opt.whichwrap:append("<>[]hl")

-- Always show absolute number on the current line, relative numbers elsewhere
opt.number = true
opt.relativenumber = true

-- disable some default providers
for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
	vim.g["loaded_" .. provider .. "_provider"] = 0
end

-------------------------------------- autocmds ------------------------------------------
local autocmd = vim.api.nvim_create_autocmd

-- dont list quickfix buffers
autocmd("FileType", {
	pattern = "qf",
	callback = function()
		vim.opt_local.buflisted = false
	end,
})

-- disable command history window (q:)
autocmd("CmdWinEnter", {
	callback = function()
		vim.api.nvim_win_close(0, true)
	end,
})

-- which keys off in terminal buffer
autocmd("TermOpen", {
	callback = function(ev)
		vim.keymap.set("t", "<Space>", "<Space>", { buffer = ev.buf, nowait = true, silent = true })
	end,
})

-- highlight todo keywords in buffers (set after colorscheme so they aren't overwritten)
local function set_hl_keywords()
	vim.api.nvim_set_hl(0, "HlBug", { fg = "#FF8C00", bold = true })
	vim.api.nvim_set_hl(0, "HlReview", { fg = "#4FC3F7", bold = true })
	vim.api.nvim_set_hl(0, "HlDeepReview", { fg = "#4FC3F7", bold = true })
	vim.api.nvim_set_hl(0, "HlNewCode", { fg = "#FF0000", bold = true })
	vim.api.nvim_set_hl(0, "HlPrReview", { fg = "#00FF00", bold = true })
end
set_hl_keywords()
autocmd("ColorScheme", { callback = set_hl_keywords })

autocmd({ "BufReadPost", "BufNewFile" }, {
	callback = function()
		vim.fn.matchadd("HlBug", [[\C\<BUG:]])
		vim.fn.matchadd("HlReview", [[\C\<REVIEW:]])
		vim.fn.matchadd("HlDeepReview", [[\C\<DEEPREVIEW:]])
		vim.fn.matchadd("HlNewCode", [[\C\<NEW-CODE:]])
		vim.fn.matchadd("HlPrReview", [[\C\<PR-REVIEW:]])
	end,
})
