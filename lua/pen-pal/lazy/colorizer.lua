return {
    -- maintained fork; norcalli's original is abandoned and used the
    -- deprecated vim.tbl_flatten (warning on every start)
    "catgoose/nvim-colorizer.lua",
    event = { "BufReadPost", "BufNewFile" },
    opts = { lazy_load = true },
}
