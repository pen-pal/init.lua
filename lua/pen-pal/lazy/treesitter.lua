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
				"python",
				"rust",
				"ruby",
				"bash",
				"c",
				"cpp",
				"zig",
				"yaml",
				"helm",
				"toml",
				"dockerfile",
				"terraform",
				"hcl",
				"sql",
				"markdown",
				"markdown_inline",
				"regex",
				"diff",
				"java",
				"angular",
				"scss",
				"xml",
				"make",
				"csv",
				"gomod",
				"gosum",
				"ocaml",
				"ocaml_interface",
				-- parser only: snacks.image uses it to render math inline
				-- (tex + markdown). Highlighting stays with vimtex, see below.
				"latex",
			}

			local group = vim.api.nvim_create_augroup("pen-palTreesitter", { clear = true })
			vim.treesitter.language.register("yaml", "yaml.helm-values")

			local function start_highlighting(bufnr)
				if vim.bo[bufnr].buftype ~= "" or vim.b[bufnr].bigfile or vim.bo[bufnr].filetype == "tex" then
					return
				end
				pcall(vim.treesitter.start, bufnr)
			end

			vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
				group = group,
				callback = function(args)
					start_highlighting(args.buf)
				end,
			})

			vim.api.nvim_create_autocmd("User", {
				group = group,
				pattern = "VeryLazy",
				once = true,
				callback = function()
					require("nvim-treesitter").install(parsers):await(function()
						vim.schedule(function()
							for _, buf in ipairs(vim.api.nvim_list_bufs()) do
								if vim.api.nvim_buf_is_loaded(buf) and not vim.treesitter.highlighter.active[buf] then
									start_highlighting(buf)
								end
							end
						end)
					end)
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
