-- pandoc export helpers: convert the current buffer (markdown, rst, org, docx,
-- epub, …) to PDF/HTML/docx and open the result. Requires `pandoc` (and a LaTeX
-- engine for PDF — MacTeX's pdflatex).
local function export(ext, open)
    local file = vim.fn.expand("%:p")
    if file == "" then
        vim.notify("No file to export", vim.log.levels.WARN)
        return
    end
    if vim.fn.executable("pandoc") ~= 1 then
        vim.notify("pandoc not installed", vim.log.levels.ERROR)
        return
    end
    -- office files are shown as a read-only text view (below); never write
    -- that view back over the real document
    if vim.bo.buftype == "" then vim.cmd("silent write") end
    local out = vim.fn.expand("%:p:r") .. "." .. ext
    vim.notify("pandoc → " .. ext .. " …", vim.log.levels.INFO)
    local cmd = { "pandoc", file, "-o", out }
    if ext == "pdf" then
        -- xelatex handles unicode (emoji, ⌥, box-drawing) that pdflatex rejects
        table.insert(cmd, "--pdf-engine=xelatex")
    end
    vim.system(cmd, { text = true }, function(res)
        vim.schedule(function()
            if res.code == 0 then
                vim.notify("pandoc: " .. out, vim.log.levels.INFO)
                if open then vim.system({ "open", out }) end
            else
                vim.notify("pandoc failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
            end
        end)
    end)
end

vim.keymap.set("n", "<leader>Pp", function() export("pdf", true) end, { desc = "Pandoc export PDF" })
vim.keymap.set("n", "<leader>Ph", function() export("html", true) end, { desc = "Pandoc export HTML" })
vim.keymap.set("n", "<leader>Pd", function() export("docx", true) end, { desc = "Pandoc export docx" })

-- Word / PowerPoint / Excel: opening the file shows its text as markdown
-- instead of zip garbage. Read-only view; the file on disk is never touched.
-- <leader>vo still opens the real document in its native app.
vim.api.nvim_create_autocmd("BufReadCmd", {
    group = vim.api.nvim_create_augroup("pen-pal_office", { clear = true }),
    pattern = { "*.docx", "*.pptx", "*.xlsx" },
    callback = function(args)
        local res = vim.system({ "pandoc", "-t", "gfm", "--wrap=none", args.file }, { text = true }):wait()
        local text = res.code == 0 and res.stdout or ("pandoc failed:\n" .. (res.stderr or ""))
        -- nvim's bundled zip browser also claims these extensions and runs
        -- first; undo its listing + buffer maps and show the text instead
        vim.bo[args.buf].modifiable = true
        vim.cmd("silent! mapclear <buffer>")
        vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, vim.split(text, "\n"))
        vim.bo[args.buf].buftype = "nowrite"
        vim.bo[args.buf].modifiable = false
        vim.bo[args.buf].filetype = "markdown"
    end,
})

return {}
