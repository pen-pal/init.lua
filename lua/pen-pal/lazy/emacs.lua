-- Emacs features that had no equivalent here yet.
return {
    -- M-x compile / recompile: run a build, jump between errors (:NextError)
    {
        "ej-shafran/compile-mode.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        cmd = { "Compile", "Recompile" },
        keys = {
            { "<leader>cc", "<cmd>Compile<cr>", desc = "Compile" },
            { "<leader>cr", "<cmd>Recompile<cr>", desc = "Recompile" },
        },
        init = function()
            vim.g.compile_mode = {}
        end,
    },
    -- narrow-to-region: edit a selection in its own buffer, :w writes it back
    {
        "chrisbra/NrrwRgn",
        cmd = { "NR", "NarrowRegion" },
        keys = { { "<leader>zn", ":NR<cr>", mode = "x", desc = "Narrow to region" } },
        init = function()
            -- its default <leader>nr maps would delay <leader>n (file tree)
            vim.g.nrrw_rgn_nomap_nr = 1
            vim.g.nrrw_rgn_nomap_Nr = 1
        end,
    },
    -- consult-org-heading / org-refile with fuzzy search
    {
        "nvim-orgmode/telescope-orgmode.nvim",
        dependencies = { "nvim-orgmode/orgmode", "nvim-telescope/telescope.nvim" },
        ft = "org",
        keys = {
            { "<leader>ph", function() require("telescope").extensions.orgmode.search_headings() end, desc = "Org: search headings" },
            { "<leader>pl", function() require("telescope").extensions.orgmode.insert_link() end, desc = "Org: insert link to heading" },
        },
        config = function()
            require("telescope").load_extension("orgmode")
            -- in org buffers, replace the stock refile prompt with the fuzzy one
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "org",
                callback = function(e)
                    vim.keymap.set("n", "<leader>or", require("telescope").extensions.orgmode.refile_heading,
                        { buffer = e.buf, desc = "Org: refile (fuzzy)" })
                end,
            })
        end,
    },
    -- csv-mode: aligned columns, column-aware movement
    {
        "hat0uma/csvview.nvim",
        ft = { "csv", "tsv" },
        cmd = { "CsvViewToggle" },
        opts = { view = { display_mode = "border" } },
        init = function()
            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "csv", "tsv" },
                callback = function() vim.cmd("CsvViewEnable") end,
            })
        end,
    },
}
