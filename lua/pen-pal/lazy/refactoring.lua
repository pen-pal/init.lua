-- ThePrimeagen/refactoring.nvim: tree-sitter + LSP refactors and debug prints.
-- Languages: C, C++, C#, Go, Java, JS/TS, Lua, PHP, Python, Ruby, Vimscript.
--
-- Most keys are operators: give them a motion or textobject (`<leader>reip`
-- extracts the paragraph) or use them on a visual selection. Doubling the last
-- letter acts on the current line.
--
-- Upstream suggests <leader>p* for the debug prints; those clash with Prime's
-- own <leader>pv / <leader>pf, so everything lives under <leader>r here.
return {
    "ThePrimeagen/refactoring.nvim",
    -- the plugin's rewrite (2026) depends on async.nvim, not plenary
    dependencies = { "lewis6991/async.nvim" },
    cmd = "Refactor",
    keys = function()
        local function r(name, suffix)
            return function() return require("refactoring")[name]() .. (suffix or "") end
        end
        local function dbg(name, opts, suffix)
            return function() return require("refactoring.debug")[name](opts) .. (suffix or "") end
        end
        local below, above = { output_location = "below" }, { output_location = "above" }
        return {
            { "<leader>rr", function() require("refactoring").select_refactor() end, mode = { "n", "x" }, desc = "Refactor: pick from menu" },

            { "<leader>re", r("extract_func"), mode = { "n", "x" }, expr = true, desc = "Refactor: extract function" },
            { "<leader>ree", r("extract_func", "_"), expr = true, desc = "Refactor: extract function (line)" },
            { "<leader>rE", r("extract_func_to_file"), mode = { "n", "x" }, expr = true, desc = "Refactor: extract function to file" },
            { "<leader>rv", r("extract_var"), mode = { "n", "x" }, expr = true, desc = "Refactor: extract variable" },
            { "<leader>rvv", r("extract_var", "_"), expr = true, desc = "Refactor: extract variable (line)" },
            { "<leader>ri", r("inline_var"), mode = { "n", "x" }, expr = true, desc = "Refactor: inline variable" },
            { "<leader>rI", r("inline_func"), mode = { "n", "x" }, expr = true, desc = "Refactor: inline function" },

            { "<leader>rp", dbg("print_var", below, "iw"), expr = true, desc = "Debug print variable below" },
            { "<leader>rp", dbg("print_var", below), mode = "x", expr = true, desc = "Debug print variables below" },
            { "<leader>rP", dbg("print_var", above, "iw"), expr = true, desc = "Debug print variable above" },
            { "<leader>rP", dbg("print_var", above), mode = "x", expr = true, desc = "Debug print variables above" },
            { "<leader>rx", dbg("print_exp", below), mode = { "n", "x" }, expr = true, desc = "Debug print expression below" },
            { "<leader>rxx", dbg("print_exp", below, "_"), expr = true, desc = "Debug print expression (line)" },
            { "<leader>rX", dbg("print_exp", above), mode = { "n", "x" }, expr = true, desc = "Debug print expression above" },
            { "<leader>rl", dbg("print_loc", below), expr = true, desc = "Debug print location below" },
            { "<leader>rL", dbg("print_loc", above), expr = true, desc = "Debug print location above" },
            -- `ag` = whole buffer (mini.ai, see lazy/mini.lua)
            { "<leader>rc", dbg("cleanup", { restore_view = true }, "ag"), expr = true, remap = true, desc = "Debug prints: remove all in buffer" },
            { "<leader>rc", dbg("cleanup", { restore_view = true }), mode = "x", expr = true, desc = "Debug prints: remove in selection" },
        }
    end,
    config = function()
        -- Name clash: nvim-ufo's dependency promise-async also ships a top-level
        -- `async` module, with a different API. Whichever loads first wins
        -- `require("async")`, and ufo loads first (on BufReadPost), so
        -- refactoring.nvim crashed with "attempt to call field 'wrap'".
        -- Load every refactoring module now with async.nvim's version in place
        -- (each module keeps the reference it got), then put ufo's back.
        local plugins = require("lazy.core.config").plugins
        local ufo_async = package.loaded.async
        if ufo_async == nil and plugins["promise-async"] then
            require("lazy").load({ plugins = { "promise-async" } })
            ufo_async = dofile(plugins["promise-async"].dir .. "/lua/async.lua")
        end
        package.loaded.async = dofile(plugins["async.nvim"].dir .. "/lua/async.lua")
        local root = plugins["refactoring.nvim"].dir .. "/lua/"
        for _, file in ipairs(vim.fn.globpath(root .. "refactoring", "**/*.lua", false, true)) do
            local mod = file:sub(#root + 1, -5):gsub("/init$", ""):gsub("/", ".")
            pcall(require, mod)
        end
        package.loaded.async = ufo_async

        require("refactoring").setup({})
    end,
}
