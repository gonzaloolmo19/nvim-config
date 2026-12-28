-- Neovim 0.13 passes a list of nodes per capture. The master branch's
-- injection directives still expect a single node, even for one match.
local function setup_injections()
	local query = vim.treesitter.query
	local function language_directive(name, resolve)
		query.add_directive(name, function(match, _, source, directive, metadata)
			local node = match[directive[2]][1]
			local text = vim.treesitter.get_node_text(node, source):lower()
			metadata["injection.language"] = resolve(text)
		end, { force = true })
	end

	local aliases = { ex = "elixir", pl = "perl", sh = "bash", ts = "typescript", uxn = "uxntal" }
	language_directive("set-lang-from-info-string!", function(lang)
		return vim.filetype.match({ filename = "example." .. lang }) or aliases[lang] or lang
	end)

	local script_types = {
		importmap = "json",
		module = "javascript",
		["application/ecmascript"] = "javascript",
		["text/ecmascript"] = "javascript",
	}
	language_directive("set-lang-from-mimetype!", function(mime)
		return script_types[mime] or mime:match("[^/]+$")
	end)

	query.add_directive("downcase!", function(match, _, source, directive, metadata)
		local id = directive[2]
		metadata[id] = metadata[id] or {}
		metadata[id].text = vim.treesitter.get_node_text(match[id][1], source, { metadata = metadata[id] }):lower()
	end, { force = true })
end

return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	branch = "master",
	lazy = false,
	config = function(_, opts)
		if vim.fn.has("nvim-0.13") == 1 then
			setup_injections()
		end
		require("nvim-treesitter.configs").setup(opts)
	end,
	opts = {
		ensure_installed = {
			"bash",
			"c",
			"diff",
			"html",
			"lua",
			"luadoc",
			"markdown",
			"markdown_inline",
			"query",
			"vim",
			"vimdoc",
			"cpp",
			"rust",
			"python",
		},
		-- Autoinstall languages that are not installed
		auto_install = true,
		highlight = {
			enable = true,
			-- Some languages depend on vim's regex highlighting system (such as Ruby) for indent rules.
			--  If you are experiencing weird indenting issues, add the language to
			--  the list of additional_vim_regex_highlighting and disabled languages for indent.
			additional_vim_regex_highlighting = { "ruby" },
		},
		-- c/cpp: their indent queries use #not-kind-eq?, which errors on Nvim 0.13 with the
		-- master branch and leaves every line at column 0. Fall back to the built-in cindent.
		indent = { enable = true, disable = { "ruby", "c", "cpp" } },
	},
}
