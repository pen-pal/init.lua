return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
		lazy = false,
		init = function()
			local parsers = {
				"lua",
				"vim",
				"vimdoc",
				"query",
				"javascript",
				"typescript",
				"tsx",
				"html",
				"css",
				"json",
				"gitignore",
				"go",
				"python", "rust", "ruby", "bash", "c", "cpp", "zig",
				"yaml", "toml", "dockerfile", "terraform", "hcl", "sql",
				"markdown", "markdown_inline", "regex", "diff",
				"java", "angular", "scss", "xml", "make", "csv", "gomod", "gosum",
				"ocaml", "ocaml_interface",
				-- parser only: snacks.image uses it to render math inline
				-- (tex + markdown). Highlighting stays with vimtex, see below.
				"latex",
			}

			local group = vim.api.nvim_create_augroup("pen-palTreesitter", { clear = true })
			vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
				group = group,
				callback = function()
					if vim.bo.buftype ~= "" then
						return
					end

					if vim.b.bigfile then return end
					-- vimtex syntax drives its math-zone detection/text objects
					if vim.bo.filetype == "tex" then return end
					pcall(vim.treesitter.start, 0)
				end,
			})

			vim.api.nvim_create_autocmd("User", {
				group = group,
				pattern = "VeryLazy",
				once = true,
				callback = function()
					require("nvim-treesitter").install(parsers)
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		lazy = false,
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = {
					enable = true,
					lookahead = true,
					keymaps = {
						["af"] = "@function.outer",
						["if"] = "@function.inner",
					},
				},
			})
		end,
	},
}
