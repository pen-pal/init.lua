-- Task list: <leader>ct lists every runnable task for the current project
-- (Makefile targets, Taskfile tasks, package.json scripts, justfile recipes,
-- cargo / go basics), pick one and it runs in the compile window
-- (errors are jumpable; <leader>cr re-runs the last one).
local M = {}

-- nearest file named one of `names`, searching up from the current buffer
local function find(names)
    local start = vim.fn.expand("%:p:h")
    if start == "" or vim.fn.isdirectory(start) == 0 then start = vim.fn.getcwd() end
    return vim.fs.find(names, { upward = true, path = start })[1]
end

function M.make_targets(lines)
    local out, seen = {}, {}
    for _, l in ipairs(lines) do
        -- "name:" or "name: deps", not "VAR := x" and not ".PHONY:"
        local t = l:match("^([%w_][%w_%.%-/]*)%s*:[^=]") or l:match("^([%w_][%w_%.%-/]*)%s*:$")
        if t and not seen[t] then
            seen[t] = true
            out[#out + 1] = t
        end
    end
    return out
end

function M.collect()
    local items = {}
    local function add(kind, name, cmd, file, desc)
        items[#items + 1] = { kind = kind, name = name, cmd = cmd, dir = vim.fs.dirname(file), desc = desc }
    end

    local f = find({ "Makefile", "makefile", "GNUmakefile" })
    if f then
        for _, t in ipairs(M.make_targets(vim.fn.readfile(f))) do add("make", t, "make " .. t, f) end
    end

    f = find({ "Taskfile.yml", "Taskfile.yaml", "taskfile.yml", "taskfile.yaml" })
    if f and vim.fn.executable("task") == 1 then
        local res = vim.system({ "task", "--list-all", "--json" }, { cwd = vim.fs.dirname(f), text = true }):wait()
        local ok, data = pcall(vim.json.decode, res.stdout or "")
        for _, t in ipairs(ok and data.tasks or {}) do add("task", t.name, "task " .. t.name, f, t.desc) end
    end

    f = find({ "package.json" })
    if f then
        local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(f), "\n"))
        -- NOTE: always `npm run`; switch on lockfile if pnpm/yarn matter
        for name, script in pairs(ok and data.scripts or {}) do add("npm", name, "npm run " .. name, f, script) end
    end

    f = find({ "justfile", "Justfile", ".justfile" })
    if f and vim.fn.executable("just") == 1 then
        local res = vim.system({ "just", "--summary" }, { cwd = vim.fs.dirname(f), text = true }):wait()
        for name in (res.stdout or ""):gmatch("%S+") do add("just", name, "just " .. name, f) end
    end

    f = find({ "Cargo.toml" })
    if f then
        for _, c in ipairs({ "build", "run", "test", "check", "clippy" }) do add("cargo", c, "cargo " .. c, f) end
    end

    f = find({ "go.mod" })
    if f then
        for _, c in ipairs({ "build ./...", "test ./...", "vet ./..." }) do add("go", c, "go " .. c, f) end
    end

    table.sort(items, function(a, b)
        if a.kind ~= b.kind then return a.kind < b.kind end
        return a.name < b.name
    end)
    return items
end

function M.pick()
    local items = M.collect()
    if #items == 0 then
        return vim.notify("No tasks found (Makefile, Taskfile, package.json, justfile, Cargo.toml, go.mod)", vim.log.levels.WARN)
    end
    vim.ui.select(items, {
        prompt = "Run task",
        format_item = function(i)
            return string.format("%-6s %s%s", i.kind, i.name, i.desc and i.desc ~= "" and ("  — " .. i.desc) or "")
        end,
    }, function(choice)
        if not choice then return end
        local cmd = choice.cmd
        if choice.dir ~= vim.fn.getcwd() then cmd = "cd " .. vim.fn.shellescape(choice.dir) .. " && " .. cmd end
        vim.cmd("Compile " .. cmd)
    end)
end

vim.keymap.set("n", "<leader>ct", M.pick, { desc = "Task list (make/task/npm/just/cargo/go)" })
vim.api.nvim_create_user_command("Tasks", M.pick, {})

-- self-check: nvim --headless -c "lua require('pen-pal.tasks').demo()" -c q
function M.demo()
    local t = M.make_targets({ ".PHONY: build", "CC := gcc", "build: main.o", "\tcc -o x", "test:", "dist/app: build", "# c: d", "build: again" })
    assert(vim.deep_equal(t, { "build", "test", "dist/app" }), vim.inspect(t))
    print("tasks demo ok")
end

return M
