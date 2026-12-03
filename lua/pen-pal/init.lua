require("pen-pal.set")
require("pen-pal.remap")
require("pen-pal.lazy_init")

-- DO.not
-- DO NOT INCLUDE THIS

-- If i want to keep doing lsp debugging
-- function restart_htmx_lsp()
--     require("lsp-debug-tools").restart({ expected = {}, name = "htmx-lsp", cmd = { "htmx-lsp", "--level", "DEBUG" }, root_dir = vim.loop.cwd(), });
-- end

-- DO NOT INCLUDE THIS
-- DO.not

local augroup = vim.api.nvim_create_augroup
local penpalGroup = augroup("pen-pal", {})

local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup("HighlightYank", {})

function R(name)
	require("plenary.reload").reload_module(name)
end

local function helm_template(path)
	local chart = vim.fs.root(path, "Chart.yaml")
	local relative = chart and vim.fs.relpath(chart, path)
	if relative and vim.startswith(relative, "templates/") then
		return "helm"
	end
end

local function helm_values(path)
	local dir = vim.fs.dirname(path)
	if vim.uv.fs_stat(vim.fs.joinpath(dir, "Chart.yaml")) then
		return "yaml.helm-values"
	end
end

vim.filetype.add({
	extension = {
		templ = "templ",
	},
	pattern = {
		[".*/templates/.*"] = { helm_template, { priority = 10 } },
		[".*/values%.ya?ml"] = helm_values,
		[".*/values%-[^/]+%.ya?ml"] = helm_values,
	},
})

-- bigfile guard: on very large files (>1.5MB) disable expensive features so
-- editing stays responsive. Treesitter checks vim.b.bigfile before starting.
autocmd("BufReadPre", {
	group = penpalGroup,
	callback = function(args)
		local ok, stats = pcall((vim.uv or vim.loop).fs_stat, args.file)
		if ok and stats and stats.size > 1.5 * 1024 * 1024 then
			vim.b[args.buf].bigfile = true
			vim.opt_local.foldmethod = "manual"
			vim.opt_local.spell = false
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(args.buf) then
					vim.bo[args.buf].syntax = ""
				end
			end)
		end
	end,
})

autocmd("TextYankPost", {
	group = yank_group,
	pattern = "*",
	callback = function()
		vim.hl.on_yank({
			higroup = "IncSearch",
			timeout = 40,
		})
	end,
})

autocmd({ "BufWritePre" }, {
	group = penpalGroup,
	pattern = "*",
	command = [[%s/\s\+$//e]],
})

autocmd("LspAttach", {
	group = penpalGroup,
	callback = function(e)
		local opts = { buffer = e.buf }
		vim.keymap.set("n", "gd", function()
			vim.lsp.buf.definition()
		end, opts)
		vim.keymap.set("n", "K", function()
			vim.lsp.buf.hover()
		end, opts)
		vim.keymap.set("n", "<leader>vws", function()
			vim.lsp.buf.workspace_symbol()
		end, opts)
		vim.keymap.set("n", "<leader>vd", function()
			vim.diagnostic.open_float()
		end, opts)
		vim.keymap.set("n", "<leader>vca", function()
			vim.lsp.buf.code_action()
		end, opts)
		vim.keymap.set("n", "<leader>vrr", function()
			vim.lsp.buf.references()
		end, opts)
		vim.keymap.set("n", "<leader>vrn", function()
			vim.lsp.buf.rename()
		end, opts)
		vim.keymap.set("i", "<C-h>", function()
			vim.lsp.buf.signature_help()
		end, opts)
		vim.keymap.set("n", "[d", function()
			vim.diagnostic.goto_next()
		end, opts)
		vim.keymap.set("n", "]d", function()
			vim.diagnostic.goto_prev()
		end, opts)

		-- inlay hints (inline types/params) — on by default, toggle with <leader>ih
		local client = vim.lsp.get_client_by_id(e.data.client_id)
		if client and client:supports_method("textDocument/inlayHint") then
			pcall(vim.lsp.inlay_hint.enable, true, { bufnr = e.buf })
			vim.keymap.set("n", "<leader>ih", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = e.buf }), { bufnr = e.buf })
			end, opts)
		end
	end,
})

require("pen-pal.pandoc")
require("pen-pal.preview")
require("pen-pal.diagnostics")
require("pen-pal.ux")
require("pen-pal.tasks")
require("pen-pal.jupyter")

vim.g.netrw_browse_split = 0
vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25
-- hide dotfiles in netrw (toggle visibility with `gh`)
vim.g.netrw_hide = 1
-- vim.g.netrw_list_hide = [[\(^\|\s\s\)\zs\.\S\+]]
vim.g.netrw_list_hide = ""
-- vim.opt.clipboard = "unnamed"
vim.opt.termguicolors = true

-- Theme: <leader>Ut picks one (live preview), <leader>Ub flips dark/light.
-- (Capital U: <leader>u is undotree, and a <leader>u* map would delay it.)
-- The choice is remembered across restarts.
local theme_file = vim.fn.stdpath("state") .. "/theme"
local saved = vim.fn.filereadable(theme_file) == 1 and vim.fn.readfile(theme_file) or {}
vim.o.background = saved[2] or "dark"
if not pcall(vim.cmd.colorscheme, saved[1] or "rose-pine-moon") then
	vim.cmd.colorscheme("rose-pine-moon")
end
autocmd("ColorScheme", {
	group = penpalGroup,
	callback = function(e)
		vim.fn.writefile({ e.match, vim.o.background }, theme_file)
	end,
})
vim.keymap.set("n", "<leader>Ut", function()
	require("telescope.builtin").colorscheme({ enable_preview = true, ignore_builtins = true })
end, { desc = "Pick theme" })
vim.keymap.set("n", "<leader>Ub", function()
	vim.o.background = vim.o.background == "dark" and "light" or "dark"
end, { desc = "Toggle dark/light" })

vim.keymap.set("n", "<leader>n", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file explorer" })
