-- faster startup: cache compiled Lua modules (bytecode)
vim.loader.enable()

-- Prefer system curl (anaconda's libcurl fails cert verify on some sites,
-- breaking supermaven binary fetch). Shadows only curl, nothing else.
vim.env.PATH = vim.fn.stdpath("config") .. "/bin:" .. vim.env.PATH

-- Homebrew's openjdk is keg-only (not on the shell PATH); give nvim's
-- children (jdtls) a JDK. No-op if it isn't installed.
local jdk = "/opt/homebrew/opt/openjdk"
if vim.env.JAVA_HOME == nil and vim.uv.fs_stat(jdk) then
	vim.env.JAVA_HOME = jdk
	vim.env.PATH = jdk .. "/bin:" .. vim.env.PATH
end

-- OCaml tools (ocamllsp, ocamlformat, dune) live in the opam switch, which is
-- only on PATH after `eval $(opam env)`. No-op if opam isn't set up.
local opam_bin = vim.env.HOME .. "/.opam/default/bin"
if vim.uv.fs_stat(opam_bin) then
	vim.env.PATH = opam_bin .. ":" .. vim.env.PATH
end

require("pen-pal")

-- hello fem
