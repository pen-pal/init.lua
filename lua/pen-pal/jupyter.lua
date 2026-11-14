-- Notebooks / ML workflow.
--
-- * .ipynb opens as a plain python file with `# %%` cell markers and saves
--   back to the notebook, keeping existing outputs (`jupytext` CLI, installed
--   with `uv tool install jupytext`). Done here directly rather than with
--   jupytext.nvim, which crashes on notebooks lacking kernel metadata and
--   then leaves an empty buffer that a :w would save over the notebook.
-- * Any python file can be run cell by cell in a REPL split. A cell is the
--   text between two `# %%` lines (whole file if there are none).
--
-- Keys, python buffers only (localleader = \):
--   \r run cell      \a run whole file     \j / \k next / previous cell
--   \c new cell below                      \t show / hide the REPL
--
-- NOTE: plain REPL, so plots open in a window instead of inline. Swap in
-- molten-nvim if inline output is wanted (needs pynvim + jupyter_client).

local MARK = [[^# %%]]
local repl

-- prefer the project's own interpreter so its packages (numpy, torch…) import
local function repl_cmd()
    local venv = vim.fs.find({ ".venv", "venv" }, { upward = true, type = "directory", path = vim.fn.expand("%:p:h") })[1]
    local candidates = { "ipython", "python3" }
    if venv then candidates = { venv .. "/bin/ipython", venv .. "/bin/python", "ipython", "python3" } end
    for _, exe in ipairs(candidates) do
        if vim.fn.executable(exe) == 1 then return exe end
    end
end

local function get_repl()
    if repl and repl.bufnr and vim.api.nvim_buf_is_valid(repl.bufnr) and repl.job_id then return repl end
    local cmd = repl_cmd()
    if not cmd then
        vim.notify("no python found", vim.log.levels.ERROR)
        return
    end
    repl = require("toggleterm.terminal").Terminal:new({
        cmd = cmd,
        direction = "vertical",
        hidden = true, -- not toggled by <c-\>
        on_exit = function() repl = nil end,
    })
    local win = vim.api.nvim_get_current_win()
    repl:open(math.floor(vim.o.columns * 0.4))
    vim.api.nvim_set_current_win(win)
    vim.cmd("stopinsert")
    return repl
end

-- first and last line of the cell under the cursor
local function cell_range()
    local s = vim.fn.search(MARK, "bcnW")
    local e = vim.fn.search(MARK, "nW")
    return s + 1, e == 0 and vim.fn.line("$") or e - 1
end

local function run(first, last)
    local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
    if #vim.trim(table.concat(lines, "")) == 0 then return end
    local term = get_repl()
    if not term then return end
    -- one line into the REPL (works in python and ipython alike) instead of
    -- pasting the cell, which breaks on indentation / blank lines
    local file = vim.fn.tempname() .. ".py"
    vim.fn.writefile(lines, file)
    term:send(string.format("exec(compile(open(%q).read(), %q, 'exec'))", file, vim.fn.expand("%:t")), true)
end

local function setup_keys(buf)
    local function map(lhs, fn, desc)
        vim.keymap.set("n", "<localleader>" .. lhs, fn, { buffer = buf, desc = desc })
    end
    map("r", function() run(cell_range()) end, "Run cell")
    map("a", function() run(1, vim.fn.line("$")) end, "Run whole file")
    map("j", function() vim.fn.search(MARK, "W") end, "Next cell")
    map("k", function() vim.fn.search(MARK, "bW") end, "Previous cell")
    map("c", function()
        local _, last = cell_range()
        vim.api.nvim_buf_set_lines(0, last, last, false, { "", "# %%", "" })
        vim.api.nvim_win_set_cursor(0, { last + 3, 0 })
    end, "New cell below")
    map("t", function()
        local term = get_repl()
        if term then term:toggle() end
    end, "Toggle REPL")
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("pen-pal_jupyter", { clear = true }),
    pattern = "python",
    callback = function(e) setup_keys(e.buf) end,
})

-- NOTE: python notebooks only (py:percent); R/Julia kernels would need
-- the language read from notebook metadata.
vim.api.nvim_create_autocmd("BufReadCmd", {
    group = "pen-pal_jupyter",
    pattern = "*.ipynb",
    callback = function(e)
        local res = vim.system({ "jupytext", "--to", "py:percent", "--output", "-", e.file }, { text = true }):wait()
        if res.code ~= 0 then
            -- never leave a writable empty buffer standing in for the notebook
            vim.bo[e.buf].buftype = "nowrite"
            vim.api.nvim_buf_set_lines(e.buf, 0, -1, false, vim.split("jupytext could not read this notebook:\n" .. (res.stderr or ""), "\n"))
            return
        end
        local levels = vim.bo[e.buf].undolevels
        vim.bo[e.buf].undolevels = -1 -- so `u` can't undo back to an empty buffer
        vim.api.nvim_buf_set_lines(e.buf, 0, -1, false, vim.split(vim.trim(res.stdout), "\n"))
        vim.bo[e.buf].undolevels = levels
        vim.bo[e.buf].modified = false
        vim.bo[e.buf].filetype = "python"
    end,
})

vim.api.nvim_create_autocmd("BufWriteCmd", {
    group = "pen-pal_jupyter",
    pattern = "*.ipynb",
    callback = function(e)
        local cmd = { "jupytext", "--from", "py:percent", "--to", "ipynb", "--output", e.file }
        -- --update keeps the outputs of cells whose source is unchanged
        if vim.fn.filereadable(e.file) == 1 then table.insert(cmd, "--update") end
        table.insert(cmd, "-")
        local text = table.concat(vim.api.nvim_buf_get_lines(e.buf, 0, -1, false), "\n") .. "\n"
        local res = vim.system(cmd, { text = true, stdin = text }):wait()
        if res.code == 0 then
            vim.bo[e.buf].modified = false
            vim.notify("notebook saved: " .. vim.fn.fnamemodify(e.file, ":t"))
        else
            vim.notify("notebook NOT saved:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
        end
    end,
})

return {}
