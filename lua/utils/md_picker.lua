local M = {}

local last_buf = nil

local function float_center(width, height)
	local screen_w = vim.opt.columns:get()
	local screen_h = vim.opt.lines:get() - vim.opt.cmdheight:get()
	local win_w = math.min(width, screen_w - 10)
	local win_h = math.min(height, screen_h - 4)
	return {
		relative = "editor",
		border = "rounded",
		width = win_w,
		height = win_h,
		row = math.floor((screen_h - win_h) / 2),
		col = math.floor((screen_w - win_w) / 2),
		style = "minimal",
	}
end

local function show_float(buf)
	local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
	local cfg = float_center(120, 50)
	cfg.title = " " .. name .. " "
	cfg.title_pos = "center"

	local win = vim.api.nvim_open_win(buf, true, cfg)
	vim.wo[win].cursorline = true
	vim.wo[win].wrap = true
	vim.wo[win].linebreak = true

	local function close_float()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, false)
		end
	end

	local function close_and_wipe()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, false)
		end
		if vim.api.nvim_buf_is_valid(buf) then
			vim.api.nvim_buf_delete(buf, { force = false })
		end
		last_buf = nil
	end

	vim.keymap.set("n", "<Esc>", close_float, { buffer = buf, silent = true, desc = "Minimize markdown float" })
	vim.keymap.set("n", "q", close_float, { buffer = buf, silent = true, desc = "Minimize markdown float" })
	vim.keymap.set("n", "<C-q>", close_and_wipe, { buffer = buf, silent = true, desc = "Close markdown float and reset" })
end

local function open_float_editor(filepath)
	local buf = vim.fn.bufadd(filepath)
	vim.fn.bufload(buf)
	last_buf = buf
	show_float(buf)
end

function M.open()
	-- Reopen minimized buffer if it's still loaded
	if last_buf and vim.api.nvim_buf_is_valid(last_buf) and vim.api.nvim_buf_is_loaded(last_buf) then
		show_float(last_buf)
		return
	end

	last_buf = nil
	local cwd = vim.fn.getcwd()
	local files = vim.fn.globpath(cwd, "*.md", false, true)

	if #files == 0 then
		vim.notify("No .md files found in " .. cwd, vim.log.levels.WARN)
		return
	end

	-- Single file: skip picker, open directly
	if #files == 1 then
		open_float_editor(files[1])
		return
	end

	local names = {}
	for i, f in ipairs(files) do
		names[i] = vim.fn.fnamemodify(f, ":t")
	end

	local picker_buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(picker_buf, 0, -1, false, names)
	vim.bo[picker_buf].buftype = "nofile"
	vim.bo[picker_buf].modifiable = false

	local cfg = float_center(60, #names)
	cfg.title = " Markdown Files "
	cfg.title_pos = "center"

	local picker_win = vim.api.nvim_open_win(picker_buf, true, cfg)
	vim.wo[picker_win].cursorline = true

	local function close_picker()
		if vim.api.nvim_win_is_valid(picker_win) then
			vim.api.nvim_win_close(picker_win, true)
		end
	end

	local function select_file()
		local row = vim.api.nvim_win_get_cursor(picker_win)[1]
		close_picker()
		open_float_editor(files[row])
	end

	local opts = { buffer = picker_buf, silent = true }
	vim.keymap.set("n", "<CR>", select_file, opts)
	vim.keymap.set("n", "<Esc>", close_picker, opts)
	vim.keymap.set("n", "q", close_picker, opts)
	vim.keymap.set("n", "<Tab>", function()
		local row = vim.api.nvim_win_get_cursor(picker_win)[1]
		vim.api.nvim_win_set_cursor(picker_win, { row % #names + 1, 0 })
	end, opts)
	vim.keymap.set("n", "<S-Tab>", function()
		local row = vim.api.nvim_win_get_cursor(picker_win)[1]
		vim.api.nvim_win_set_cursor(picker_win, { (row - 2) % #names + 1, 0 })
	end, opts)
end

return M
