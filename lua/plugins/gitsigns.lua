return {
	"lewis6991/gitsigns.nvim",
	opts = {
		on_attach = function(bufnr)
			local git = require("gitsigns")
			local function map(mode, key, action, desc)
				vim.keymap.set(mode, "<leader>h" .. key, action, { buffer = bufnr, desc = desc })
			end

			local function navigate(direction)
				return function()
					-- Unlike :foldopen!, zv also works on lines outside a fold.
					git.nav_hunk(direction, { foldopen = false })
					vim.cmd.normal({ "zv", bang = true })
				end
			end
			map("n", "n", navigate("next"), "Next hunk")
			map("n", "p", navigate("prev"), "Previous hunk")
			map("n", "v", git.preview_hunk, "View hunk")
			map("n", "s", git.stage_hunk, "Stage/unstage hunk")
			map("x", "s", function()
				git.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, "Stage/unstage selected lines")
		end,
	},
}

