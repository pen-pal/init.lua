return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" }, -- lazy-load on opening a file
	dependencies = {
		"stevearc/conform.nvim",
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		"hrsh7th/nvim-cmp",
		"L3MON4D3/LuaSnip",
		"saadparwaiz1/cmp_luasnip",
		"j-hui/fidget.nvim",
		"b0o/schemastore.nvim",
	},

	config = function()
		-- NOTE: conform is configured in lazy/conform.lua. Do not call
		-- conform.setup() here — an empty setup would wipe those formatters.
		local cmp = require("cmp")
		local cmp_lsp = require("cmp_nvim_lsp")
		require("fidget").setup({})
		require("mason").setup()

		-- Server config uses the native vim.lsp.config API. (mason-lspconfig v2
		-- removed `handlers`, so per-server setup can no longer live there.)
		-- "*" applies to every server: cmp's completion capabilities (snippets…).
		vim.lsp.config("*", { capabilities = cmp_lsp.default_capabilities() })

		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					runtime = { version = "LuaJIT" },
					diagnostics = { globals = { "vim" } },
					-- library managed on-demand by lazydev.nvim
					workspace = { checkThirdParty = false },
					format = {
						enable = true,
						-- NOTE: the values should be STRINGS
						defaultConfig = { indent_style = "space", indent_size = "2" },
					},
				},
			},
		})

		vim.lsp.config("zls", {
			root_markers = { ".git", "build.zig", "zls.json" },
			settings = {
				zls = { enable_inlay_hints = true, enable_snippets = true, warn_style = true },
			},
		})
		vim.g.zig_fmt_parse_errors = 0
		vim.g.zig_fmt_autosave = 0

		vim.lsp.config("tailwindcss", {
			filetypes = {
				"html",
				"css",
				"scss",
				"javascript",
				"javascriptreact",
				"typescript",
				"typescriptreact",
				"vue",
				"svelte",
				"heex",
			},
		})

		vim.lsp.config("yamlls", {
			root_dir = function(bufnr, on_dir)
				-- Chart files can match unrelated schemas from the YAML catalog.
				if not vim.fs.root(bufnr, "Chart.yaml") then
					on_dir(vim.fs.root(bufnr, ".git"))
				end
			end,
			settings = {
				yaml = {
					schemaStore = { enable = false, url = "" },
					schemas = require("schemastore").yaml.schemas(),
				},
			},
		})

		vim.lsp.config("jsonls", {
			settings = {
				json = {
					schemas = require("schemastore").json.schemas(),
					validate = { enable = true },
				},
			},
		})

		require("mason-lspconfig").setup({
			ensure_installed = {
				"lua_ls",
				"rust_analyzer",
				"gopls",
				"vtsls",
				"tailwindcss",
				"ruby_lsp",
				"yamlls",
				"jsonls",
				"texlab",
				"pyright",
				"ruff", -- python lint + format
				"bashls",
				"terraformls",
				"tofu_ls",
				"tflint",
				"cssls",
				"taplo", -- toml
				"angularls",
				"jdtls", -- java (JDK path set in init.lua)
				"helm_ls",
			},
			-- every installed server is enabled automatically, except duplicates
			-- that fight over a filetype (keep pyright for Python, vtsls for
			-- JS/TS) and stylua, which is a formatter run by conform.
			automatic_enable = { exclude = { "pylsp", "ts_ls", "stylua", "terraformls", "tofu_ls" } },
		})

		local function infrastructure_root(is_tofu_server)
			return function(bufnr, on_dir)
				local root = vim.fs.root(bufnr, { ".terraform", ".git" })
					or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
					or vim.fn.getcwd()
				local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 100, false)
				local is_tofu = vim.startswith(vim.bo[bufnr].filetype, "opentofu")
					or ("\n" .. table.concat(lines, "\n")):match("\n%s*encryption%s*{") ~= nil
					or #vim.fn.globpath(root, "*.tofu", false, true) > 0
					or vim.fn.filereadable(root .. "/.tofu") == 1
					or vim.fn.filereadable(root .. "/terraform.tofu.lock.hcl") == 1

				if is_tofu == is_tofu_server then
					on_dir(root)
				end
			end
		end

		vim.lsp.config("terraformls", { root_dir = infrastructure_root(false) })
		vim.lsp.config("tofu_ls", {
			filetypes = { "terraform", "terraform-vars", "opentofu", "opentofu-vars" },
			root_dir = infrastructure_root(true),
		})
		vim.lsp.enable({ "terraformls", "tofu_ls" })

		-- installed through opam, not mason, so it is enabled by hand
		if vim.fn.executable("ocamllsp") == 1 then
			vim.lsp.enable("ocamllsp")
		end

		local cmp_select = { behavior = cmp.SelectBehavior.Select }

		cmp.setup({
			snippet = {
				expand = function(args)
					require("luasnip").lsp_expand(args.body) -- For `luasnip` users.
				end,
			},
			mapping = cmp.mapping.preset.insert({
				["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
				["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
				["<C-y>"] = cmp.mapping.confirm({ select = true }),
				["<C-Space>"] = cmp.mapping.complete(),
			}),
			sources = cmp.config.sources({
				{ name = "lazydev", group_index = 0 }, -- nvim Lua API; skips others on require paths
				{ name = "nvim_lsp" },
				{ name = "orgmode" }, -- tags, TODO keywords, #+ directives, links
				{ name = "luasnip" }, -- For luasnip users.
			}, {
				{ name = "buffer" },
			}),
		})

		vim.diagnostic.config({
			-- update_in_insert = true,
			float = {
				focusable = false,
				style = "minimal",
				border = "rounded",
				source = "always",
				header = "",
				prefix = "",
			},
		})
	end,
}
