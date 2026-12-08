local M = {}

function M.pick_directory(on_select)
	local pickers = require("telescope.pickers")
	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")

	pickers
		.new({}, {
			prompt_title = "Select Directory",
			finder = finders.new_oneshot_job(
				{ "fd", "--type", "d", "--hidden", "--follow", "--exclude", ".git" },
				{ cwd = vim.fn.getcwd() }
			),
			sorter = conf.generic_sorter({}),
			attach_mappings = function(prompt_bufnr)
				actions.select_default:replace(function()
					local entry = action_state.get_selected_entry()
					actions.close(prompt_bufnr)
					if entry then
						on_select(entry[1])
					end
				end)
				return true
			end,
		})
		:find()
end

return M
